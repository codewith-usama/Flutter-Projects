import 'dart:developer' as developer;

import 'package:flutter/foundation.dart';

abstract interface class AppLogger {
  void debug(String event, {Map<String, Object?> fields = const {}});

  void warning(
    String event, {
    Object? error,
    Map<String, Object?> fields = const {},
  });
}

final class RedactingLogger implements AppLogger {
  const RedactingLogger();

  static const _blockedKeys = <String>{
    'content',
    'fileName',
    'filename',
    'path',
    'text',
    'uri',
  };

  Map<String, Object?> _safe(Map<String, Object?> fields) => {
    for (final entry in fields.entries)
      if (!_blockedKeys.contains(entry.key)) entry.key: entry.value,
  };

  @override
  void debug(String event, {Map<String, Object?> fields = const {}}) {
    if (!kDebugMode) return;
    developer.log('$event ${_safe(fields)}', name: 'FileWorkbench');
  }

  @override
  void warning(
    String event, {
    Object? error,
    Map<String, Object?> fields = const {},
  }) {
    if (!kDebugMode) return;
    developer.log(
      '$event ${_safe(fields)}',
      name: 'FileWorkbench',
      error: error?.runtimeType,
      level: 900,
    );
  }
}
