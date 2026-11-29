import 'package:device_scope/core/models/device_value.dart';
import 'package:device_scope/features/device/domain/device_snapshot.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  test('rejects an unsupported schema before reading fields', () {
    expect(
      () => DeviceSnapshot.fromChannel({
        'schemaVersion': 99,
        'capturedAtMillis': 1,
      }),
      throwsA(isA<DeviceSchemaException>()),
    );
  });

  test('rejects an invalid timestamp', () {
    expect(
      () => DeviceSnapshot.fromChannel({
        'schemaVersion': 1,
        'capturedAtMillis': 0,
      }),
      throwsA(isA<DeviceSchemaException>()),
    );
  });
}
