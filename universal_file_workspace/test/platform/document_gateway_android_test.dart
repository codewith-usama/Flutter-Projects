import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:universal_file_workspace/core/errors/app_failure.dart';
import 'package:universal_file_workspace/platform/documents/document_gateway_android.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  const channel = MethodChannel('test/documents');
  final gateway = AndroidDocumentGateway(channel: channel);
  final messenger =
      TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger;

  tearDown(() => messenger.setMockMethodCallHandler(channel, null));

  test('pickDocuments sends MIME constraints and decodes metadata', () async {
    MethodCall? received;
    messenger.setMockMethodCallHandler(channel, (call) async {
      received = call;
      return [
        {
          'uri': 'content://provider/document/1',
          'displayName': 'one.pdf',
          'mimeType': 'application/pdf',
          'sizeBytes': 12,
          'modifiedAtMillis': 1000,
          'persistedRead': true,
          'canRead': true,
        },
      ];
    });
    final files = await gateway.pickDocuments(
      allowMultiple: true,
      mimeTypes: const ['application/pdf'],
    );
    expect(received?.method, 'pickDocuments');
    expect(received?.arguments, {
      'allowMultiple': true,
      'mimeTypes': ['application/pdf'],
    });
    expect(files.single.displayName, 'one.pdf');
    expect(files.single.persistedRead, isTrue);
  });

  test('cancelled picker produces an empty list', () async {
    messenger.setMockMethodCallHandler(channel, (_) async => null);
    expect(await gateway.pickDocuments(allowMultiple: false), isEmpty);
  });

  test('readHeader clamps request and preserves bytes', () async {
    messenger.setMockMethodCallHandler(channel, (call) async {
      expect(call.method, 'readHeader');
      expect((call.arguments as Map<Object?, Object?>)['maxBytes'], 65536);
      return Uint8List.fromList([1, 2, 3]);
    });
    expect(await gateway.readHeader('content://x', maxBytes: 999999), [
      1,
      2,
      3,
    ]);
  });

  test('reads available cache capacity from native Android', () async {
    messenger.setMockMethodCallHandler(channel, (call) async {
      expect(call.method, 'availableCacheBytes');
      return 987654321;
    });
    expect(await gateway.availableCacheBytes(), 987654321);
  });

  test('copy methods pass paths but never transfer file bytes', () async {
    final calls = <MethodCall>[];
    messenger.setMockMethodCallHandler(channel, (call) async {
      calls.add(call);
      return null;
    });
    await gateway.copyUriToTemp(
      uri: 'content://x',
      targetPath: '/cache/input.pdf',
      operationId: 'op',
    );
    await gateway.copyTempToUri(
      sourcePath: '/cache/output.pdf',
      destinationUri: 'content://destination',
      operationId: 'export',
    );
    expect(calls.map((call) => call.method), [
      'copyUriToTemp',
      'copyTempToUri',
    ]);
    for (final call in calls) {
      expect(call.arguments, isA<Map<Object?, Object?>>());
      expect(
        (call.arguments as Map<Object?, Object?>).values,
        isNot(contains(isA<Uint8List>())),
      );
    }
  });

  test('maps native permission error to typed failure', () async {
    messenger.setMockMethodCallHandler(
      channel,
      (_) async => throw PlatformException(
        code: 'permission_revoked',
        message: 'Access expired',
      ),
    );
    await expectLater(
      gateway.verifyAccess('content://revoked'),
      throwsA(
        isA<AppFailure>().having(
          (failure) => failure.code,
          'code',
          FailureCode.permissionRevoked,
        ),
      ),
    );
  });

  test('rejects incomplete native metadata', () async {
    messenger.setMockMethodCallHandler(
      channel,
      (_) async => <Object?, Object?>{},
    );
    await expectLater(
      gateway.queryMetadata('content://bad'),
      throwsA(isA<AppFailure>()),
    );
  });
}
