import 'dart:convert';

import 'package:drift/drift.dart';

import '../../core/http/http_failure.dart';
import '../../core/http/models.dart';
import 'app_database.dart';
import 'secret_store.dart';

class LocalSnapshot {
  const LocalSnapshot({
    required this.history,
    required this.savedRequests,
    required this.environments,
    required this.settings,
  });

  final List<HistoryEntry> history;
  final List<SavedRequest> savedRequests;
  final List<Environment> environments;
  final AppSettings settings;
}

class LocalRepository {
  LocalRepository(this._db, this._secrets);

  static const _secretPrefix = 'http-pocket:environment:';
  final AppDatabase _db;
  final SecretStore _secrets;

  Future<LocalSnapshot> load() async {
    await _db.ensureReady();
    final results = await Future.wait<Object>([
      loadHistory(),
      loadSavedRequests(),
      loadEnvironments(),
      loadSettings(),
    ]);
    await cleanOrphanedSecrets();
    return LocalSnapshot(
      history: results[0] as List<HistoryEntry>,
      savedRequests: results[1] as List<SavedRequest>,
      environments: results[2] as List<Environment>,
      settings: results[3] as AppSettings,
    );
  }

  Future<List<HistoryEntry>> loadHistory() async {
    final rows = await _db.customSelect('''
          SELECT * FROM request_history
          ORDER BY created_at DESC
          LIMIT 500
        ''').get();
    return [
      for (final row in rows)
        HistoryEntry(
          id: row.read<String>('id'),
          request: RequestDraft.fromJson(
            Map<String, Object?>.from(
              jsonDecode(row.read<String>('request_json')) as Map,
            ),
          ),
          statusCode: row.readNullable<int>('status_code'),
          elapsedMs: row.readNullable<int>('elapsed_ms'),
          responseBytes: row.readNullable<int>('response_bytes'),
          failureKind: _failure(row.readNullable<String>('failure_kind')),
          createdAt: DateTime.fromMillisecondsSinceEpoch(
            row.read<int>('created_at'),
            isUtc: true,
          ),
        ),
    ];
  }

  Future<void> addHistory(
    RequestDraft request, {
    ResponseSnapshot? response,
    HttpFailure? failure,
    required int limit,
  }) async {
    final entry = request.redactedForStorage();
    await _db.customInsert(
      '''
        INSERT INTO request_history (
          id, request_json, status_code, elapsed_ms, response_bytes,
          failure_kind, created_at
        ) VALUES (?, ?, ?, ?, ?, ?, ?)
      ''',
      variables: [
        Variable<String>(Ids.next('history')),
        Variable<String>(jsonEncode(entry.toJson())),
        Variable<int>(response?.statusCode),
        Variable<int>(response?.elapsed.inMilliseconds),
        Variable<int>(response?.receivedBytes),
        Variable<String>(failure?.kind.name),
        Variable<int>(DateTime.now().toUtc().millisecondsSinceEpoch),
      ],
    );
    final cutoff = DateTime.now()
        .toUtc()
        .subtract(const Duration(days: 30))
        .millisecondsSinceEpoch;
    await _db.customStatement(
      'DELETE FROM request_history WHERE created_at < ?',
      [cutoff],
    );
    await _db.customStatement(
      '''
        DELETE FROM request_history
        WHERE id NOT IN (
          SELECT id FROM request_history ORDER BY created_at DESC LIMIT ?
        )
      ''',
      [limit],
    );
  }

  Future<void> clearHistory() =>
      _db.customStatement('DELETE FROM request_history');

  Future<List<SavedRequest>> loadSavedRequests() async {
    final rows = await _db
        .customSelect('SELECT * FROM saved_requests ORDER BY sort_order, name')
        .get();
    return [
      for (final row in rows)
        SavedRequest(
          id: row.read<String>('id'),
          name: row.read<String>('name'),
          folder: row.read<String>('folder'),
          request: RequestDraft.fromJson(
            Map<String, Object?>.from(
              jsonDecode(row.read<String>('request_json')) as Map,
            ),
          ),
          sortOrder: row.read<int>('sort_order'),
        ),
    ];
  }

  Future<void> saveRequest(SavedRequest request) => _db
      .customInsert(
        '''
      INSERT OR REPLACE INTO saved_requests
        (id, name, folder, request_json, sort_order, created_at)
      VALUES (?, ?, ?, ?, ?, ?)
    ''',
        variables: [
          Variable<String>(request.id),
          Variable<String>(request.name),
          Variable<String>(request.folder),
          Variable<String>(
            jsonEncode(request.request.redactedForStorage().toJson()),
          ),
          Variable<int>(request.sortOrder),
          Variable<int>(DateTime.now().toUtc().millisecondsSinceEpoch),
        ],
      )
      .then((_) {});

  Future<void> deleteSavedRequest(String id) => _db
      .customUpdate(
        'DELETE FROM saved_requests WHERE id = ?',
        variables: [Variable<String>(id)],
      )
      .then((_) {});

  Future<void> reorderSavedRequests(List<SavedRequest> requests) async {
    await _db.transaction(() async {
      for (var index = 0; index < requests.length; index++) {
        await _db.customUpdate(
          'UPDATE saved_requests SET sort_order = ? WHERE id = ?',
          variables: [
            Variable<int>(index),
            Variable<String>(requests[index].id),
          ],
        );
      }
    });
  }

  Future<List<Environment>> loadEnvironments() async {
    final environmentRows = await _db
        .customSelect('SELECT * FROM environments ORDER BY sort_order, name')
        .get();
    final valueRows = await _db
        .customSelect('SELECT * FROM environment_values ORDER BY sort_order')
        .get();
    final values = <String, List<EnvironmentValue>>{};
    for (final row in valueRows) {
      final environmentId = row.read<String>('environment_id');
      final isSecret = row.read<int>('is_secret') == 1;
      final secureRef = row.readNullable<String>('secure_ref');
      final value = isSecret && secureRef != null
          ? await _secrets.read(secureRef) ?? ''
          : row.readNullable<String>('plain_value') ?? '';
      values
          .putIfAbsent(environmentId, () => [])
          .add(
            EnvironmentValue(
              id: row.read<String>('id'),
              key: row.read<String>('key_name'),
              value: value,
              isSecret: isSecret,
            ),
          );
    }
    return [
      for (final row in environmentRows)
        Environment(
          id: row.read<String>('id'),
          name: row.read<String>('name'),
          values: values[row.read<String>('id')] ?? const [],
          isActive: row.read<int>('is_active') == 1,
        ),
    ];
  }

  Future<void> saveEnvironment(Environment environment, int sortOrder) async {
    final oldRows = await _db
        .customSelect(
          'SELECT id, secure_ref FROM environment_values WHERE environment_id = ?',
          variables: [Variable<String>(environment.id)],
        )
        .get();
    final oldRefs = {
      for (final row in oldRows)
        row.read<String>('id'): row.readNullable<String>('secure_ref'),
    };
    final retainedRefs = <String>{};

    await _db.transaction(() async {
      if (environment.isActive) {
        await _db.customStatement('UPDATE environments SET is_active = 0');
      }
      await _db.customInsert(
        '''
          INSERT OR REPLACE INTO environments
            (id, name, is_active, sort_order, created_at)
          VALUES (?, ?, ?, ?, ?)
        ''',
        variables: [
          Variable<String>(environment.id),
          Variable<String>(environment.name),
          Variable<int>(environment.isActive ? 1 : 0),
          Variable<int>(sortOrder),
          Variable<int>(DateTime.now().toUtc().millisecondsSinceEpoch),
        ],
      );
      await _db.customUpdate(
        'DELETE FROM environment_values WHERE environment_id = ?',
        variables: [Variable<String>(environment.id)],
      );
      for (var index = 0; index < environment.values.length; index++) {
        final value = environment.values[index];
        String? secureRef;
        if (value.isSecret) {
          secureRef =
              oldRefs[value.id] ??
              '$_secretPrefix${environment.id}:${value.id}';
          await _secrets.write(secureRef, value.value);
          retainedRefs.add(secureRef);
        }
        await _db.customInsert(
          '''
            INSERT INTO environment_values
              (id, environment_id, key_name, plain_value, is_secret, secure_ref, sort_order)
            VALUES (?, ?, ?, ?, ?, ?, ?)
          ''',
          variables: [
            Variable<String>(value.id),
            Variable<String>(environment.id),
            Variable<String>(value.key),
            Variable<String>(value.isSecret ? null : value.value),
            Variable<int>(value.isSecret ? 1 : 0),
            Variable<String>(secureRef),
            Variable<int>(index),
          ],
        );
      }
    });
    for (final ref in oldRefs.values.whereType<String>()) {
      if (!retainedRefs.contains(ref)) await _secrets.delete(ref);
    }
  }

  Future<void> deleteEnvironment(String id) async {
    final rows = await _db
        .customSelect(
          'SELECT secure_ref FROM environment_values WHERE environment_id = ?',
          variables: [Variable<String>(id)],
        )
        .get();
    await _db.customUpdate(
      'DELETE FROM environments WHERE id = ?',
      variables: [Variable<String>(id)],
    );
    for (final row in rows) {
      final ref = row.readNullable<String>('secure_ref');
      if (ref != null) await _secrets.delete(ref);
    }
  }

  Future<void> cleanOrphanedSecrets() async {
    final rows = await _db
        .customSelect(
          'SELECT secure_ref FROM environment_values WHERE secure_ref IS NOT NULL',
        )
        .get();
    final referenced = {for (final row in rows) row.read<String>('secure_ref')};
    final stored = await _secrets.readAll();
    for (final key in stored.keys) {
      if (key.startsWith(_secretPrefix) && !referenced.contains(key)) {
        await _secrets.delete(key);
      }
    }
  }

  Future<AppSettings> loadSettings() async {
    final row = await _db
        .customSelect(
          'SELECT value_json FROM app_settings WHERE key_name = ?',
          variables: [const Variable<String>('settings')],
        )
        .getSingleOrNull();
    if (row == null) return const AppSettings();
    try {
      return AppSettings.fromJson(
        Map<String, Object?>.from(
          jsonDecode(row.read<String>('value_json')) as Map,
        ),
      );
    } on FormatException {
      return const AppSettings();
    }
  }

  Future<void> saveSettings(AppSettings settings) => _db
      .customInsert(
        '''
      INSERT OR REPLACE INTO app_settings (key_name, value_json)
      VALUES (?, ?)
    ''',
        variables: [
          const Variable<String>('settings'),
          Variable<String>(jsonEncode(settings.toJson())),
        ],
      )
      .then((_) {});

  static HttpFailureKind? _failure(String? name) {
    if (name == null) return null;
    for (final kind in HttpFailureKind.values) {
      if (kind.name == name) return kind;
    }
    return HttpFailureKind.unknown;
  }
}
