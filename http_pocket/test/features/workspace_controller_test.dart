import 'dart:async';

import 'package:drift/native.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:http_pocket/core/http/http_failure.dart';
import 'package:http_pocket/core/http/models.dart';
import 'package:http_pocket/data/http/http_transport.dart';
import 'package:http_pocket/data/persistence/app_database.dart';
import 'package:http_pocket/data/persistence/secret_store.dart';
import 'package:http_pocket/features/workspace/workspace_controller.dart';

void main() {
  test(
    'build request, fake send, inspect JSON, and retain redacted history',
    () async {
      final database = AppDatabase(NativeDatabase.memory());
      final container = ProviderContainer(
        overrides: [
          appDatabaseProvider.overrideWithValue(database),
          secretStoreProvider.overrideWithValue(_MemorySecretStore()),
          httpTransportProvider.overrideWithValue(_FakeTransport()),
        ],
      );
      addTearDown(() async {
        container.dispose();
        await database.close();
      });
      await container.read(workspaceProvider.future);
      final controller = container.read(workspaceProvider.notifier);
      controller.replaceDraft(
        RequestDraft.empty().copyWith(
          url: 'https://example.com/items',
          headers: const [
            KeyValueItem(
              id: 'auth',
              key: 'Authorization',
              value: 'Bearer secret',
              isSecret: true,
            ),
          ],
        ),
      );

      await controller.send();

      final state = container.read(workspaceProvider).requireValue;
      expect(state.response?.prettyJson(), contains('"ok": true'));
      expect(state.history, hasLength(1));
      expect(state.history.single.request.headers.single.value, '••••••••');
    },
  );

  test('manages drafts, saved requests, environments, and settings', () async {
    final database = AppDatabase(NativeDatabase.memory());
    final container = ProviderContainer(
      overrides: [
        appDatabaseProvider.overrideWithValue(database),
        secretStoreProvider.overrideWithValue(_MemorySecretStore()),
        httpTransportProvider.overrideWithValue(_FakeTransport()),
      ],
    );
    addTearDown(() async {
      container.dispose();
      await database.close();
    });
    await container.read(workspaceProvider.future);
    final controller = container.read(workspaceProvider.notifier);

    controller.addQueryItem();
    var state = container.read(workspaceProvider).requireValue;
    controller.updateQueryItem(
      0,
      state.draft.query.single.copyWith(key: 'page', value: '1'),
    );
    controller.addHeader();
    state = container.read(workspaceProvider).requireValue;
    controller.updateHeader(
      0,
      state.draft.headers.single.copyWith(
        key: 'Accept',
        value: 'application/json',
      ),
    );
    controller.setAuthorization('Bearer secret');
    state = container.read(workspaceProvider).requireValue;
    expect(state.draft.query.single.key, 'page');
    expect(state.draft.headers.last.isSecret, isTrue);
    controller.removeQueryItem(0);
    controller.removeHeader(0);

    controller.updateDraft(
      (draft) => draft.copyWith(url: 'https://example.com'),
    );
    await controller.saveCurrentRequest('Example', 'Demo');
    state = container.read(workspaceProvider).requireValue;
    expect(state.savedRequests, hasLength(1));
    await controller.duplicateSavedRequest(state.savedRequests.single);
    await controller.moveSavedRequest(1, 0);
    state = container.read(workspaceProvider).requireValue;
    expect(state.savedRequests.first.name, contains('copy'));
    await controller.deleteSavedRequest(state.savedRequests.last.id);
    expect(
      container.read(workspaceProvider).requireValue.savedRequests,
      hasLength(1),
    );

    await controller.addEnvironment('Local');
    await controller.addEnvironment('Staging');
    state = container.read(workspaceProvider).requireValue;
    expect(state.environments.first.isActive, isTrue);
    await controller.setActiveEnvironment(state.environments.last.id);
    state = container.read(workspaceProvider).requireValue;
    final active = state.activeEnvironment!;
    expect(active.name, 'Staging');
    await controller.addEnvironmentValue(
      active.id,
      'apiKey',
      'secret-value',
      false,
    );
    state = container.read(workspaceProvider).requireValue;
    expect(state.activeEnvironment!.values.single.isSecret, isTrue);
    await controller.deleteEnvironmentValue(
      active.id,
      state.activeEnvironment!.values.single.id,
    );
    await controller.deleteEnvironment(active.id);
    state = container.read(workspaceProvider).requireValue;
    expect(state.environments.single.isActive, isTrue);

    await controller.updateSettings(
      state.settings.copyWith(theme: AppThemePreference.dark, historyLimit: 25),
    );
    state = container.read(workspaceProvider).requireValue;
    expect(state.settings.theme, AppThemePreference.dark);
    expect(controller.diagnosticsJson(), contains('savedRequestCount'));
    controller.newDraft();
    expect(container.read(workspaceProvider).requireValue.draft.url, isEmpty);
  });

  test(
    'models preparation failures, transport failures, and cancellation',
    () async {
      final database = AppDatabase(NativeDatabase.memory());
      final transport = _ConfigurableTransport();
      final container = ProviderContainer(
        overrides: [
          appDatabaseProvider.overrideWithValue(database),
          secretStoreProvider.overrideWithValue(_MemorySecretStore()),
          httpTransportProvider.overrideWithValue(transport),
        ],
      );
      addTearDown(() async {
        container.dispose();
        await database.close();
      });
      await container.read(workspaceProvider.future);
      final controller = container.read(workspaceProvider.notifier);

      await controller.send();
      expect(
        container.read(workspaceProvider).requireValue.failure?.kind,
        HttpFailureKind.invalidUrl,
      );

      controller.replaceDraft(
        RequestDraft.empty().copyWith(url: 'https://example.com/{{missing}}'),
      );
      await controller.send();
      expect(
        container.read(workspaceProvider).requireValue.failure?.kind,
        HttpFailureKind.invalidRequest,
      );

      controller.replaceDraft(
        RequestDraft.empty().copyWith(url: 'https://example.com'),
      );
      transport.mode = _TransportMode.failure;
      await controller.send();
      var state = container.read(workspaceProvider).requireValue;
      expect(state.failure?.kind, HttpFailureKind.timeout);
      expect(state.history, hasLength(1));
      await controller.clearHistory();
      expect(container.read(workspaceProvider).requireValue.history, isEmpty);

      transport.mode = _TransportMode.pending;
      final sending = controller.send();
      await Future<void>.delayed(Duration.zero);
      expect(container.read(workspaceProvider).requireValue.isSending, isTrue);
      controller.cancel();
      await sending;
      state = container.read(workspaceProvider).requireValue;
      expect(state.failure?.kind, HttpFailureKind.cancelled);
      expect(state.isSending, isFalse);
    },
  );
}

class _FakeTransport implements HttpTransport {
  @override
  Future<ResponseSnapshot> send(
    PreparedRequest request, {
    required CancellationToken cancellationToken,
  }) async => const ResponseSnapshot(
    statusCode: 200,
    reasonPhrase: 'OK',
    headers: {
      'content-type': ['application/json'],
    },
    elapsed: Duration(milliseconds: 12),
    receivedBytes: 11,
    body: '{"ok":true}',
    contentType: 'application/json',
    truncated: false,
  );
}

class _MemorySecretStore implements SecretStore {
  final _values = <String, String>{};

  @override
  Future<void> delete(String key) async => _values.remove(key);

  @override
  Future<String?> read(String key) async => _values[key];

  @override
  Future<Map<String, String>> readAll() async => Map.of(_values);

  @override
  Future<void> write(String key, String value) async => _values[key] = value;
}

enum _TransportMode { success, failure, pending }

class _ConfigurableTransport implements HttpTransport {
  _TransportMode mode = _TransportMode.success;

  @override
  Future<ResponseSnapshot> send(
    PreparedRequest request, {
    required CancellationToken cancellationToken,
  }) {
    switch (mode) {
      case _TransportMode.success:
        return _FakeTransport().send(
          request,
          cancellationToken: cancellationToken,
        );
      case _TransportMode.failure:
        throw const HttpFailure(HttpFailureKind.timeout, 'Timed out');
      case _TransportMode.pending:
        final completer = Completer<ResponseSnapshot>();
        cancellationToken.onCancel(
          () => completer.completeError(
            const HttpFailure(HttpFailureKind.cancelled, 'Cancelled'),
          ),
        );
        return completer.future;
    }
  }
}
