import 'dart:async';
import 'dart:io';
import 'dart:typed_data';

import 'package:flutter_test/flutter_test.dart';
import 'package:http_pocket/core/http/http_failure.dart';
import 'package:http_pocket/core/http/models.dart';
import 'package:http_pocket/data/http/http_transport.dart';

void main() {
  late HttpServer server;
  late StreamSubscription<HttpRequest> subscription;

  setUp(() async {
    server = await HttpServer.bind(InternetAddress.loopbackIPv4, 0);
    subscription = server.listen((request) async {
      if (request.uri.path == '/large') {
        request.response.headers.contentType = ContentType.text;
        request.response.add(List<int>.filled(256, 65));
        await request.response.close();
      } else if (request.uri.path == '/invalid-ascii') {
        request.response.headers.contentType = ContentType(
          'text',
          'plain',
          charset: 'us-ascii',
        );
        request.response.add(<int>[0xff]);
        await request.response.close();
      } else if (request.uri.path == '/slow') {
        await Future<void>.delayed(const Duration(seconds: 1));
        request.response.write('late');
        await request.response.close();
      } else if (request.uri.path == '/redirect-loop') {
        request.response.statusCode = HttpStatus.found;
        request.response.headers.set(
          HttpHeaders.locationHeader,
          '/redirect-loop',
        );
        await request.response.close();
      } else {
        request.response.headers.contentType = ContentType.json;
        request.response.write('{"ok":true}');
        await request.response.close();
      }
    });
  });

  tearDown(() async {
    await subscription.cancel();
    await server.close(force: true);
  });

  test('streams a response and records metadata', () async {
    final result = await const IoHttpTransport().send(
      _request(server, '/json'),
      cancellationToken: CancellationToken(),
    );

    expect(result.statusCode, 200);
    expect(result.body, '{"ok":true}');
    expect(result.receivedBytes, 11);
    expect(result.isJson, isTrue);
    expect(result.truncated, isFalse);
  });

  test('stops retaining bytes at the configured cap', () async {
    final result = await const IoHttpTransport().send(
      _request(server, '/large', maxBytes: 32),
      cancellationToken: CancellationToken(),
    );

    expect(result.truncated, isTrue);
    expect(result.body.length, 32);
    expect(result.receivedBytes, greaterThanOrEqualTo(32));
  });

  test('cancels an in-flight request', () async {
    final token = CancellationToken();
    final future = const IoHttpTransport().send(
      _request(server, '/slow'),
      cancellationToken: token,
    );
    Timer(const Duration(milliseconds: 30), token.cancel);

    await expectLater(
      future,
      throwsA(
        isA<HttpFailure>().having(
          (failure) => failure.kind,
          'kind',
          HttpFailureKind.cancelled,
        ),
      ),
    );
  });

  test('maps malformed declared charset to unsupported encoding', () async {
    await expectLater(
      const IoHttpTransport().send(
        _request(server, '/invalid-ascii'),
        cancellationToken: CancellationToken(),
      ),
      throwsA(
        isA<HttpFailure>().having(
          (failure) => failure.kind,
          'kind',
          HttpFailureKind.unsupportedEncoding,
        ),
      ),
    );
  });

  test('maps an overall deadline to timeout', () async {
    await expectLater(
      const IoHttpTransport().send(
        _request(server, '/slow', timeout: const Duration(milliseconds: 30)),
        cancellationToken: CancellationToken(),
      ),
      throwsA(
        isA<HttpFailure>().having(
          (failure) => failure.kind,
          'kind',
          HttpFailureKind.timeout,
        ),
      ),
    );
  });

  test('maps redirect loops after the fixed redirect limit', () async {
    await expectLater(
      const IoHttpTransport().send(
        _request(server, '/redirect-loop'),
        cancellationToken: CancellationToken(),
      ),
      throwsA(
        isA<HttpFailure>().having(
          (failure) => failure.kind,
          'kind',
          HttpFailureKind.redirect,
        ),
      ),
    );
  });
}

PreparedRequest _request(
  HttpServer server,
  String path, {
  int maxBytes = 1024,
  Duration timeout = const Duration(seconds: 2),
}) => PreparedRequest(
  method: 'GET',
  uri: Uri.parse('http://${server.address.address}:${server.port}$path'),
  headers: const [],
  body: Uint8List(0),
  timeout: timeout,
  followRedirects: true,
  maxResponseBytes: maxBytes,
);
