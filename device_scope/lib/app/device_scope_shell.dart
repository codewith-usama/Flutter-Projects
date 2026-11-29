import 'package:device_scope/app/app_theme.dart';
import 'package:device_scope/features/device/application/device_providers.dart';
import 'package:device_scope/features/device/domain/device_snapshot.dart';
import 'package:device_scope/features/device/presentation/details_page.dart';
import 'package:device_scope/features/device/presentation/overview_page.dart';
import 'package:device_scope/features/device/presentation/sensors_page.dart';
import 'package:device_scope/features/report/presentation/report_page.dart';
import 'package:device_scope/features/settings/presentation/about_page.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

class DeviceScopeShell extends ConsumerStatefulWidget {
  const DeviceScopeShell({super.key});

  @override
  ConsumerState<DeviceScopeShell> createState() => _DeviceScopeShellState();
}

class _DeviceScopeShellState extends ConsumerState<DeviceScopeShell>
    with WidgetsBindingObserver {
  static const _destinations = [
    _Destination('Overview', Icons.dashboard_outlined, Icons.dashboard_rounded),
    _Destination('Details', Icons.list_alt_outlined, Icons.list_alt_rounded),
    _Destination('Sensors', Icons.sensors_outlined, Icons.sensors_rounded),
    _Destination(
      'Report',
      Icons.description_outlined,
      Icons.description_rounded,
    ),
    _Destination('About', Icons.info_outline_rounded, Icons.info_rounded),
  ];

  var _selectedIndex = 0;
  DateTime? _lastResumeRefresh;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    super.dispose();
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (state != AppLifecycleState.resumed) return;
    final now = DateTime.now();
    if (_lastResumeRefresh == null ||
        now.difference(_lastResumeRefresh!) > const Duration(seconds: 30)) {
      _lastResumeRefresh = now;
      ref.invalidate(deviceSnapshotProvider);
    }
  }

  @override
  Widget build(BuildContext context) {
    final snapshot = ref.watch(deviceSnapshotProvider);
    final wide = MediaQuery.sizeOf(context).width >= 840;
    return Scaffold(
      appBar: AppBar(
        title: Text(_destinations[_selectedIndex].label),
        actions: [
          IconButton(
            tooltip: 'Refresh device snapshot',
            onPressed: snapshot.isLoading
                ? null
                : () => ref.invalidate(deviceSnapshotProvider),
            icon: const Icon(Icons.refresh_rounded),
          ),
          const SizedBox(width: AppSpacing.xs),
        ],
      ),
      body: Row(
        children: [
          if (wide) ...[
            NavigationRail(
              extended: MediaQuery.sizeOf(context).width >= 1180,
              selectedIndex: _selectedIndex,
              onDestinationSelected: (index) =>
                  setState(() => _selectedIndex = index),
              destinations: [
                for (final destination in _destinations)
                  NavigationRailDestination(
                    icon: Icon(destination.icon),
                    selectedIcon: Icon(destination.selectedIcon),
                    label: Text(destination.label),
                  ),
              ],
            ),
            VerticalDivider(
              width: 1,
              color: Theme.of(context).colorScheme.outlineVariant,
            ),
          ],
          Expanded(
            child: snapshot.when(
              skipLoadingOnRefresh: false,
              data: (value) => _pages(value),
              error: (error, stackTrace) => _ErrorState(
                onRetry: () => ref.invalidate(deviceSnapshotProvider),
              ),
              loading: _LoadingState.new,
            ),
          ),
        ],
      ),
      bottomNavigationBar: wide
          ? null
          : NavigationBar(
              selectedIndex: _selectedIndex,
              onDestinationSelected: (index) =>
                  setState(() => _selectedIndex = index),
              destinations: [
                for (final destination in _destinations)
                  NavigationDestination(
                    icon: Icon(destination.icon),
                    selectedIcon: Icon(destination.selectedIcon),
                    label: destination.label,
                  ),
              ],
            ),
    );
  }

  Widget _pages(DeviceSnapshot snapshot) {
    return IndexedStack(
      index: _selectedIndex,
      children: [
        OverviewPage(snapshot: snapshot),
        DetailsPage(snapshot: snapshot),
        SensorsPage(snapshot: snapshot),
        ReportPage(snapshot: snapshot),
        AboutPage(snapshot: snapshot),
      ],
    );
  }
}

class _Destination {
  const _Destination(this.label, this.icon, this.selectedIcon);

  final String label;
  final IconData icon;
  final IconData selectedIcon;
}

class _LoadingState extends StatelessWidget {
  const _LoadingState();

  @override
  Widget build(BuildContext context) {
    return Semantics(
      liveRegion: true,
      label: 'Reading device information',
      child: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 360),
          child: const Padding(
            padding: EdgeInsets.all(AppSpacing.xl),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                LinearProgressIndicator(),
                SizedBox(height: AppSpacing.md),
                Text('Reading safe Android system information…'),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _ErrorState extends StatelessWidget {
  const _ErrorState({required this.onRetry});

  final VoidCallback onRetry;

  @override
  Widget build(BuildContext context) {
    return Center(
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 420),
        child: Padding(
          padding: const EdgeInsets.all(AppSpacing.xl),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(
                Icons.error_outline_rounded,
                size: 48,
                color: Theme.of(context).colorScheme.error,
              ),
              const SizedBox(height: AppSpacing.md),
              Text(
                'Device information is unavailable',
                textAlign: TextAlign.center,
                style: Theme.of(context).textTheme.titleLarge,
              ),
              const SizedBox(height: AppSpacing.sm),
              const Text(
                'DeviceScope could not read a valid snapshot. Try again; no data was sent anywhere.',
                textAlign: TextAlign.center,
              ),
              const SizedBox(height: AppSpacing.lg),
              FilledButton.icon(
                onPressed: onRetry,
                icon: const Icon(Icons.refresh_rounded),
                label: const Text('Try again'),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
