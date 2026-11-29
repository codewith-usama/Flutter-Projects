import 'package:device_scope/app/app_theme.dart';
import 'package:device_scope/features/device/domain/device_snapshot.dart';
import 'package:device_scope/features/device/presentation/value_formatters.dart';
import 'package:device_scope/features/device/presentation/widgets/info_widgets.dart';
import 'package:flutter/material.dart';

class DetailsPage extends StatelessWidget {
  const DetailsPage({required this.snapshot, super.key});

  final DeviceSnapshot snapshot;

  @override
  Widget build(BuildContext context) {
    return PageFrame(
      child: ListView(
        key: const PageStorageKey('details'),
        padding: const EdgeInsets.fromLTRB(
          AppSpacing.md,
          AppSpacing.sm,
          AppSpacing.md,
          AppSpacing.xl,
        ),
        children: [
          InfoSection(
            title: 'System',
            icon: Icons.android_rounded,
            fields: [
              InfoField(
                'Android release',
                displayValue(snapshot.system.androidVersion),
              ),
              InfoField('API level', displayValue(snapshot.system.apiLevel)),
              InfoField(
                'Security patch',
                displayValue(snapshot.system.securityPatch),
              ),
              InfoField('Build type', displayValue(snapshot.system.buildType)),
              InfoField('Build tags', displayValue(snapshot.system.buildTags)),
              InfoField('Locale', displayValue(snapshot.system.locale)),
              InfoField('Time zone', displayValue(snapshot.system.timeZone)),
              InfoField(
                '64-bit ABIs',
                displayValue(
                  snapshot.system.abis64,
                  (v) => v.isEmpty ? 'None reported' : v.join(', '),
                ),
              ),
              InfoField(
                '32-bit ABIs',
                displayValue(
                  snapshot.system.abis32,
                  (v) => v.isEmpty ? 'None reported' : v.join(', '),
                ),
              ),
            ],
          ),
          const SizedBox(height: AppSpacing.md),
          InfoSection(
            title: 'Display',
            icon: Icons.aspect_ratio_rounded,
            fields: [
              InfoField(
                'Physical width',
                displayValue(
                  snapshot.display.physicalWidthPixels,
                  (v) => '$v px',
                ),
              ),
              InfoField(
                'Physical height',
                displayValue(
                  snapshot.display.physicalHeightPixels,
                  (v) => '$v px',
                ),
              ),
              InfoField(
                'Window width',
                displayValue(
                  snapshot.display.windowWidthDp,
                  (v) => '${v.toStringAsFixed(1)} dp',
                ),
              ),
              InfoField(
                'Window height',
                displayValue(
                  snapshot.display.windowHeightDp,
                  (v) => '${v.toStringAsFixed(1)} dp',
                ),
              ),
              InfoField(
                'Density',
                displayValue(
                  snapshot.display.density,
                  (v) => '${v.toStringAsFixed(2)}×',
                ),
              ),
              InfoField(
                'Density DPI',
                displayValue(snapshot.display.densityDpi),
              ),
              InfoField(
                'Refresh rates',
                displayValue(
                  snapshot.display.refreshRates,
                  (v) => v
                      .map((rate) => '${rate.toStringAsFixed(1)} Hz')
                      .join(', '),
                ),
              ),
              InfoField(
                'Font scale',
                displayValue(
                  snapshot.display.fontScale,
                  (v) => v.toStringAsFixed(2),
                ),
              ),
              InfoField(
                'Orientation',
                displayValue(snapshot.display.orientation),
              ),
            ],
          ),
          const SizedBox(height: AppSpacing.md),
          InfoSection(
            title: 'Memory',
            icon: Icons.memory_rounded,
            subtitle: 'Available RAM is a momentary operating-system value.',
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
                'OS low-memory state',
                displayValue(snapshot.memory.lowMemory, yesNo),
              ),
            ],
          ),
          const SizedBox(height: AppSpacing.md),
          InfoSection(
            title: 'Storage',
            icon: Icons.storage_rounded,
            subtitle:
                'This is the filesystem volume available to the app, not a claim about all physical storage.',
            fields: [
              InfoField('Scope', displayValue(snapshot.storage.scope)),
              InfoField(
                'Volume total',
                displayValue(snapshot.storage.totalBytes, formatBytes),
              ),
              InfoField(
                'Volume available',
                displayValue(snapshot.storage.availableBytes, formatBytes),
              ),
            ],
          ),
          const SizedBox(height: AppSpacing.md),
          InfoSection(
            title: 'Battery & thermal',
            icon: Icons.battery_charging_full_rounded,
            fields: [
              InfoField(
                'Battery level',
                displayValue(
                  snapshot.battery.levelPercent,
                  (v) => '${v.round()}%',
                ),
              ),
              InfoField('Battery state', displayValue(snapshot.battery.status)),
              InfoField(
                'Thermal status',
                displayValue(snapshot.battery.thermalStatus),
              ),
            ],
          ),
          const SizedBox(height: AppSpacing.md),
          InfoSection(
            title: 'App',
            icon: Icons.apps_rounded,
            fields: [
              InfoField('Name', displayValue(snapshot.app.name)),
              InfoField(
                'Package',
                displayValue(snapshot.app.packageName),
                copyable: true,
              ),
              InfoField('Version', displayValue(snapshot.app.versionName)),
              InfoField('Build number', displayValue(snapshot.app.versionCode)),
              InfoField('Target SDK', displayValue(snapshot.app.targetSdk)),
              InfoField(
                'First installed',
                displayValue(snapshot.app.firstInstallMillis, formatDateMillis),
              ),
              InfoField(
                'Last updated',
                displayValue(snapshot.app.lastUpdateMillis, formatDateMillis),
              ),
              InfoField('Debug build', displayValue(snapshot.app.debug, yesNo)),
            ],
          ),
        ],
      ),
    );
  }
}
