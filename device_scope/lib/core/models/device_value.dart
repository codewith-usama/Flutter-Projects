enum ValueAvailability { available, unavailable, unsupported }

final class DeviceValue<T> {
  const DeviceValue.available(this.value)
    : availability = ValueAvailability.available;

  const DeviceValue.unavailable()
    : availability = ValueAvailability.unavailable,
      value = null;

  const DeviceValue.unsupported()
    : availability = ValueAvailability.unsupported,
      value = null;

  final ValueAvailability availability;
  final T? value;

  bool get isAvailable => availability == ValueAvailability.available;

  static DeviceValue<T> decode<T>(
    Object? raw,
    T Function(Object? value) decodeValue,
    String path,
  ) {
    final map = _stringMap(raw, path);
    final status = map['status'];
    if (status == 'unavailable') return const DeviceValue.unavailable();
    if (status == 'unsupported') return const DeviceValue.unsupported();
    if (status != 'available') {
      throw DeviceSchemaException('$path.status is invalid.');
    }
    if (!map.containsKey('value')) {
      throw DeviceSchemaException('$path.value is missing.');
    }
    return DeviceValue.available(decodeValue(map['value']));
  }
}

final class DeviceSchemaException implements Exception {
  const DeviceSchemaException(this.message);

  final String message;

  @override
  String toString() => 'DeviceSchemaException: $message';
}

Map<String, Object?> stringMap(Object? raw, String path) =>
    _stringMap(raw, path);

Map<String, Object?> _stringMap(Object? raw, String path) {
  if (raw is! Map) {
    throw DeviceSchemaException('$path must be a map.');
  }
  final result = <String, Object?>{};
  for (final entry in raw.entries) {
    if (entry.key is! String) {
      throw DeviceSchemaException('$path contains a non-string key.');
    }
    result[entry.key as String] = entry.value;
  }
  return result;
}

String decodeString(Object? value) {
  if (value is! String) throw const DeviceSchemaException('Expected String.');
  return value;
}

int decodeInt(Object? value) {
  if (value is! int) throw const DeviceSchemaException('Expected int.');
  return value;
}

double decodeDouble(Object? value) {
  if (value is! num) throw const DeviceSchemaException('Expected number.');
  return value.toDouble();
}

bool decodeBool(Object? value) {
  if (value is! bool) throw const DeviceSchemaException('Expected bool.');
  return value;
}

List<String> decodeStringList(Object? value) {
  if (value is! List || value.any((element) => element is! String)) {
    throw const DeviceSchemaException('Expected a string list.');
  }
  return List<String>.unmodifiable(value.cast<String>());
}

List<double> decodeDoubleList(Object? value) {
  if (value is! List || value.any((element) => element is! num)) {
    throw const DeviceSchemaException('Expected a number list.');
  }
  return List<double>.unmodifiable(
    value.cast<num>().map((element) => element.toDouble()),
  );
}
