import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/network/network_models.dart';
import '../../core/network/network_platform_gateway.dart';
import '../diagnostic/diagnostic_controller.dart';

class DashboardProbeState {
  const DashboardProbeState({
    this.reachable = false,
    this.publicIp,
    this.failure,
  });
  final bool reachable;
  final String? publicIp;
  final String? failure;
}

final dashboardProbeProvider = FutureProvider.autoDispose<DashboardProbeState>((
  ref,
) async {
  final network = ref.watch(networkSnapshotsProvider);
  final snapshot = network.hasValue
      ? network.requireValue
      : await ref.read(networkSnapshotsProvider.future);
  if (snapshot.isOffline) {
    return const DashboardProbeState(failure: 'No active network');
  }
  final probes = ref.watch(networkProbesProvider);
  try {
    await probes.checkReachability();
    String? publicIp;
    try {
      publicIp = await probes.publicIp(generation: snapshot.generation);
    } catch (_) {
      // Reachability remains a useful independent result.
    }
    return DashboardProbeState(reachable: true, publicIp: publicIp);
  } catch (_) {
    return const DashboardProbeState(
      failure: 'Internet endpoint was not reachable',
    );
  }
});

String transportLabel(NetworkTransport transport) => switch (transport) {
  NetworkTransport.wifi => 'Wi-Fi',
  NetworkTransport.cellular => 'Cellular',
  NetworkTransport.ethernet => 'Ethernet',
  NetworkTransport.vpn => 'VPN',
  NetworkTransport.other => 'Other network',
  NetworkTransport.unknown => 'Unknown',
  NetworkTransport.offline => 'Offline',
};
