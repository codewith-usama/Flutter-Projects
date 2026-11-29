import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../app/dependencies.dart';
import '../../persistence/repositories/settings_repository.dart';
import 'settings_controller.dart';

final class SettingsScreen extends ConsumerWidget {
  const SettingsScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final settings =
        ref.watch(settingsControllerProvider).value ?? const AppSettings();
    return ListView(
      children: [
        const _SettingsHeader(),
        const _SectionLabel('Appearance'),
        ListTile(
          title: const Text('Theme'),
          subtitle: Text(settings.themeMode),
          trailing: DropdownButton<ThemeMode>(
            value: themeModeFrom(settings.themeMode),
            items: [
              for (final mode in ThemeMode.values)
                DropdownMenuItem(value: mode, child: Text(mode.name)),
            ],
            onChanged: (mode) {
              if (mode != null) {
                ref.read(settingsControllerProvider.notifier).setTheme(mode);
              }
            },
          ),
        ),
        const _SectionLabel('Image defaults'),
        ListTile(
          title: const Text('Output format'),
          trailing: DropdownButton<String>(
            value: settings.defaultImageFormat,
            items: const [
              DropdownMenuItem(value: 'jpeg', child: Text('JPEG')),
              DropdownMenuItem(value: 'png', child: Text('PNG')),
              DropdownMenuItem(value: 'webp', child: Text('WebP')),
            ],
            onChanged: (value) {
              if (value != null) {
                ref
                    .read(settingsControllerProvider.notifier)
                    .setImageFormat(value);
              }
            },
          ),
        ),
        ListTile(
          title: const Text('JPEG/WebP quality'),
          subtitle: Slider(
            value: settings.defaultImageQuality.toDouble(),
            min: 25,
            max: 100,
            divisions: 15,
            label: '${settings.defaultImageQuality}',
            onChanged: (value) => ref
                .read(settingsControllerProvider.notifier)
                .setImageQuality(value.round()),
          ),
        ),
        const _SectionLabel('PDF defaults'),
        ListTile(
          title: const Text('Images-to-PDF page size'),
          trailing: DropdownButton<String>(
            value: settings.defaultPdfPageSize,
            items: const [
              DropdownMenuItem(
                value: 'original',
                child: Text('Original / Fit'),
              ),
              DropdownMenuItem(value: 'a4', child: Text('A4')),
              DropdownMenuItem(value: 'letter', child: Text('Letter')),
            ],
            onChanged: (value) {
              if (value != null) {
                ref
                    .read(settingsControllerProvider.notifier)
                    .setPdfPageSize(value);
              }
            },
          ),
        ),
        const _SectionLabel('Local data'),
        ListTile(
          title: const Text('Operation history retention'),
          subtitle: const Text('Older local history is deleted automatically.'),
          trailing: DropdownButton<int>(
            value: settings.historyRetentionDays,
            items: const [
              DropdownMenuItem(value: 7, child: Text('7 days')),
              DropdownMenuItem(value: 30, child: Text('30 days')),
              DropdownMenuItem(value: 90, child: Text('90 days')),
            ],
            onChanged: (value) {
              if (value != null) {
                ref
                    .read(settingsControllerProvider.notifier)
                    .setHistoryRetention(value);
              }
            },
          ),
        ),
        ListTile(
          leading: const Icon(Icons.history_toggle_off),
          title: const Text('Clear operation history'),
          onTap: () async {
            await ref.read(operationHistoryRepositoryProvider).clear();
          },
        ),
        ListTile(
          leading: const Icon(Icons.folder_delete_outlined),
          title: const Text('Clear recents'),
          onTap: () async {
            await ref.read(workspaceServiceProvider).clearRecents();
          },
        ),
        ListTile(
          leading: const Icon(Icons.cleaning_services_outlined),
          title: const Text('Clear generated cache'),
          onTap: () async {
            await ref.read(tempManagerProvider).clearAll();
          },
        ),
        const _SectionLabel('Privacy and about'),
        const ListTile(
          leading: Icon(Icons.privacy_tip_outlined),
          title: Text('Local-first privacy'),
          subtitle: Text(
            'Files are processed on this device. No account, app backend, analytics, or file upload is used.',
          ),
        ),
        const AboutListTile(
          icon: Icon(Icons.info_outline),
          applicationName: 'FileWorkbench',
          applicationVersion: '0.1.0',
          applicationLegalese: 'Phase 1 development build',
        ),
        ListTile(
          leading: const Icon(Icons.description_outlined),
          title: const Text('Open-source licenses'),
          onTap: () => showLicensePage(
            context: context,
            applicationName: 'FileWorkbench',
          ),
        ),
        const SizedBox(height: 32),
      ],
    );
  }
}

final class _SettingsHeader extends StatelessWidget {
  const _SettingsHeader();

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.fromLTRB(16, 24, 16, 16),
    child: Text('Settings', style: Theme.of(context).textTheme.headlineLarge),
  );
}

final class _SectionLabel extends StatelessWidget {
  const _SectionLabel(this.label);

  final String label;

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.fromLTRB(16, 20, 16, 4),
    child: Text(
      label,
      style: Theme.of(context).textTheme.labelLarge?.copyWith(
        color: Theme.of(context).colorScheme.primary,
      ),
    ),
  );
}
