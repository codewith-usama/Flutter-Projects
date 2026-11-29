import 'dart:convert';
import 'dart:typed_data';

import '../security/secret_redactor.dart';
import 'http_failure.dart';

enum BodyMode { none, raw, json, form }

extension BodyModeLabel on BodyMode {
  String get label => switch (this) {
    BodyMode.none => 'None',
    BodyMode.raw => 'Raw',
    BodyMode.json => 'JSON',
    BodyMode.form => 'Form',
  };
}

class KeyValueItem {
  const KeyValueItem({
    required this.id,
    this.key = '',
    this.value = '',
    this.enabled = true,
    this.isSecret = false,
  });

  final String id;
  final String key;
  final String value;
  final bool enabled;
  final bool isSecret;

  KeyValueItem copyWith({
    String? key,
    String? value,
    bool? enabled,
    bool? isSecret,
  }) => KeyValueItem(
    id: id,
    key: key ?? this.key,
    value: value ?? this.value,
    enabled: enabled ?? this.enabled,
    isSecret: isSecret ?? this.isSecret,
  );

  Map<String, Object?> toJson({bool redactSecrets = false}) => {
    'id': id,
    'key': key,
    'value': redactSecrets && isSecret ? SecretRedactor.mask : value,
    'enabled': enabled,
    'isSecret': isSecret,
  };

  factory KeyValueItem.fromJson(Map<String, Object?> json) => KeyValueItem(
    id: json['id'] as String? ?? Ids.next('item'),
    key: json['key'] as String? ?? '',
    value: json['value'] as String? ?? '',
    enabled: json['enabled'] as bool? ?? true,
    isSecret: json['isSecret'] as bool? ?? false,
  );
}

class RequestDraft {
  const RequestDraft({
    required this.method,
    required this.url,
    required this.query,
    required this.headers,
    required this.bodyMode,
    required this.body,
    this.timeoutSeconds,
  });

  factory RequestDraft.empty() => const RequestDraft(
    method: 'GET',
    url: '',
    query: [],
    headers: [],
    bodyMode: BodyMode.none,
    body: '',
  );

  final String method;
  final String url;
  final List<KeyValueItem> query;
  final List<KeyValueItem> headers;
  final BodyMode bodyMode;
  final String body;
  final int? timeoutSeconds;

  RequestDraft copyWith({
    String? method,
    String? url,
    List<KeyValueItem>? query,
    List<KeyValueItem>? headers,
    BodyMode? bodyMode,
    String? body,
    int? timeoutSeconds,
    bool clearTimeout = false,
  }) => RequestDraft(
    method: method ?? this.method,
    url: url ?? this.url,
    query: query ?? this.query,
    headers: headers ?? this.headers,
    bodyMode: bodyMode ?? this.bodyMode,
    body: body ?? this.body,
    timeoutSeconds: clearTimeout ? null : timeoutSeconds ?? this.timeoutSeconds,
  );

  RequestDraft redactedForStorage() => copyWith(
    url: SecretRedactor.redactUrl(url),
    query: [
      for (final item in query)
        item.copyWith(
          value: item.isSecret
              ? SecretRedactor.redactSecretValue(item.value)
              : item.value,
        ),
    ],
    headers: [
      for (final item in headers)
        item.copyWith(
          value: item.isSecret
              ? SecretRedactor.redactSecretValue(item.value)
              : item.value,
        ),
    ],
    body: SecretRedactor.redactText(body),
  );

  Map<String, Object?> toJson({bool redactSecrets = false}) => {
    'method': method,
    'url': url,
    'query': [
      for (final item in query) item.toJson(redactSecrets: redactSecrets),
    ],
    'headers': [
      for (final item in headers) item.toJson(redactSecrets: redactSecrets),
    ],
    'bodyMode': bodyMode.name,
    'body': redactSecrets ? SecretRedactor.redactText(body) : body,
    'timeoutSeconds': timeoutSeconds,
  };

  factory RequestDraft.fromJson(Map<String, Object?> json) => RequestDraft(
    method: json['method'] as String? ?? 'GET',
    url: json['url'] as String? ?? '',
    query: _items(json['query']),
    headers: _items(json['headers']),
    bodyMode: BodyMode.values.firstWhere(
      (value) => value.name == json['bodyMode'],
      orElse: () => BodyMode.none,
    ),
    body: json['body'] as String? ?? '',
    timeoutSeconds: json['timeoutSeconds'] as int?,
  );

  static List<KeyValueItem> _items(Object? value) {
    if (value is! List) return const [];
    return [
      for (final item in value)
        if (item is Map) KeyValueItem.fromJson(Map<String, Object?>.from(item)),
    ];
  }
}

class PreparedRequest {
  const PreparedRequest({
    required this.method,
    required this.uri,
    required this.headers,
    required this.body,
    required this.timeout,
    required this.followRedirects,
    required this.maxResponseBytes,
  });

  final String method;
  final Uri uri;
  final List<KeyValueItem> headers;
  final Uint8List body;
  final Duration timeout;
  final bool followRedirects;
  final int maxResponseBytes;
}

class ResponseSnapshot {
  const ResponseSnapshot({
    required this.statusCode,
    required this.reasonPhrase,
    required this.headers,
    required this.elapsed,
    required this.receivedBytes,
    required this.body,
    required this.contentType,
    required this.truncated,
  });

  final int statusCode;
  final String reasonPhrase;
  final Map<String, List<String>> headers;
  final Duration elapsed;
  final int receivedBytes;
  final String body;
  final String? contentType;
  final bool truncated;

  bool get isJson =>
      contentType?.toLowerCase().contains('json') == true ||
      body.trimLeft().startsWith('{') ||
      body.trimLeft().startsWith('[');

  String? prettyJson() {
    if (!isJson || body.length > 300000) return null;
    try {
      return const JsonEncoder.withIndent('  ').convert(jsonDecode(body));
    } on FormatException {
      return null;
    }
  }
}

class HistoryEntry {
  const HistoryEntry({
    required this.id,
    required this.request,
    required this.createdAt,
    this.statusCode,
    this.elapsedMs,
    this.responseBytes,
    this.failureKind,
  });

  final String id;
  final RequestDraft request;
  final DateTime createdAt;
  final int? statusCode;
  final int? elapsedMs;
  final int? responseBytes;
  final HttpFailureKind? failureKind;
}

class SavedRequest {
  const SavedRequest({
    required this.id,
    required this.name,
    required this.folder,
    required this.request,
    required this.sortOrder,
  });

  final String id;
  final String name;
  final String folder;
  final RequestDraft request;
  final int sortOrder;

  SavedRequest copyWith({
    String? id,
    String? name,
    String? folder,
    RequestDraft? request,
    int? sortOrder,
  }) => SavedRequest(
    id: id ?? this.id,
    name: name ?? this.name,
    folder: folder ?? this.folder,
    request: request ?? this.request,
    sortOrder: sortOrder ?? this.sortOrder,
  );
}

class EnvironmentValue {
  const EnvironmentValue({
    required this.id,
    required this.key,
    required this.value,
    required this.isSecret,
  });

  final String id;
  final String key;
  final String value;
  final bool isSecret;

  EnvironmentValue copyWith({String? key, String? value, bool? isSecret}) =>
      EnvironmentValue(
        id: id,
        key: key ?? this.key,
        value: value ?? this.value,
        isSecret: isSecret ?? this.isSecret,
      );
}

class Environment {
  const Environment({
    required this.id,
    required this.name,
    required this.values,
    required this.isActive,
  });

  final String id;
  final String name;
  final List<EnvironmentValue> values;
  final bool isActive;

  Environment copyWith({
    String? name,
    List<EnvironmentValue>? values,
    bool? isActive,
  }) => Environment(
    id: id,
    name: name ?? this.name,
    values: values ?? this.values,
    isActive: isActive ?? this.isActive,
  );
}

enum AppThemePreference { system, light, dark }

class AppSettings {
  const AppSettings({
    this.theme = AppThemePreference.system,
    this.followRedirects = true,
    this.timeoutSeconds = 30,
    this.maxResponseBytes = 2 * 1024 * 1024,
    this.historyLimit = 100,
    this.allowCleartext = false,
  });

  final AppThemePreference theme;
  final bool followRedirects;
  final int timeoutSeconds;
  final int maxResponseBytes;
  final int historyLimit;
  final bool allowCleartext;

  AppSettings copyWith({
    AppThemePreference? theme,
    bool? followRedirects,
    int? timeoutSeconds,
    int? maxResponseBytes,
    int? historyLimit,
    bool? allowCleartext,
  }) => AppSettings(
    theme: theme ?? this.theme,
    followRedirects: followRedirects ?? this.followRedirects,
    timeoutSeconds: timeoutSeconds ?? this.timeoutSeconds,
    maxResponseBytes: maxResponseBytes ?? this.maxResponseBytes,
    historyLimit: historyLimit ?? this.historyLimit,
    allowCleartext: allowCleartext ?? this.allowCleartext,
  );

  Map<String, Object?> toJson() => {
    'theme': theme.name,
    'followRedirects': followRedirects,
    'timeoutSeconds': timeoutSeconds,
    'maxResponseBytes': maxResponseBytes,
    'historyLimit': historyLimit,
    'allowCleartext': allowCleartext,
  };

  factory AppSettings.fromJson(Map<String, Object?> json) => AppSettings(
    theme: AppThemePreference.values.firstWhere(
      (value) => value.name == json['theme'],
      orElse: () => AppThemePreference.system,
    ),
    followRedirects: json['followRedirects'] as bool? ?? true,
    timeoutSeconds: json['timeoutSeconds'] as int? ?? 30,
    maxResponseBytes: json['maxResponseBytes'] as int? ?? 2 * 1024 * 1024,
    historyLimit: json['historyLimit'] as int? ?? 100,
    allowCleartext: json['allowCleartext'] as bool? ?? false,
  );
}

class Ids {
  Ids._();

  static int _counter = 0;

  static String next(String prefix) =>
      '$prefix-${DateTime.now().microsecondsSinceEpoch}-${_counter++}';
}
