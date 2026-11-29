import 'package:device_scope/app/app_theme.dart';
import 'package:device_scope/features/device/domain/device_snapshot.dart';
import 'package:device_scope/features/device/presentation/widgets/info_widgets.dart';
import 'package:device_scope/features/settings/application/theme_controller.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

class AboutPage extends ConsumerWidget {
  const AboutPage({required this.snapshot, super.key});

  final DeviceSnapshot snapshot;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final mode = ref.watch(themeModeProvider);
    return PageFrame(
      child: ListView(
        key: const PageStorageKey('about'),
        padding: const EdgeInsets.fromLTRB(
          AppSpacing.md,
          AppSpacing.sm,
          AppSpacing.md,
          AppSpacing.xl,
        ),
        children: [
          Card(
            child: Padding(
              padding: const EdgeInsets.all(AppSpacing.lg),
              child: Column(
                children: [
                  CircleAvatar(
                    radius: 34,
                    backgroundColor: Theme.of(
                      context,
                    ).colorScheme.primaryContainer,
                    foregroundColor: Theme.of(
                      context,
                    ).colorScheme.onPrimaryContainer,
                    child: const Icon(Icons.troubleshoot_rounded, size: 38),
                  ),
                  const SizedBox(height: AppSpacing.md),
                  Text(
                    'DeviceScope',
                    style: Theme.of(context).textTheme.headlineSmall?.copyWith(
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                  const SizedBox(height: AppSpacing.xs),
                  Text(
                    'Version ${snapshot.app.versionName.value ?? 'Unavailable'} '
                    '(${snapshot.app.versionCode.value ?? 'Unavailable'})',
                  ),
                  const SizedBox(height: AppSpacing.sm),
                  const Text(
                    'A privacy-conscious Android diagnostics report built from '
                    'safe, local system APIs.',
                    textAlign: TextAlign.center,
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(height: AppSpacing.md),
          Card(
            child: Padding(
              padding: const EdgeInsets.all(AppSpacing.md),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'Appearance',
                    style: Theme.of(context).textTheme.titleMedium?.copyWith(
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                  const SizedBox(height: AppSpacing.md),
                  LayoutBuilder(
                    builder: (context, constraints) {
                      if (constraints.maxWidth < 480) {
                        return Column(
                          children: [
                            for (final option in _themeOptions)
                              Semantics(
                                selected: mode == option.mode,
                                child: ListTile(
                                  leading: Icon(option.icon),
                                  title: Text(option.label),
                                  trailing: mode == option.mode
                                      ? const Icon(Icons.check_rounded)
                                      : null,
                                  selected: mode == option.mode,
                                  contentPadding: EdgeInsets.zero,
                                  onTap: () => ref
                                      .read(themeModeProvider.notifier)
                                      .setMode(option.mode),
                                ),
                              ),
                          ],
                        );
                      }
                      return SizedBox(
                        width: double.infinity,
                        child: SegmentedButton<ThemeMode>(
                          showSelectedIcon: false,
                          segments: [
                            for (final option in _themeOptions)
                              ButtonSegment(
                                value: option.mode,
                                icon: Icon(option.icon),
                                label: Text(option.label),
                              ),
                          ],
                          selected: {mode},
                          onSelectionChanged: (selection) {
                            ref
                                .read(themeModeProvider.notifier)
                                .setMode(selection.single);
                          },
                        ),
                      );
                    },
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(height: AppSpacing.md),
          InfoSection(
            title: 'Data handling',
            icon: Icons.privacy_tip_outlined,
            subtitle:
                'DeviceScope works offline and has no analytics or application-controlled network endpoint.',
            fields: const [
              InfoField('Stored', 'Theme preference only'),
              InfoField('Transmitted', 'Nothing automatically'),
              InfoField('Report retention', 'Not persisted'),
              InfoField('Sharing', 'User initiated'),
              InfoField('Dangerous permissions', 'None'),
            ],
          ),
          const SizedBox(height: AppSpacing.md),
          Card(
            child: Column(
              children: [
                ListTile(
                  minTileHeight: 56,
                  leading: const Icon(Icons.policy_outlined),
                  title: const Text('Privacy summary'),
                  subtitle: const Text(
                    'What DeviceScope deliberately excludes',
                  ),
                  onTap: () => _showPrivacy(context),
                ),
                const Divider(height: 1),
                ListTile(
                  minTileHeight: 56,
                  leading: const Icon(Icons.description_outlined),
                  title: const Text('Open-source licenses'),
                  onTap: () => showLicensePage(
                    context: context,
                    applicationName: 'DeviceScope',
                    applicationVersion:
                        '${snapshot.app.versionName.value ?? ''} (${snapshot.app.versionCode.value ?? ''})',
                    applicationIcon: const Icon(
                      Icons.troubleshoot_rounded,
                      size: 48,
                    ),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  static const _themeOptions = [
    (
      mode: ThemeMode.system,
      icon: Icons.settings_brightness_rounded,
      label: 'System',
    ),
    (mode: ThemeMode.light, icon: Icons.light_mode_rounded, label: 'Light'),
    (mode: ThemeMode.dark, icon: Icons.dark_mode_rounded, label: 'Dark'),
  ];

  void _showPrivacy(BuildContext context) {
    showDialog<void>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Privacy by design'),
        content: const SingleChildScrollView(
          child: Text(
            'DeviceScope reads selected device and app characteristics locally. '
            'It does not access persistent device identifiers, phone or SIM data, '
            'accounts, contacts, precise location, Wi-Fi details, advertising IDs, '
            'or an inventory of installed apps. It does not transmit diagnostics to '
            'a server. Copying or sharing a report is always your action.',
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Close'),
          ),
        ],
      ),
    );
  }
}
