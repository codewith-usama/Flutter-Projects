import 'package:device_scope/app/app_theme.dart';
import 'package:device_scope/features/device/domain/device_snapshot.dart';
import 'package:device_scope/features/device/presentation/value_formatters.dart';
import 'package:device_scope/features/device/presentation/widgets/info_widgets.dart';
import 'package:flutter/material.dart';

class SensorsPage extends StatefulWidget {
  const SensorsPage({required this.snapshot, super.key});

  final DeviceSnapshot snapshot;

  @override
  State<SensorsPage> createState() => _SensorsPageState();
}

class _SensorsPageState extends State<SensorsPage> {
  var _query = '';

  @override
  Widget build(BuildContext context) {
    final capabilities = widget.snapshot.capabilities;
    final query = _query.trim().toLowerCase();
    final sensors = widget.snapshot.sensors
        .where(
          (sensor) =>
              query.isEmpty ||
              sensor.name.toLowerCase().contains(query) ||
              sensor.type.toLowerCase().contains(query) ||
              sensor.vendor.toLowerCase().contains(query),
        )
        .toList();

    return PageFrame(
      child: CustomScrollView(
        key: const PageStorageKey('sensors'),
        slivers: [
          SliverPadding(
            padding: const EdgeInsets.fromLTRB(
              AppSpacing.md,
              AppSpacing.sm,
              AppSpacing.md,
              0,
            ),
            sliver: SliverList.list(
              children: [
                InfoSection(
                  title: 'Hardware capabilities',
                  icon: Icons.extension_rounded,
                  subtitle:
                      'Presence comes from Android feature flags. No scanning or runtime permission is used.',
                  fields: [
                    InfoField(
                      'Camera',
                      displayValue(capabilities.camera, presentAbsent),
                    ),
                    InfoField(
                      'Bluetooth',
                      displayValue(capabilities.bluetooth, presentAbsent),
                    ),
                    InfoField(
                      'Bluetooth LE',
                      displayValue(capabilities.bluetoothLe, presentAbsent),
                    ),
                    InfoField(
                      'NFC',
                      displayValue(capabilities.nfc, presentAbsent),
                    ),
                    InfoField(
                      'GPS hardware',
                      displayValue(capabilities.gps, presentAbsent),
                    ),
                  ],
                ),
                const SizedBox(height: AppSpacing.lg),
                Row(
                  children: [
                    Expanded(
                      child: Text(
                        'Sensors (${widget.snapshot.sensors.length})',
                        style: Theme.of(context).textTheme.titleLarge?.copyWith(
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                    ),
                    const Tooltip(
                      message:
                          'Metadata only; sensor readings are not captured.',
                      child: Icon(Icons.privacy_tip_outlined),
                    ),
                  ],
                ),
                const SizedBox(height: AppSpacing.sm),
                const Text(
                  'Metadata only. DeviceScope does not stream sensor readings.',
                ),
                const SizedBox(height: AppSpacing.md),
                TextField(
                  onChanged: (value) => setState(() => _query = value),
                  textInputAction: TextInputAction.search,
                  decoration: const InputDecoration(
                    prefixIcon: Icon(Icons.search_rounded),
                    hintText: 'Search sensors',
                  ),
                ),
                const SizedBox(height: AppSpacing.md),
              ],
            ),
          ),
          if (sensors.isEmpty)
            SliverFillRemaining(
              hasScrollBody: false,
              child: Center(
                child: Text(
                  widget.snapshot.sensors.isEmpty
                      ? 'No sensors were reported by Android.'
                      : 'No matching sensors.',
                ),
              ),
            )
          else
            SliverPadding(
              padding: const EdgeInsets.fromLTRB(
                AppSpacing.md,
                0,
                AppSpacing.md,
                AppSpacing.xl,
              ),
              sliver: SliverList.separated(
                itemCount: sensors.length,
                separatorBuilder: (context, index) =>
                    const SizedBox(height: AppSpacing.sm),
                itemBuilder: (context, index) =>
                    _SensorCard(sensor: sensors[index]),
              ),
            ),
        ],
      ),
    );
  }
}

class _SensorCard extends StatelessWidget {
  const _SensorCard({required this.sensor});

  final SensorInfo sensor;

  @override
  Widget build(BuildContext context) {
    return Card(
      child: ExpansionTile(
        leading: const Icon(Icons.sensors_rounded),
        title: Text(sensor.name, maxLines: 2, overflow: TextOverflow.ellipsis),
        subtitle: Text(
          sensor.vendor,
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
        ),
        childrenPadding: const EdgeInsets.fromLTRB(
          AppSpacing.md,
          0,
          AppSpacing.md,
          AppSpacing.md,
        ),
        children: [
          _Metadata(label: 'Android type', value: sensor.type),
          _Metadata(label: 'Version', value: sensor.version.toString()),
          _Metadata(
            label: 'Maximum range',
            value: sensor.maximumRange.toString(),
          ),
          _Metadata(label: 'Resolution', value: sensor.resolution.toString()),
          _Metadata(label: 'Power', value: '${sensor.powerMilliamp} mA'),
        ],
      ),
    );
  }
}

class _Metadata extends StatelessWidget {
  const _Metadata({required this.label, required this.value});

  final String label;
  final String value;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: AppSpacing.xs),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Expanded(child: Text(label)),
          const SizedBox(width: AppSpacing.md),
          Expanded(child: SelectableText(value, textAlign: TextAlign.end)),
        ],
      ),
    );
  }
}
