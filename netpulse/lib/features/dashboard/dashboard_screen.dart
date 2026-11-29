import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/design/app_theme.dart';
import '../../core/network/network_models.dart';
import '../../core/network/network_platform_gateway.dart';
import '../diagnostic/diagnostic_controller.dart';
import '../shared/status_widgets.dart';
import 'dashboard_controller.dart';

class DashboardScreen extends ConsumerWidget {
  const DashboardScreen({required this.onOpenDiagnostic, super.key});
  final VoidCallback onOpenDiagnostic;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final network = ref.watch(networkSnapshotsProvider);
    final probe = ref.watch(dashboardProbeProvider);
    final diagnostic = ref.watch(diagnosticControllerProvider);
    return RefreshIndicator(
      onRefresh: () async {
        ref.invalidate(dashboardProbeProvider);
        await ref.read(dashboardProbeProvider.future);
      },
      child: ListView(
        physics: const AlwaysScrollableScrollPhysics(),
        children: [
          PageContainer(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Card(
                  color: Theme.of(context).colorScheme.primaryContainer,
                  child: Padding(
                    padding: const EdgeInsets.all(AppSpacing.lg),
                    child: network.when(
                      loading: () => const LinearProgressIndicator(),
                      error: (_, _) => const Text('Network status unavailable'),
                      data: (snapshot) => Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Icon(
                            snapshot.isOffline
                                ? Icons.signal_wifi_connected_no_internet_4
                                : Icons.network_check,
                            size: 36,
                          ),
                          const SizedBox(height: AppSpacing.sm),
                          Text(
                            snapshot.isOffline
                                ? 'No active network'
                                : transportLabel(snapshot.primaryTransport),
                            style: Theme.of(context).textTheme.headlineSmall
                                ?.copyWith(fontWeight: FontWeight.w700),
                          ),
                          const SizedBox(height: AppSpacing.xs),
                          Text(
                            snapshot.isValidated
                                ? 'Android reports this network is validated'
                                : 'Internet access is checked separately below',
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
                const SizedBox(height: AppSpacing.md),
                Card(
                  child: Padding(
                    padding: const EdgeInsets.all(AppSpacing.md),
                    child: network.when(
                      loading: () => const StatusRow(
                        icon: Icons.lan,
                        label: 'Network',
                        value: 'Checking…',
                      ),
                      error: (_, _) => const StatusRow(
                        icon: Icons.lan,
                        label: 'Network',
                        value: 'Unavailable',
                      ),
                      data: (snapshot) => Column(
                        children: [
                          StatusRow(
                            icon: Icons.lan,
                            label: 'Network',
                            value: transportLabel(snapshot.primaryTransport),
                          ),
                          probe.when(
                            loading: () => const StatusRow(
                              icon: Icons.public,
                              label: 'Internet',
                              value: 'Checking…',
                            ),
                            error: (_, _) => const StatusRow(
                              icon: Icons.public_off,
                              label: 'Internet',
                              value: 'Unavailable',
                            ),
                            data: (value) => StatusRow(
                              icon: value.reachable
                                  ? Icons.public
                                  : Icons.public_off,
                              label: 'Internet',
                              value: value.reachable
                                  ? 'Reachable'
                                  : (value.failure ?? 'Unreachable'),
                            ),
                          ),
                          probe.when(
                            loading: () => const StatusRow(
                              icon: Icons.fingerprint,
                              label: 'Public IP',
                              value: 'Checking…',
                            ),
                            error: (_, _) => const StatusRow(
                              icon: Icons.fingerprint,
                              label: 'Public IP',
                              value: 'Unavailable',
                            ),
                            data: (value) => StatusRow(
                              icon: Icons.fingerprint,
                              label: 'Public IP',
                              value: value.publicIp ?? 'Unavailable',
                            ),
                          ),
                          StatusRow(
                            icon: Icons.device_hub,
                            label: 'Local addresses',
                            value: snapshot.localAddresses.isEmpty
                                ? 'None exposed'
                                : snapshot.localAddresses.join('\n'),
                          ),
                          StatusRow(
                            icon: Icons.dns,
                            label: 'DNS servers',
                            value: snapshot.dnsServers.isEmpty
                                ? 'None exposed'
                                : '${snapshot.dnsServers.length} present',
                          ),
                          StatusRow(
                            icon: Icons.speed,
                            label: 'Latest TCP latency',
                            value: _latestLatency(diagnostic),
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
                const SizedBox(height: AppSpacing.lg),
                FilledButton.icon(
                  onPressed: () {
                    onOpenDiagnostic();
                    ref.read(diagnosticControllerProvider.notifier).run();
                  },
                  icon: const Icon(Icons.play_arrow),
                  label: const Padding(
                    padding: EdgeInsets.symmetric(vertical: 14),
                    child: Text('Run diagnostic'),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  String _latestLatency(DiagnosticState state) {
    final values = state.checks
        .where((check) => check.latency != null)
        .map((check) => check.latency!.inMilliseconds)
        .toList();
    if (values.isEmpty) return 'Run a diagnostic';
    values.sort();
    return '${values[values.length ~/ 2]} ms median';
  }
}
