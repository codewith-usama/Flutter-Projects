import '../security/secret_redactor.dart';
import 'http_failure.dart';
import 'models.dart';

class CurlCodec {
  const CurlCodec();

  RequestDraft parse(String source) {
    final tokens = _tokenize(source.trim());
    if (tokens.isEmpty || tokens.first != 'curl') {
      throw const HttpFailure(
        HttpFailureKind.invalidRequest,
        'A cURL command must begin with curl.',
      );
    }

    var method = 'GET';
    var url = '';
    var body = '';
    var bodyMode = BodyMode.none;
    final headers = <KeyValueItem>[];

    for (var index = 1; index < tokens.length; index++) {
      final token = tokens[index];
      String nextValue(String option) {
        if (index + 1 >= tokens.length) {
          throw HttpFailure(
            HttpFailureKind.invalidRequest,
            '$option requires a value.',
          );
        }
        return tokens[++index];
      }

      switch (token) {
        case '-X':
        case '--request':
          method = nextValue(token).toUpperCase();
          break;
        case '-H':
        case '--header':
          final line = nextValue(token);
          final separator = line.indexOf(':');
          if (separator <= 0) {
            throw const HttpFailure(
              HttpFailureKind.invalidRequest,
              'Each cURL header must use the form Name: value.',
            );
          }
          final name = line.substring(0, separator).trim();
          headers.add(
            KeyValueItem(
              id: Ids.next('header'),
              key: name,
              value: line.substring(separator + 1).trimLeft(),
              isSecret: SecretRedactor.isSensitiveName(name),
            ),
          );
          break;
        case '-d':
        case '--data':
        case '--data-raw':
          body = nextValue(token);
          if (method == 'GET') method = 'POST';
          bodyMode = _bodyModeFor(headers, body);
          break;
        case '--url':
          url = nextValue(token);
          break;
        case '--compressed':
        case '-s':
        case '--silent':
          break;
        default:
          if (token.startsWith('-')) {
            throw HttpFailure(
              HttpFailureKind.invalidRequest,
              'Unsupported cURL option: $token',
              recovery: 'Supported options: -X, -H, -d/--data, and --url.',
            );
          }
          if (url.isNotEmpty) {
            throw const HttpFailure(
              HttpFailureKind.invalidRequest,
              'The cURL command contains more than one URL.',
            );
          }
          url = token;
      }
    }

    if (url.isEmpty) {
      throw const HttpFailure(
        HttpFailureKind.invalidRequest,
        'The cURL command does not contain a URL.',
      );
    }
    return RequestDraft(
      method: method,
      url: url,
      query: const [],
      headers: headers,
      bodyMode: bodyMode,
      body: body,
    );
  }

  String export(RequestDraft draft) {
    final parts = <String>['curl', '-X', _quote(draft.method)];
    for (final header in draft.headers.where((item) => item.enabled)) {
      final value =
          header.isSecret || SecretRedactor.isSensitiveName(header.key)
          ? SecretRedactor.mask
          : header.value;
      parts.addAll(['-H', _quote('${header.key}: $value')]);
    }
    if (draft.bodyMode != BodyMode.none && draft.body.isNotEmpty) {
      parts.addAll([
        '--data-raw',
        _quote(SecretRedactor.redactText(draft.body)),
      ]);
    }
    parts.add(_quote(draft.url));
    return parts.join(' ');
  }

  static BodyMode _bodyModeFor(List<KeyValueItem> headers, String body) {
    final matching = headers.where(
      (item) => item.key.toLowerCase() == 'content-type',
    );
    final contentType = matching.isEmpty
        ? null
        : matching.first.value.toLowerCase();
    if (contentType?.contains('application/json') == true ||
        body.trimLeft().startsWith('{') ||
        body.trimLeft().startsWith('[')) {
      return BodyMode.json;
    }
    if (contentType?.contains('application/x-www-form-urlencoded') == true) {
      return BodyMode.form;
    }
    return BodyMode.raw;
  }

  static String _quote(String value) => "'${value.replaceAll("'", "'\\''")}'";

  static List<String> _tokenize(String source) {
    if (source.contains(RegExp(r'[`\n\r;|<>]')) ||
        source.contains(r'$(') ||
        source.contains(r'${')) {
      throw const HttpFailure(
        HttpFailureKind.invalidRequest,
        'Shell expansion, pipes, redirects, and multiple commands are not supported.',
      );
    }
    final tokens = <String>[];
    final buffer = StringBuffer();
    String? quote;
    var escaping = false;

    void flush() {
      if (buffer.isNotEmpty) {
        tokens.add(buffer.toString());
        buffer.clear();
      }
    }

    for (var index = 0; index < source.length; index++) {
      final char = source[index];
      if (escaping) {
        buffer.write(char);
        escaping = false;
      } else if (char == r'\' && quote != "'") {
        escaping = true;
      } else if (quote != null) {
        if (char == quote) {
          quote = null;
        } else {
          buffer.write(char);
        }
      } else if (char == "'" || char == '"') {
        quote = char;
      } else if (char.trim().isEmpty) {
        flush();
      } else {
        buffer.write(char);
      }
    }
    if (quote != null || escaping) {
      throw const HttpFailure(
        HttpFailureKind.invalidRequest,
        'The cURL command has an unfinished quote or escape.',
      );
    }
    flush();
    return tokens;
  }
}
