import 'package:device_scope/core/models/device_value.dart';

String displayValue<T>(
  DeviceValue<T> value, [
  String Function(T value)? formatter,
]) => switch (value.availability) {
  ValueAvailability.available =>
    formatter == null ? value.value.toString() : formatter(value.value as T),
  ValueAvailability.unavailable => 'Unavailable',
  ValueAvailability.unsupported => 'Unsupported',
};

String formatBytes(int bytes) {
  const units = ['B', 'KiB', 'MiB', 'GiB', 'TiB'];
  var size = bytes.toDouble();
  var unit = 0;
  while (size >= 1024 && unit < units.length - 1) {
    size /= 1024;
    unit++;
  }
  return '${size.toStringAsFixed(unit == 0 ? 0 : 1)} ${units[unit]}';
}

String formatDateMillis(int milliseconds) {
  final date = DateTime.fromMillisecondsSinceEpoch(milliseconds).toLocal();
  String two(int value) => value.toString().padLeft(2, '0');
  return '${date.year}-${two(date.month)}-${two(date.day)} '
      '${two(date.hour)}:${two(date.minute)}';
}

String yesNo(bool value) => value ? 'Yes' : 'No';

String presentAbsent(bool value) => value ? 'Present' : 'Not reported';
