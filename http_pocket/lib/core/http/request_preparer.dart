import 'dart:convert';
import 'dart:typed_data';

import '../security/secret_redactor.dart';
import 'http_failure.dart';
import 'models.dart';

class RequestPreparer {
  const RequestPreparer();

  static const supportedMethods = <String>[
    'GET',
    'POST',
    'PUT',
    'PATCH',
    'DELETE',
    'HEAD',
    'OPTIONS',
  ];

  PreparedRequest prepare(RequestDraft draft, AppSettings settings) {
    final method = draft.method.trim().toUpperCase();
    if (!RegExp(r'^[A-Z][A-Z0-9!#$%&*+.^_`|~-]{0,31}$').hasMatch(method)) {
      throw const HttpFailure(
        HttpFailureKind.invalidRequest,
        'The HTTP method is invalid.',
      );
    }

    if (draft.url.contains(SecretRedactor.mask) ||
        draft.body.contains(SecretRedactor.mask)) {
      throw const HttpFailure(
        HttpFailureKind.invalidRequest,
        'This request contains a redacted value.',
        recovery: 'Re-enter the secret or use a secret environment variable.',
      );
    }
    final base = Uri.tryParse(draft.url.trim());
    if (base == null ||
        !base.hasScheme ||
        !base.hasAuthority ||
        base.host.isEmpty ||
        (base.scheme != 'https' && base.scheme != 'http')) {
      throw const HttpFailure(
        HttpFailureKind.invalidUrl,
        'Enter a complete http:// or https:// URL.',
      );
    }
    if (base.userInfo.isNotEmpty) {
      throw const HttpFailure(
        HttpFailureKind.invalidUrl,
        'Credentials in URLs are not supported. Use the Auth tab.',
      );
    }
    if (base.scheme == 'http' && !settings.allowCleartext) {
      throw const HttpFailure(
        HttpFailureKind.cleartextBlocked,
        'Cleartext HTTP is disabled.',
        recovery:
            'Enable it in Settings only for a trusted development target.',
      );
    }

    final query = <String, List<String>>{
      for (final entry in base.queryParametersAll.entries)
        entry.key: List<String>.of(entry.value),
    };
    for (final entry in draft.query.where((item) => item.enabled)) {
      if (entry.key.trim().isEmpty) continue;
      if (entry.value == SecretRedactor.mask) {
        throw const HttpFailure(
          HttpFailureKind.invalidRequest,
          'A query parameter contains a redacted secret.',
          recovery: 'Re-enter the secret or use a secret environment variable.',
        );
      }
      query.putIfAbsent(entry.key, () => <String>[]).add(entry.value);
    }
    final uri = base.replace(queryParameters: query);

    if ((method == 'GET' || method == 'HEAD') &&
        draft.bodyMode != BodyMode.none &&
        draft.body.isNotEmpty) {
      throw HttpFailure(
        HttpFailureKind.invalidRequest,
        '$method requests cannot include a body in HTTP Pocket.',
      );
    }

    final headers = <KeyValueItem>[];
    for (final header in draft.headers.where((item) => item.enabled)) {
      final name = header.key.trim();
      if (name.isEmpty) continue;
      if (header.value == SecretRedactor.mask) {
        throw const HttpFailure(
          HttpFailureKind.invalidRequest,
          'A header contains a redacted secret.',
          recovery: 'Re-enter the secret or use a secret environment variable.',
        );
      }
      if (name.contains(RegExp(r'[\r\n:]')) ||
          header.value.contains(RegExp(r'[\r\n]'))) {
        throw const HttpFailure(
          HttpFailureKind.invalidRequest,
          'Header names and values cannot contain line breaks.',
        );
      }
      headers.add(
        header.copyWith(
          key: name,
          isSecret: header.isSecret || SecretRedactor.isSensitiveName(name),
        ),
      );
    }

    Uint8List body = Uint8List(0);
    if (draft.bodyMode != BodyMode.none) {
      if (draft.bodyMode == BodyMode.json) {
        try {
          jsonDecode(draft.body);
        } on FormatException {
          throw const HttpFailure(
            HttpFailureKind.invalidRequest,
            'The JSON body is not valid JSON.',
          );
        }
      }
      body = Uint8List.fromList(utf8.encode(draft.body));
      final hasContentType = headers.any(
        (item) => item.key.toLowerCase() == 'content-type',
      );
      if (!hasContentType) {
        final contentType = switch (draft.bodyMode) {
          BodyMode.json => 'application/json; charset=utf-8',
          BodyMode.form => 'application/x-www-form-urlencoded; charset=utf-8',
          BodyMode.raw => 'text/plain; charset=utf-8',
          BodyMode.none => '',
        };
        headers.add(
          KeyValueItem(
            id: Ids.next('content-type'),
            key: 'Content-Type',
            value: contentType,
          ),
        );
      }
    }

    return PreparedRequest(
      method: method,
      uri: uri,
      headers: headers,
      body: body,
      timeout: Duration(
        seconds: draft.timeoutSeconds ?? settings.timeoutSeconds,
      ),
      followRedirects: settings.followRedirects,
      maxResponseBytes: settings.maxResponseBytes,
    );
  }
}
