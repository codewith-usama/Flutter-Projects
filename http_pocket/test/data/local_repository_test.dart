import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:http_pocket/core/http/http_failure.dart';
import 'package:http_pocket/core/http/models.dart';
import 'package:http_pocket/core/security/secret_redactor.dart';
import 'package:http_pocket/data/persistence/app_database.dart';
import 'package:http_pocket/data/persistence/local_repository.dart';
import 'package:http_pocket/data/persistence/secret_store.dart';

void main() {
  late AppDatabase database;
  late FakeSecretStore secrets;
  late LocalRepository repository;

  setUp(() {
    database = AppDatabase(NativeDatabase.memory());
    secrets = FakeSecretStore();
    repository = LocalRepository(database, secrets);
  });

  tearDown(() => database.close());

  test(
    'stores secret values by reference and cleans them on deletion',
    () async {
      final environment = Environment(
        id: 'env',
        name: 'Test',
        isActive: true,
        values: const [
          EnvironmentValue(
            id: 'value',
            key: 'apiKey',
            value: 'very-secret',
            isSecret: true,
          ),
        ],
      );
      await repository.saveEnvironment(environment, 0);

      final row = await database
          .customSelect('SELECT * FROM environment_values')
          .getSingle();
      expect(row.readNullable<String>('plain_value'), isNull);
      expect(row.read<String>('secure_ref'), isNotEmpty);
      expect(secrets.values.values, contains('very-secret'));
      expect(
        (await repository.loadEnvironments()).single.values.single.value,
        'very-secret',
      );

      await repository.deleteEnvironment('env');
      expect(secrets.values, isEmpty);
    },
  );

  test('removes orphaned secure values', () async {
    secrets.values['http-pocket:environment:old:value'] = 'orphan';
    secrets.values['another-app:key'] = 'untouched';

    await repository.load();

    expect(
      secrets.values,
      isNot(contains('http-pocket:environment:old:value')),
    );
    expect(secrets.values['another-app:key'], 'untouched');
  });

  test('bounds history and redacts marked secrets', () async {
    final request = RequestDraft.empty().copyWith(
      method: 'POST',
      url: 'https://example.com?token=url-secret',
      headers: const [
        KeyValueItem(
          id: 'auth',
          key: 'Authorization',
          value: 'Bearer header-secret',
          isSecret: true,
        ),
      ],
      bodyMode: BodyMode.json,
      body: '{"password":"body-secret"}',
    );
    for (var index = 0; index < 3; index++) {
      await repository.addHistory(
        request,
        failure: const HttpFailure(HttpFailureKind.timeout, 'Timeout'),
        limit: 2,
      );
    }

    final history = await repository.loadHistory();
    expect(history, hasLength(2));
    expect(history.first.request.headers.single.value, SecretRedactor.mask);
    expect(history.first.request.url, isNot(contains('url-secret')));
    expect(history.first.request.body, isNot(contains('body-secret')));
  });

  test('persists settings and saved request redaction', () async {
    const settings = AppSettings(
      theme: AppThemePreference.dark,
      allowCleartext: true,
      historyLimit: 25,
    );
    await repository.saveSettings(settings);
    expect((await repository.loadSettings()).theme, AppThemePreference.dark);

    final saved = SavedRequest(
      id: 'saved',
      name: 'Private',
      folder: 'Demo',
      sortOrder: 0,
      request: RequestDraft.empty().copyWith(
        url: 'https://example.com',
        headers: const [
          KeyValueItem(
            id: 'h',
            key: 'X-API-Key',
            value: 'secret',
            isSecret: true,
          ),
        ],
      ),
    );
    await repository.saveRequest(saved);
    expect(
      (await repository.loadSavedRequests())
          .single
          .request
          .headers
          .single
          .value,
      SecretRedactor.mask,
    );
  });
}

class FakeSecretStore implements SecretStore {
  final Map<String, String> values = {};

  @override
  Future<void> delete(String key) async => values.remove(key);

  @override
  Future<String?> read(String key) async => values[key];

  @override
  Future<Map<String, String>> readAll() async => Map.of(values);

  @override
  Future<void> write(String key, String value) async => values[key] = value;
}
