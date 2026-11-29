import 'package:device_scope/app/app_theme.dart';
import 'package:device_scope/features/device/application/device_providers.dart';
import 'package:device_scope/features/device/domain/device_snapshot.dart';
import 'package:device_scope/features/device/presentation/widgets/info_widgets.dart';
import 'package:device_scope/features/report/domain/diagnostic_report_formatter.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

class ReportPage extends ConsumerStatefulWidget {
  const ReportPage({required this.snapshot, super.key});

  final DeviceSnapshot snapshot;

  @override
  ConsumerState<ReportPage> createState() => _ReportPageState();
}

class _ReportPageState extends ConsumerState<ReportPage> {
  static const _formatter = DiagnosticReportFormatter();
  var _sections = const ReportSections();
  var _sharing = false;

  @override
  Widget build(BuildContext context) {
    final report = _formatter.format(widget.snapshot, sections: _sections);
    return PageFrame(
      child: ListView(
        key: const PageStorageKey('report'),
        padding: const EdgeInsets.fromLTRB(
          AppSpacing.md,
          AppSpacing.sm,
          AppSpacing.md,
          AppSpacing.xl,
        ),
        children: [
          Card(
            child: Padding(
              padding: const EdgeInsets.all(AppSpacing.md),
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Icon(
                    Icons.shield_outlined,
                    color: Theme.of(context).colorScheme.primary,
                  ),
                  const SizedBox(width: AppSpacing.md),
                  const Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'Privacy exclusions',
                          style: TextStyle(fontWeight: FontWeight.w700),
                        ),
                        SizedBox(height: AppSpacing.xs),
                        Text(
                          'Persistent identifiers, accounts, network identifiers, '
                          'location data, and installed-app inventory are never added. '
                          'Once shared, the report leaves DeviceScope’s control.',
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(height: AppSpacing.md),
          Text(
            'Included sections',
            style: Theme.of(
              context,
            ).textTheme.titleMedium?.copyWith(fontWeight: FontWeight.w700),
          ),
          const SizedBox(height: AppSpacing.sm),
          Wrap(
            spacing: AppSpacing.sm,
            runSpacing: AppSpacing.sm,
            children: [
              _filter(
                'System',
                _sections.system,
                (value) => _sections.copyWith(system: value),
              ),
              _filter(
                'Display',
                _sections.display,
                (value) => _sections.copyWith(display: value),
              ),
              _filter(
                'Memory & storage',
                _sections.resources,
                (value) => _sections.copyWith(resources: value),
              ),
              _filter(
                'Battery',
                _sections.battery,
                (value) => _sections.copyWith(battery: value),
              ),
              _filter(
                'Capabilities',
                _sections.capabilities,
                (value) => _sections.copyWith(capabilities: value),
              ),
            ],
          ),
          const SizedBox(height: AppSpacing.md),
          Row(
            children: [
              Expanded(
                child: FilledButton.icon(
                  onPressed: () => _copy(report),
                  icon: const Icon(Icons.copy_rounded),
                  label: const Text('Copy report'),
                ),
              ),
              const SizedBox(width: AppSpacing.sm),
              Expanded(
                child: OutlinedButton.icon(
                  onPressed: _sharing ? null : () => _share(report),
                  icon: _sharing
                      ? const SizedBox.square(
                          dimension: 18,
                          child: CircularProgressIndicator(strokeWidth: 2),
                        )
                      : const Icon(Icons.share_rounded),
                  label: const Text('Share'),
                ),
              ),
            ],
          ),
          const SizedBox(height: AppSpacing.md),
          Text(
            'Preview',
            style: Theme.of(
              context,
            ).textTheme.titleMedium?.copyWith(fontWeight: FontWeight.w700),
          ),
          const SizedBox(height: AppSpacing.sm),
          Semantics(
            label: 'Diagnostic report preview',
            child: Container(
              padding: const EdgeInsets.all(AppSpacing.md),
              decoration: BoxDecoration(
                color: Theme.of(context).colorScheme.surfaceContainerLowest,
                border: Border.all(
                  color: Theme.of(context).colorScheme.outlineVariant,
                ),
                borderRadius: BorderRadius.circular(AppRadii.sm),
              ),
              child: SelectableText(
                report,
                style: Theme.of(context).textTheme.bodySmall?.copyWith(
                  fontFamily: 'monospace',
                  height: 1.45,
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  FilterChip _filter(
    String label,
    bool selected,
    ReportSections Function(bool value) update,
  ) => FilterChip(
    label: Text(label),
    selected: selected,
    onSelected: (value) => setState(() => _sections = update(value)),
  );

  Future<void> _copy(String report) async {
    await Clipboard.setData(ClipboardData(text: report));
    if (!mounted) return;
    ScaffoldMessenger.of(
      context,
    ).showSnackBar(const SnackBar(content: Text('Diagnostic report copied')));
  }

  Future<void> _share(String report) async {
    setState(() => _sharing = true);
    try {
      await ref.read(deviceInfoGatewayProvider).shareReport(report);
    } catch (error) {
      if (!mounted) return;
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(SnackBar(content: Text(error.toString())));
    } finally {
      if (mounted) setState(() => _sharing = false);
    }
  }
}
