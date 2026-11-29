import 'dart:async';
import 'dart:convert';
import 'dart:io';

import '../../core/http/http_failure.dart';
import '../../core/http/models.dart';

abstract interface class HttpTransport {
  Future<ResponseSnapshot> send(
    PreparedRequest request, {
    required CancellationToken cancellationToken,
  });
}

class CancellationToken {
  bool _isCancelled = false;
  final List<void Function()> _callbacks = [];

  bool get isCancelled => _isCancelled;

  void onCancel(void Function() callback) {
    if (_isCancelled) {
      callback();
    } else {
      _callbacks.add(callback);
    }
  }

  void cancel() {
    if (_isCancelled) return;
    _isCancelled = true;
    for (final callback in List<void Function()>.of(_callbacks)) {
      callback();
    }
    _callbacks.clear();
  }
}

class IoHttpTransport implements HttpTransport {
  const IoHttpTransport();

  @override
  Future<ResponseSnapshot> send(
    PreparedRequest request, {
    required CancellationToken cancellationToken,
  }) async {
    if (cancellationToken.isCancelled) {
      throw const HttpFailure(HttpFailureKind.cancelled, 'Request cancelled.');
    }

    final stopwatch = Stopwatch()..start();
    final client = HttpClient()
      ..connectionTimeout = request.timeout
      ..autoUncompress = true;
    HttpClientRequest? activeRequest;
    var timedOut = false;

    cancellationToken.onCancel(() {
      activeRequest?.abort(
        const HttpFailure(HttpFailureKind.cancelled, 'Request cancelled.'),
      );
      client.close(force: true);
    });

    Future<ResponseSnapshot> perform() async {
      try {
        activeRequest = await client.openUrl(request.method, request.uri);
        activeRequest!
          ..followRedirects = request.followRedirects
          ..maxRedirects = 5;
        for (final header in request.headers) {
          activeRequest!.headers.add(
            header.key,
            header.value,
            preserveHeaderCase: true,
          );
        }
        if (request.body.isNotEmpty) activeRequest!.add(request.body);

        final response = await activeRequest!.close();
        final bytes = <int>[];
        var receivedBytes = 0;
        var truncated = false;
        await for (final chunk in response) {
          if (cancellationToken.isCancelled) {
            throw const HttpFailure(
              HttpFailureKind.cancelled,
              'Request cancelled.',
            );
          }
          receivedBytes += chunk.length;
          final remaining = request.maxResponseBytes - bytes.length;
          if (remaining <= 0) {
            truncated = true;
            break;
          }
          if (chunk.length > remaining) {
            bytes.addAll(chunk.take(remaining));
            truncated = true;
            break;
          }
          bytes.addAll(chunk);
        }

        final headers = <String, List<String>>{};
        response.headers.forEach((name, values) {
          headers[name] = List<String>.unmodifiable(values);
        });
        final contentType = response.headers.contentType?.toString();
        final charset = response.headers.contentType?.charset;
        final encoding = charset == null ? utf8 : Encoding.getByName(charset);
        if (encoding == null) {
          throw HttpFailure(
            HttpFailureKind.unsupportedEncoding,
            'Unsupported response encoding: $charset.',
          );
        }
        late final String body;
        try {
          body = encoding == utf8
              ? utf8.decode(bytes, allowMalformed: true)
              : encoding.decode(bytes);
        } on FormatException {
          throw HttpFailure(
            HttpFailureKind.unsupportedEncoding,
            'The response is not valid $charset text.',
            recovery: 'Inspect the raw endpoint response or fix its charset.',
          );
        }
        stopwatch.stop();
        return ResponseSnapshot(
          statusCode: response.statusCode,
          reasonPhrase: response.reasonPhrase,
          headers: headers,
          elapsed: stopwatch.elapsed,
          receivedBytes: receivedBytes,
          body: body,
          contentType: contentType,
          truncated: truncated,
        );
      } on HttpFailure {
        rethrow;
      } on TimeoutException {
        throw const HttpFailure(
          HttpFailureKind.timeout,
          'The request timed out.',
          recovery: 'Increase the timeout or check the destination.',
        );
      } on HandshakeException {
        throw const HttpFailure(
          HttpFailureKind.tls,
          'The TLS certificate or handshake could not be verified.',
          recovery:
              'Check the certificate and device clock. TLS bypass is not supported.',
        );
      } on RedirectException {
        throw const HttpFailure(
          HttpFailureKind.redirect,
          'The redirect limit was exceeded or a redirect was invalid.',
        );
      } on SocketException catch (error) {
        if (cancellationToken.isCancelled) {
          throw const HttpFailure(
            HttpFailureKind.cancelled,
            'Request cancelled.',
          );
        }
        if (timedOut) {
          throw const HttpFailure(
            HttpFailureKind.timeout,
            'The request timed out.',
          );
        }
        final message = error.message.toLowerCase();
        if (message.contains('failed host lookup') ||
            message.contains('name or service not known') ||
            message.contains('nodename nor servname')) {
          throw const HttpFailure(
            HttpFailureKind.dns,
            'The host name could not be resolved.',
          );
        }
        if (message.contains('refused')) {
          throw const HttpFailure(
            HttpFailureKind.connectionRefused,
            'The destination refused the connection.',
          );
        }
        throw const HttpFailure(
          HttpFailureKind.network,
          'The network connection failed.',
          recovery: 'Check connectivity and the destination address.',
        );
      } on HttpException catch (error) {
        throw HttpFailure(
          HttpFailureKind.network,
          error.message.isEmpty ? 'The HTTP exchange failed.' : error.message,
        );
      } catch (_) {
        if (cancellationToken.isCancelled) {
          throw const HttpFailure(
            HttpFailureKind.cancelled,
            'Request cancelled.',
          );
        }
        rethrow;
      }
    }

    try {
      return await perform().timeout(
        request.timeout,
        onTimeout: () {
          timedOut = true;
          activeRequest?.abort(
            const HttpFailure(
              HttpFailureKind.timeout,
              'The request timed out.',
            ),
          );
          client.close(force: true);
          throw const HttpFailure(
            HttpFailureKind.timeout,
            'The request timed out.',
            recovery: 'Increase the timeout or check the destination.',
          );
        },
      );
    } finally {
      stopwatch.stop();
      client.close(force: true);
    }
  }
}
