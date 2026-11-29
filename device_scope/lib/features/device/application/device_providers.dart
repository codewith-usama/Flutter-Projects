import 'package:device_scope/features/device/data/device_info_gateway.dart';
import 'package:device_scope/features/device/domain/device_snapshot.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

final deviceInfoGatewayProvider = Provider<DeviceInfoGateway>(
  (ref) => const MethodChannelDeviceInfoGateway(),
);

final deviceSnapshotProvider = FutureProvider<DeviceSnapshot>((ref) async {
  return ref.watch(deviceInfoGatewayProvider).readSnapshot();
});
