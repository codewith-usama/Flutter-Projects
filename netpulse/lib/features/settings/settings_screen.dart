import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:package_info_plus/package_info_plus.dart';

import '../../core/design/app_theme.dart';
import '../../core/network/network_probes.dart';
import '../shared/status_widgets.dart';
import 'settings_controller.dart';

final packageInfoProvider = FutureProvider<PackageInfo>(
  (ref) => PackageInfo.fromPlatform(),
);

class SettingsScreen extends ConsumerWidget {
  const SettingsScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final settings = ref.watch(settingsControllerProvider);
    final controller = ref.read(settingsControllerProvider.notifier);
    final package = ref.watch(packageInfoProvider);
    return ListView(
      children: [
        PageContainer(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Text('Appearance', style: Theme.of(context).textTheme.titleLarge),
              const SizedBox(height: AppSpacing.sm),
              SegmentedButton<ThemeMode>(
                segments: const [
                  ButtonSegment(
                    value: ThemeMode.system,
                    label: Text('System'),
                    icon: Icon(Icons.brightness_auto),
                  ),
                  ButtonSegment(
                    value: ThemeMode.light,
                    label: Text('Light'),
                    icon: Icon(Icons.light_mode),
                  ),
                  ButtonSegment(
                    value: ThemeMode.dark,
                    label: Text('Dark'),
                    icon: Icon(Icons.dark_mode),
                  ),
                ],
                selected: {settings.themeMode},
                onSelectionChanged: (value) =>
                    controller.setThemeMode(value.first),
              ),
              const SizedBox(height: AppSpacing.lg),
              Text(
                'TCP latency targets',
                style: Theme.of(context).textTheme.titleLarge,
              ),
              const Text('At least one curated public target remains enabled.'),
              for (final target in latencyTargets)
                CheckboxListTile(
                  contentPadding: EdgeInsets.zero,
                  title: Text(target.label),
                  subtitle: Text('${target.hostname}:443'),
                  value: settings.enabledTargetIds.contains(target.id),
                  onChanged: (value) =>
                      controller.setTargetEnabled(target.id, value ?? false),
                ),
              const SizedBox(height: AppSpacing.lg),
              Text(
                'History retention',
                style: Theme.of(context).textTheme.titleLarge,
              ),
              DropdownButtonFormField<int>(
                initialValue: settings.retentionDays,
                decoration: const InputDecoration(labelText: 'Maximum age'),
                items: const [7, 30, 90]
                    .map(
                      (value) => DropdownMenuItem(
                        value: value,
                        child: Text('$value days'),
                      ),
                    )
                    .toList(),
                onChanged: (value) {
                  if (value != null) {
                    controller.setRetention(
                      days: value,
                      sessions: settings.maxSessions,
                    );
                  }
                },
              ),
              const SizedBox(height: AppSpacing.sm),
              DropdownButtonFormField<int>(
                initialValue: settings.maxSessions,
                decoration: const InputDecoration(
                  labelText: 'Maximum sessions',
                ),
                items: const [25, 50, 100]
                    .map(
                      (value) => DropdownMenuItem(
                        value: value,
                        child: Text('$value sessions'),
                      ),
                    )
                    .toList(),
                onChanged: (value) {
                  if (value != null) {
                    controller.setRetention(
                      days: settings.retentionDays,
                      sessions: value,
                    );
                  }
                },
              ),
              const SizedBox(height: AppSpacing.lg),
              Text(
                'About & privacy',
                style: Theme.of(context).textTheme.titleLarge,
              ),
              ListTile(
                contentPadding: EdgeInsets.zero,
                leading: const Icon(Icons.privacy_tip_outlined),
                title: const Text('Privacy and endpoints'),
                subtitle: const Text('What is stored and transmitted'),
                onTap: () => _showPrivacy(context),
              ),
              ListTile(
                contentPadding: EdgeInsets.zero,
                leading: const Icon(Icons.school_outlined),
                title: const Text('How measurements work'),
                onTap: () => _showHowItWorks(context),
              ),
              ListTile(
                contentPadding: EdgeInsets.zero,
                leading: const Icon(Icons.description_outlined),
                title: const Text('Open-source licenses'),
                onTap: () => showLicensePage(
                  context: context,
                  applicationName: 'NetPulse',
                ),
              ),
              ListTile(
                contentPadding: EdgeInsets.zero,
                leading: const Icon(Icons.info_outline),
                title: const Text('NetPulse'),
                subtitle: Text(
                  package.when(
                    data: (value) =>
                        'Version ${value.version} (${value.buildNumber})',
                    loading: () => 'Loading version…',
                    error: (_, _) => 'Version unavailable',
                  ),
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }

  void _showPrivacy(BuildContext context) => showModalBottomSheet<void>(
    context: context,
    isScrollControlled: true,
    showDragHandle: true,
    builder: (context) => const _InfoSheet(
      title: 'Privacy and endpoints',
      body:
          '''NetPulse has no accounts, ads, analytics, VPN, packet capture, or background monitoring.

Saved locally: diagnostic time, transport category, check outcome, TCP duration, summary, typed error category, and explicit DNS lookup history. Public IP, local IP, DNS-server addresses, device identifiers, and raw errors are never saved.

Network requests: connectivitycheck.gstatic.com checks HTTPS reachability; api64.ipify.org returns the live public IP; example.com checks system DNS; one.one.one.one, dns.google, and github.com are optional TCP 443 targets. Each provider naturally receives your source IP. NetPulse sends no device identifier or account data.''',
    ),
  );

  void _showHowItWorks(BuildContext context) => showModalBottomSheet<void>(
    context: context,
    showDragHandle: true,
    builder: (context) => const _InfoSheet(
      title: 'How measurements work',
      body:
          '''Network status comes from Android and does not by itself prove internet access.

Reachability requests a small HTTPS 204 response. DNS uses the operating system resolver. TCP latency measures how long it takes to establish a connection to port 443 on a curated public service.

TCP latency is not ICMP ping, bandwidth, download speed, or a universal internet-quality score. Results are time-bounded snapshots and can vary by route and service.''',
    ),
  );
}

class _InfoSheet extends StatelessWidget {
  const _InfoSheet({required this.title, required this.body});
  final String title;
  final String body;

  @override
  Widget build(BuildContext context) => SafeArea(
    child: Padding(
      padding: const EdgeInsets.fromLTRB(
        AppSpacing.lg,
        0,
        AppSpacing.lg,
        AppSpacing.xl,
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(title, style: Theme.of(context).textTheme.headlineSmall),
          const SizedBox(height: AppSpacing.md),
          Text(body),
        ],
      ),
    ),
  );
}
