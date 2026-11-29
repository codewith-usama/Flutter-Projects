import 'dart:convert';

import 'package:flutter_test/flutter_test.dart';
import 'package:http_pocket/core/http/auth_header.dart';
import 'package:http_pocket/core/http/curl_codec.dart';
import 'package:http_pocket/core/http/http_failure.dart';
import 'package:http_pocket/core/http/models.dart';
import 'package:http_pocket/core/http/request_preparer.dart';
import 'package:http_pocket/core/http/variable_resolver.dart';
import 'package:http_pocket/core/security/secret_redactor.dart';

void main() {
  test('auth helpers encode Bearer and Basic headers locally', () {
    expect(AuthHeader.bearer('  token  '), 'Bearer token');
    expect(AuthHeader.basic('user', 'pass'), 'Basic dXNlcjpwYXNz');
  });

  group('VariableResolver', () {
    const resolver = VariableResolver();

    test('resolves nested variables in documented request fields', () {
      final draft = RequestDraft.empty().copyWith(
        url: '{{baseUrl}}/users/{{userId}}',
        headers: const [
          KeyValueItem(
            id: 'h',
            key: 'Authorization',
            value: 'Bearer {{token}}',
          ),
        ],
        bodyMode: BodyMode.json,
        body: '{"owner":"{{userId}}"}',
      );
      final resolved = resolver.resolveDraft(draft, {
        'host': 'example.com',
        'baseUrl': 'https://{{host}}',
        'userId': '42',
        'token': 'secret',
      });

      expect(resolved.url, 'https://example.com/users/42');
      expect(resolved.headers.single.value, 'Bearer secret');
      expect(resolved.body, '{"owner":"42"}');
      expect(draft.headers.single.value, 'Bearer {{token}}');
    });

    test('reports unresolved and cyclic variables', () {
      expect(
        () => resolver.resolve('{{missing}}', const {}),
        throwsA(isA<VariableResolutionException>()),
      );
      expect(
        () => resolver.resolve('{{a}}', const {'a': '{{b}}', 'b': '{{a}}'}),
        throwsA(
          isA<VariableResolutionException>().having(
            (error) => error.message,
            'message',
            contains('cycle'),
          ),
        ),
      );
    });
  });

  group('SecretRedactor', () {
    test('detects common secret names and masks URL/body data', () {
      expect(SecretRedactor.isSensitiveName('X-API-Key'), isTrue);
      expect(SecretRedactor.isSensitiveName('Authorization'), isTrue);
      expect(SecretRedactor.isSensitiveName('Accept'), isFalse);
      expect(
        SecretRedactor.redactUrl('https://example.com?a=1&token=abc'),
        contains('token=%E2%80%A2%E2%80%A2'),
      );
      expect(
        SecretRedactor.redactText('{"password":"hunter2"}'),
        isNot(contains('hunter2')),
      );
      expect(
        SecretRedactor.redactSecretValue('Bearer {{token}}'),
        'Bearer {{token}}',
      );
      expect(SecretRedactor.redactSecretValue('literal'), SecretRedactor.mask);
    });
  });

  group('CurlCodec', () {
    const codec = CurlCodec();

    test('imports supported options and marks secret headers', () {
      final draft = codec.parse(
        "curl -X POST -H 'Content-Type: application/json' "
        "-H 'Authorization: Bearer abc' -d '{\"ok\":true}' "
        "'https://example.com/items'",
      );

      expect(draft.method, 'POST');
      expect(draft.bodyMode, BodyMode.json);
      expect(jsonDecode(draft.body), {'ok': true});
      expect(draft.headers.last.isSecret, isTrue);
    });

    test('masks secrets on export', () {
      final output = codec.export(
        RequestDraft.empty().copyWith(
          url: 'https://example.com',
          headers: const [
            KeyValueItem(
              id: 'auth',
              key: 'Authorization',
              value: 'Bearer real-token',
              isSecret: true,
            ),
          ],
        ),
      );

      expect(output, contains(SecretRedactor.mask));
      expect(output, isNot(contains('real-token')));
    });

    test('rejects shell execution and unsupported options', () {
      expect(
        () => codec.parse('curl https://example.com | sh'),
        throwsA(isA<HttpFailure>()),
      );
      expect(
        () => codec.parse('curl --form file=@x https://example.com'),
        throwsA(isA<HttpFailure>()),
      );
    });
  });

  group('RequestPreparer', () {
    const preparer = RequestPreparer();

    test('preserves duplicate query values and applies JSON headers', () {
      final prepared = preparer.prepare(
        RequestDraft.empty().copyWith(
          method: 'POST',
          url: 'https://example.com/search?tag=one',
          query: const [
            KeyValueItem(id: 'q1', key: 'tag', value: 'two'),
            KeyValueItem(id: 'q2', key: 'q', value: 'hello world'),
          ],
          bodyMode: BodyMode.json,
          body: '{"ok":true}',
        ),
        const AppSettings(),
      );

      expect(prepared.uri.queryParametersAll['tag'], ['one', 'two']);
      expect(prepared.uri.queryParameters['q'], 'hello world');
      expect(
        prepared.headers.any(
          (header) =>
              header.key == 'Content-Type' && header.value.contains('json'),
        ),
        isTrue,
      );
    });

    test('blocks cleartext by default and allows deliberate opt-in', () {
      final draft = RequestDraft.empty().copyWith(url: 'http://10.0.2.2:8080');
      expect(
        () => preparer.prepare(draft, const AppSettings()),
        throwsA(
          isA<HttpFailure>().having(
            (failure) => failure.kind,
            'kind',
            HttpFailureKind.cleartextBlocked,
          ),
        ),
      );
      expect(
        preparer
            .prepare(draft, const AppSettings(allowCleartext: true))
            .uri
            .host,
        '10.0.2.2',
      );
    });

    test('rejects credentials in URL, invalid JSON, and GET body', () {
      expect(
        () => preparer.prepare(
          RequestDraft.empty().copyWith(url: 'https://user:pass@example.com'),
          const AppSettings(),
        ),
        throwsA(isA<HttpFailure>()),
      );
      expect(
        () => preparer.prepare(
          RequestDraft.empty().copyWith(
            url: 'https://example.com',
            headers: const [
              KeyValueItem(
                id: 'h',
                key: 'Authorization',
                value: SecretRedactor.mask,
                isSecret: true,
              ),
            ],
          ),
          const AppSettings(),
        ),
        throwsA(isA<HttpFailure>()),
      );
      expect(
        () => preparer.prepare(
          RequestDraft.empty().copyWith(
            method: 'POST',
            url: 'https://example.com',
            bodyMode: BodyMode.json,
            body: '{bad',
          ),
          const AppSettings(),
        ),
        throwsA(isA<HttpFailure>()),
      );
      expect(
        () => preparer.prepare(
          RequestDraft.empty().copyWith(
            url: 'https://example.com',
            bodyMode: BodyMode.raw,
            body: 'body',
          ),
          const AppSettings(),
        ),
        throwsA(isA<HttpFailure>()),
      );
    });
  });
}
