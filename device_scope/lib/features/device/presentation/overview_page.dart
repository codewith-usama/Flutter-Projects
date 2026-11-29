import 'package:device_scope/app/app_theme.dart';
import 'package:device_scope/features/device/domain/device_snapshot.dart';
import 'package:device_scope/features/device/presentation/value_formatters.dart';
import 'package:device_scope/features/device/presentation/widgets/info_widgets.dart';
import 'package:flutter/material.dart';

class OverviewPage extends StatefulWidget {
  const OverviewPage({required this.snapshot, super.key});

  final DeviceSnapshot snapshot;

  @override
  State<OverviewPage> createState() => _OverviewPageState();
}

class _OverviewPageState extends State<OverviewPage> {
  var _query = '';

  @override
  Widget build(BuildContext context) {
    final snapshot = widget.snapshot;
    final groups = <({String title, IconData icon, List<InfoField> fields})>[
      (
        title: 'Device',
        icon: Icons.phone_android_rounded,
        fields: [
          InfoField(
            'Manufacturer',
            displayValue(snapshot.system.manufacturer),
            copyable: true,
          ),
          InfoField(
            'Model',
            displayValue(snapshot.system.model),
            copyable: true,
          ),
          InfoField(
            'Device family',
            displayValue(snapshot.system.device),
            copyable: true,
          ),
          InfoField(
            'Android',
            '${displayValue(snapshot.system.androidVersion)} '
                '(API ${displayValue(snapshot.system.apiLevel)})',
          ),
          InfoField(
            '64-bit ABIs',
            displayValue(
              snapshot.system.abis64,
              (value) => value.isEmpty ? 'None reported' : value.join(', '),
            ),
          ),
        ],
      ),
      (
        title: 'Display',
        icon: Icons.aspect_ratio_rounded,
        fields: [
          InfoField(
            'Physical pixels',
            '${displayValue(snapshot.display.physicalWidthPixels)} × '
                '${displayValue(snapshot.display.physicalHeightPixels)}',
          ),
          InfoField(
            'App window',
            '${displayValue(snapshot.display.windowWidthPixels)} × '
                '${displayValue(snapshot.display.windowHeightPixels)} px',
          ),
          InfoField(
            'Density',
            displayValue(
              snapshot.display.density,
              (value) => '${value.toStringAsFixed(2)}×',
            ),
          ),
          InfoField(
            'Refresh rates',
            displayValue(
              snapshot.display.refreshRates,
              (value) => value.isEmpty
                  ? 'None reported'
                  : value
                        .map((rate) => '${rate.toStringAsFixed(1)} Hz')
                        .join(', '),
            ),
          ),
        ],
      ),
      (
        title: 'Resources',
        icon: Icons.memory_rounded,
        fields: [
          InfoField(
            'Total RAM',
            displayValue(snapshot.memory.totalBytes, formatBytes),
          ),
          InfoField(
            'Available RAM',
            displayValue(snapshot.memory.availableBytes, formatBytes),
          ),
          InfoField(
            'Storage available',
            displayValue(snapshot.storage.availableBytes, formatBytes),
          ),
          InfoField(
            'Battery',
            displayValue(
              snapshot.battery.levelPercent,
              (value) => '${value.round()}%',
            ),
          ),
        ],
      ),
      (
        title: 'This app',
        icon: Icons.apps_rounded,
        fields: [
          InfoField(
            'Version',
            '${displayValue(snapshot.app.versionName)} '
                '(${displayValue(snapshot.app.versionCode)})',
            copyable: true,
          ),
          InfoField('Target SDK', displayValue(snapshot.app.targetSdk)),
          InfoField(
            'Package',
            displayValue(snapshot.app.packageName),
            copyable: true,
          ),
          InfoField(
            'Build type',
            displayValue(
              snapshot.app.debug,
              (value) => value ? 'Debug' : 'Release',
            ),
          ),
        ],
      ),
    ];
    final query = _query.trim().toLowerCase();
    final filtered = groups
        .map(
          (group) => (
            title: group.title,
            icon: group.icon,
            fields: group.fields
                .where(
                  (field) =>
                      query.isEmpty ||
                      field.label.toLowerCase().contains(query) ||
                      field.value.toLowerCase().contains(query),
                )
                .toList(),
          ),
        )
        .where((group) => group.fields.isNotEmpty)
        .toList();

    return PageFrame(
      child: CustomScrollView(
        key: const PageStorageKey('overview'),
        slivers: [
          SliverPadding(
            padding: const EdgeInsets.fromLTRB(
              AppSpacing.md,
              AppSpacing.sm,
              AppSpacing.md,
              AppSpacing.md,
            ),
            sliver: SliverList.list(
              children: [
                _OverviewHeader(snapshot: snapshot),
                const SizedBox(height: AppSpacing.md),
                TextField(
                  onChanged: (value) => setState(() => _query = value),
                  textInputAction: TextInputAction.search,
                  decoration: const InputDecoration(
                    prefixIcon: Icon(Icons.search_rounded),
                    hintText: 'Search fields or values',
                    semanticCounterText: 'Search device details',
                  ),
                ),
                const SizedBox(height: AppSpacing.md),
              ],
            ),
          ),
          if (filtered.isEmpty)
            const SliverFillRemaining(
              hasScrollBody: false,
              child: Center(child: Text('No matching fields')),
            )
          else
            SliverPadding(
              padding: const EdgeInsets.fromLTRB(
                AppSpacing.md,
                0,
                AppSpacing.md,
                AppSpacing.xl,
              ),
              sliver: SliverToBoxAdapter(
                child: LayoutBuilder(
                  builder: (context, constraints) {
                    final columns = constraints.maxWidth >= 720 ? 2 : 1;
                    final width = columns == 2
                        ? (constraints.maxWidth - AppSpacing.md) / 2
                        : constraints.maxWidth;
                    return Wrap(
                      spacing: AppSpacing.md,
                      runSpacing: AppSpacing.md,
                      children: [
                        for (final group in filtered)
                          SizedBox(
                            width: width,
                            child: InfoSection(
                              title: group.title,
                              icon: group.icon,
                              fields: group.fields,
                            ),
                          ),
                      ],
                    );
                  },
                ),
              ),
            ),
        ],
      ),
    );
  }
}

class _OverviewHeader extends StatelessWidget {
  const _OverviewHeader({required this.snapshot});

  final DeviceSnapshot snapshot;

  @override
  Widget build(BuildContext context) {
    return Semantics(
      header: true,
      child: Container(
        padding: const EdgeInsets.all(AppSpacing.lg),
        decoration: BoxDecoration(
          color: Theme.of(context).colorScheme.primaryContainer,
          borderRadius: BorderRadius.circular(AppRadii.md),
        ),
        child: Row(
          children: [
            CircleAvatar(
              radius: 28,
              backgroundColor: Theme.of(context).colorScheme.primary,
              foregroundColor: Theme.of(context).colorScheme.onPrimary,
              child: const Icon(Icons.troubleshoot_rounded, size: 30),
            ),
            const SizedBox(width: AppSpacing.md),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    displayValue(snapshot.system.model),
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                    style: Theme.of(context).textTheme.headlineSmall?.copyWith(
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                  const SizedBox(height: AppSpacing.xs),
                  Text(
                    'Useful diagnostics, without persistent identifiers',
                    style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                      color: Theme.of(context).colorScheme.onPrimaryContainer,
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
