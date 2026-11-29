import 'dart:convert';

import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/http/http_failure.dart';
import '../../core/http/models.dart';
import '../../core/http/request_preparer.dart';
import '../../core/http/variable_resolver.dart';
import '../../core/security/secret_redactor.dart';
import '../../data/http/http_transport.dart';
import '../../data/persistence/app_database.dart';
import '../../data/persistence/local_repository.dart';
import '../../data/persistence/secret_store.dart';

final appDatabaseProvider = Provider<AppDatabase>((ref) {
  final database = AppDatabase();
  ref.onDispose(database.close);
  return database;
});

final secretStoreProvider = Provider<SecretStore>((ref) => SecureSecretStore());

final localRepositoryProvider = Provider<LocalRepository>(
  (ref) => LocalRepository(
    ref.watch(appDatabaseProvider),
    ref.watch(secretStoreProvider),
  ),
);

final httpTransportProvider = Provider<HttpTransport>(
  (ref) => const IoHttpTransport(),
);

final workspaceProvider =
    AsyncNotifierProvider<WorkspaceController, WorkspaceState>(
      WorkspaceController.new,
    );

class WorkspaceState {
  const WorkspaceState({
    required this.draft,
    required this.draftRevision,
    required this.history,
    required this.savedRequests,
    required this.environments,
    required this.settings,
    this.response,
    this.failure,
    this.isSending = false,
  });

  factory WorkspaceState.fromSnapshot(LocalSnapshot snapshot) => WorkspaceState(
    draft: RequestDraft.empty(),
    draftRevision: 0,
    history: snapshot.history,
    savedRequests: snapshot.savedRequests,
    environments: snapshot.environments,
    settings: snapshot.settings,
  );

  final RequestDraft draft;
  final int draftRevision;
  final List<HistoryEntry> history;
  final List<SavedRequest> savedRequests;
  final List<Environment> environments;
  final AppSettings settings;
  final ResponseSnapshot? response;
  final HttpFailure? failure;
  final bool isSending;

  Environment? get activeEnvironment {
    for (final environment in environments) {
      if (environment.isActive) return environment;
    }
    return null;
  }

  WorkspaceState copyWith({
    RequestDraft? draft,
    int? draftRevision,
    List<HistoryEntry>? history,
    List<SavedRequest>? savedRequests,
    List<Environment>? environments,
    AppSettings? settings,
    ResponseSnapshot? response,
    HttpFailure? failure,
    bool? isSending,
    bool clearResponse = false,
    bool clearFailure = false,
  }) => WorkspaceState(
    draft: draft ?? this.draft,
    draftRevision: draftRevision ?? this.draftRevision,
    history: history ?? this.history,
    savedRequests: savedRequests ?? this.savedRequests,
    environments: environments ?? this.environments,
    settings: settings ?? this.settings,
    response: clearResponse ? null : response ?? this.response,
    failure: clearFailure ? null : failure ?? this.failure,
    isSending: isSending ?? this.isSending,
  );
}

class WorkspaceController extends AsyncNotifier<WorkspaceState> {
  LocalRepository get _repository => ref.read(localRepositoryProvider);
  HttpTransport get _transport => ref.read(httpTransportProvider);
  CancellationToken? _cancellationToken;

  WorkspaceState get _value => state.requireValue;

  @override
  Future<WorkspaceState> build() async {
    final snapshot = await ref.watch(localRepositoryProvider).load();
    return WorkspaceState.fromSnapshot(snapshot);
  }

  void updateDraft(RequestDraft Function(RequestDraft) update) {
    state = AsyncData(_value.copyWith(draft: update(_value.draft)));
  }

  void replaceDraft(RequestDraft draft) {
    state = AsyncData(
      _value.copyWith(
        draft: draft,
        draftRevision: _value.draftRevision + 1,
        clearFailure: true,
        clearResponse: true,
      ),
    );
  }

  void newDraft() => replaceDraft(RequestDraft.empty());

  void addQueryItem() => updateDraft(
    (draft) => draft.copyWith(
      query: [
        ...draft.query,
        KeyValueItem(id: Ids.next('query')),
      ],
    ),
  );

  void updateQueryItem(int index, KeyValueItem item) => updateDraft((draft) {
    final items = List<KeyValueItem>.of(draft.query)..[index] = item;
    return draft.copyWith(query: items);
  });

  void removeQueryItem(int index) => updateDraft((draft) {
    final items = List<KeyValueItem>.of(draft.query)..removeAt(index);
    return draft.copyWith(query: items);
  });

  void addHeader() => updateDraft(
    (draft) => draft.copyWith(
      headers: [
        ...draft.headers,
        KeyValueItem(id: Ids.next('header')),
      ],
    ),
  );

  void updateHeader(int index, KeyValueItem item) => updateDraft((draft) {
    final items = List<KeyValueItem>.of(draft.headers)..[index] = item;
    return draft.copyWith(headers: items);
  });

  void removeHeader(int index) => updateDraft((draft) {
    final items = List<KeyValueItem>.of(draft.headers)..removeAt(index);
    return draft.copyWith(headers: items);
  });

  void setAuthorization(String value) => updateDraft((draft) {
    final headers = List<KeyValueItem>.of(draft.headers);
    final index = headers.indexWhere(
      (item) => item.key.toLowerCase() == 'authorization',
    );
    final item = KeyValueItem(
      id: index < 0 ? Ids.next('authorization') : headers[index].id,
      key: 'Authorization',
      value: value,
      isSecret: true,
    );
    if (index < 0) {
      headers.add(item);
    } else {
      headers[index] = item;
    }
    return draft.copyWith(headers: headers);
  });

  Future<void> send() async {
    if (_value.isSending) cancel();
    final original = _value.draft;
    final variables = <String, String>{
      for (final value
          in _value.activeEnvironment?.values ?? const <EnvironmentValue>[])
        if (value.key.trim().isNotEmpty) value.key: value.value,
    };
    PreparedRequest prepared;
    try {
      final resolved = const VariableResolver().resolveDraft(
        original,
        variables,
      );
      prepared = const RequestPreparer().prepare(resolved, _value.settings);
    } on VariableResolutionException catch (error) {
      _setFailure(HttpFailure(HttpFailureKind.invalidRequest, error.message));
      return;
    } on HttpFailure catch (failure) {
      _setFailure(failure);
      return;
    }

    final token = CancellationToken();
    _cancellationToken = token;
    state = AsyncData(
      _value.copyWith(isSending: true, clearFailure: true, clearResponse: true),
    );
    try {
      final response = await _transport.send(
        prepared,
        cancellationToken: token,
      );
      if (_cancellationToken != token) return;
      await _repository.addHistory(
        original,
        response: response,
        limit: _value.settings.historyLimit,
      );
      final history = await _repository.loadHistory();
      state = AsyncData(
        _value.copyWith(
          response: response,
          history: history,
          isSending: false,
          clearFailure: true,
        ),
      );
    } on HttpFailure catch (failure) {
      if (_cancellationToken != token) return;
      await _repository.addHistory(
        original,
        failure: failure,
        limit: _value.settings.historyLimit,
      );
      final history = await _repository.loadHistory();
      state = AsyncData(
        _value.copyWith(
          failure: failure,
          history: history,
          isSending: false,
          clearResponse: true,
        ),
      );
    } catch (_) {
      if (_cancellationToken != token) return;
      const failure = HttpFailure(
        HttpFailureKind.unknown,
        'An unexpected request error occurred.',
      );
      state = AsyncData(
        _value.copyWith(
          failure: failure,
          isSending: false,
          clearResponse: true,
        ),
      );
    } finally {
      if (_cancellationToken == token) _cancellationToken = null;
    }
  }

  void cancel() {
    _cancellationToken?.cancel();
  }

  void _setFailure(HttpFailure failure) {
    state = AsyncData(
      _value.copyWith(failure: failure, isSending: false, clearResponse: true),
    );
  }

  Future<void> clearHistory() async {
    await _repository.clearHistory();
    state = AsyncData(_value.copyWith(history: const []));
  }

  Future<void> saveCurrentRequest(String name, String folder) async {
    final saved = SavedRequest(
      id: Ids.next('request'),
      name: name.trim(),
      folder: folder.trim(),
      request: _value.draft,
      sortOrder: _value.savedRequests.length,
    );
    await _repository.saveRequest(saved);
    state = AsyncData(
      _value.copyWith(
        savedRequests: [
          ..._value.savedRequests,
          saved.copyWith(request: saved.request.redactedForStorage()),
        ],
      ),
    );
  }

  Future<void> duplicateSavedRequest(SavedRequest request) async {
    final duplicate = request.copyWith(
      id: Ids.next('request'),
      name: '${request.name} copy',
      sortOrder: _value.savedRequests.length,
    );
    await _repository.saveRequest(duplicate);
    state = AsyncData(
      _value.copyWith(savedRequests: [..._value.savedRequests, duplicate]),
    );
  }

  Future<void> deleteSavedRequest(String id) async {
    await _repository.deleteSavedRequest(id);
    state = AsyncData(
      _value.copyWith(
        savedRequests: _value.savedRequests
            .where((item) => item.id != id)
            .toList(),
      ),
    );
  }

  Future<void> moveSavedRequest(int oldIndex, int newIndex) async {
    final items = List<SavedRequest>.of(_value.savedRequests);
    final item = items.removeAt(oldIndex);
    items.insert(newIndex.clamp(0, items.length), item);
    final ordered = [
      for (var index = 0; index < items.length; index++)
        items[index].copyWith(sortOrder: index),
    ];
    state = AsyncData(_value.copyWith(savedRequests: ordered));
    await _repository.reorderSavedRequests(ordered);
  }

  Future<void> addEnvironment(String name) async {
    final environment = Environment(
      id: Ids.next('environment'),
      name: name.trim(),
      values: const [],
      isActive: _value.environments.isEmpty,
    );
    await _repository.saveEnvironment(environment, _value.environments.length);
    state = AsyncData(
      _value.copyWith(environments: [..._value.environments, environment]),
    );
  }

  Future<void> setActiveEnvironment(String id) async {
    final environments = [
      for (final environment in _value.environments)
        environment.copyWith(isActive: environment.id == id),
    ];
    state = AsyncData(_value.copyWith(environments: environments));
    for (var index = 0; index < environments.length; index++) {
      await _repository.saveEnvironment(environments[index], index);
    }
  }

  Future<void> addEnvironmentValue(
    String environmentId,
    String key,
    String value,
    bool isSecret,
  ) async {
    final environments = List<Environment>.of(_value.environments);
    final index = environments.indexWhere((item) => item.id == environmentId);
    if (index < 0) return;
    final environment = environments[index];
    final secret = isSecret || SecretRedactor.isSensitiveName(key);
    environments[index] = environment.copyWith(
      values: [
        ...environment.values,
        EnvironmentValue(
          id: Ids.next('value'),
          key: key.trim(),
          value: value,
          isSecret: secret,
        ),
      ],
    );
    state = AsyncData(_value.copyWith(environments: environments));
    await _repository.saveEnvironment(environments[index], index);
  }

  Future<void> deleteEnvironmentValue(
    String environmentId,
    String valueId,
  ) async {
    final environments = List<Environment>.of(_value.environments);
    final index = environments.indexWhere((item) => item.id == environmentId);
    if (index < 0) return;
    environments[index] = environments[index].copyWith(
      values: environments[index].values
          .where((value) => value.id != valueId)
          .toList(),
    );
    state = AsyncData(_value.copyWith(environments: environments));
    await _repository.saveEnvironment(environments[index], index);
  }

  Future<void> deleteEnvironment(String id) async {
    await _repository.deleteEnvironment(id);
    var environments = _value.environments
        .where((environment) => environment.id != id)
        .toList();
    if (environments.isNotEmpty && !environments.any((item) => item.isActive)) {
      environments[0] = environments[0].copyWith(isActive: true);
      await _repository.saveEnvironment(environments[0], 0);
    }
    state = AsyncData(_value.copyWith(environments: environments));
  }

  Future<void> updateSettings(AppSettings settings) async {
    state = AsyncData(_value.copyWith(settings: settings));
    await _repository.saveSettings(settings);
  }

  String diagnosticsJson() => jsonEncode({
    'historyCount': _value.history.length,
    'savedRequestCount': _value.savedRequests.length,
    'environmentCount': _value.environments.length,
    'settings': _value.settings.toJson(),
  });
}
