import 'package:device_scope/core/models/device_value.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  group('DeviceValue.decode', () {
    test('decodes available values', () {
      final value = DeviceValue.decode<int>(
        {'status': 'available', 'value': 36},
        decodeInt,
        'api',
      );

      expect(value.availability, ValueAvailability.available);
      expect(value.value, 36);
    });

    test('preserves unsupported separately from unavailable', () {
      final unsupported = DeviceValue.decode<String>(
        {'status': 'unsupported'},
        decodeString,
        'thermal',
      );
      final unavailable = DeviceValue.decode<String>(
        {'status': 'unavailable'},
        decodeString,
        'patch',
      );

      expect(unsupported.availability, ValueAvailability.unsupported);
      expect(unavailable.availability, ValueAvailability.unavailable);
    });

    test('rejects malformed channel values', () {
      expect(
        () => DeviceValue.decode<int>(
          {'status': 'available', 'value': '36'},
          decodeInt,
          'api',
        ),
        throwsA(isA<DeviceSchemaException>()),
      );
      expect(
        () => DeviceValue.decode<int>(
          {'status': 'mystery', 'value': 36},
          decodeInt,
          'api',
        ),
        throwsA(isA<DeviceSchemaException>()),
      );
    });
  });
}
