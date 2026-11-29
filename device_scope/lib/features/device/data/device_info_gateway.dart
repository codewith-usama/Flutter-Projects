import 'package:device_scope/core/models/device_value.dart';
import 'package:device_scope/features/device/domain/device_snapshot.dart';
import 'package:flutter/services.dart';

abstract interface class DeviceInfoGateway {
  Future<DeviceSnapshot> readSnapshot();

  Future<void> shareReport(String report);
}

final class MethodChannelDeviceInfoGateway implements DeviceInfoGateway {
  const MethodChannelDeviceInfoGateway();

  static const _channel = MethodChannel('dev.devicescope/device_info');

  @override
  Future<DeviceSnapshot> readSnapshot() async {
    try {
      final raw = await _channel.invokeMethod<Object?>('getSnapshot');
      return DeviceSnapshot.fromChannel(raw);
    } on PlatformException catch (error) {
      throw DeviceReadFailure(
        error.code == 'snapshot_failed'
            ? 'Android could not read the device snapshot.'
            : 'The Android bridge returned an error.',
      );
    } on DeviceSchemaException {
      throw const DeviceReadFailure('Android returned malformed device data.');
    }
  }

  @override
  Future<void> shareReport(String report) async {
    if (report.trim().isEmpty || report.length > 100000) {
      throw const DeviceReadFailure('The diagnostic report is invalid.');
    }
    try {
      await _channel.invokeMethod<void>('shareReport', {'report': report});
    } on PlatformException {
      throw const DeviceReadFailure('The Android share sheet could not open.');
    }
  }
}

final class DeviceReadFailure implements Exception {
  const DeviceReadFailure(this.message);

  final String message;

  @override
  String toString() => message;
}
