import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/design_system.dart';
import '../../data/settings_store.dart';

final class SettingsScreen extends ConsumerWidget {
  const SettingsScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final settings = ref.watch(settingsProvider);
    return ListView(
      key: const PageStorageKey('settings'),
      padding: const EdgeInsets.fromLTRB(
        AppSpacing.md,
        AppSpacing.sm,
        AppSpacing.md,
        96,
      ),
      children: [
        Text('Appearance', style: Theme.of(context).textTheme.titleMedium),
        const SizedBox(height: AppSpacing.sm),
        SegmentedButton<ThemeMode>(
          segments: const [
            ButtonSegment(
              value: ThemeMode.system,
              icon: Icon(Icons.brightness_auto),
              label: Text('System'),
            ),
            ButtonSegment(
              value: ThemeMode.light,
              icon: Icon(Icons.light_mode_outlined),
              label: Text('Light'),
            ),
            ButtonSegment(
              value: ThemeMode.dark,
              icon: Icon(Icons.dark_mode_outlined),
              label: Text('Dark'),
            ),
          ],
          selected: {settings.themeMode},
          onSelectionChanged: (value) =>
              ref.read(settingsProvider.notifier).setThemeMode(value.single),
        ),
        const SizedBox(height: AppSpacing.lg),
        Text(
          'Default reminders',
          style: Theme.of(context).textTheme.titleMedium,
        ),
        const SizedBox(height: AppSpacing.xs),
        Text(
          'Applied to new items. Existing reminders stay unchanged.',
          style: Theme.of(context).textTheme.bodySmall,
        ),
        const SizedBox(height: AppSpacing.sm),
        Wrap(
          spacing: AppSpacing.sm,
          runSpacing: AppSpacing.sm,
          children: [
            for (final offset in const [30, 14, 7, 1, 0])
              FilterChip(
                selected: settings.defaultReminderOffsets.contains(offset),
                label: Text(offset == 0 ? 'Expiry day' : '$offset days'),
                onSelected: (selected) {
                  final next = settings.defaultReminderOffsets.toSet();
                  selected ? next.add(offset) : next.remove(offset);
                  ref
                      .read(settingsProvider.notifier)
                      .setDefaultReminders(next.toList());
                },
              ),
          ],
        ),
        const SizedBox(height: AppSpacing.lg),
        Text(
          'Privacy & storage',
          style: Theme.of(context).textTheme.titleMedium,
        ),
        const SizedBox(height: AppSpacing.sm),
        const Card(
          child: Column(
            children: [
              ListTile(
                leading: Icon(Icons.cloud_off_outlined),
                title: Text('Local only'),
                subtitle: Text(
                  'Items, notes, and attachments are not uploaded or analyzed.',
                ),
              ),
              Divider(height: 1),
              ListTile(
                leading: Icon(Icons.folder_copy_outlined),
                title: Text('Private attachment copies'),
                subtitle: Text(
                  'Only files you select are copied into app-private storage.',
                ),
              ),
              Divider(height: 1),
              ListTile(
                leading: Icon(Icons.archive_outlined),
                title: Text('No automatic deletion'),
                subtitle: Text('Archived items remain until you delete them.'),
              ),
            ],
          ),
        ),
        const SizedBox(height: AppSpacing.lg),
        Text('About', style: Theme.of(context).textTheme.titleMedium),
        const SizedBox(height: AppSpacing.sm),
        Card(
          child: Column(
            children: [
              const ListTile(
                leading: Icon(Icons.inventory_2_outlined),
                title: Text('ExpiryBox'),
                subtitle: Text(
                  'Version 0.1.0 · Local-first expiry and warranty tracker',
                ),
              ),
              const Divider(height: 1),
              ListTile(
                leading: const Icon(Icons.policy_outlined),
                title: const Text('Privacy notice'),
                trailing: const Icon(Icons.chevron_right),
                onTap: () => _showPrivacy(context),
              ),
              const Divider(height: 1),
              ListTile(
                leading: const Icon(Icons.code),
                title: const Text('Open-source licenses'),
                trailing: const Icon(Icons.chevron_right),
                onTap: () => showLicensePage(
                  context: context,
                  applicationName: 'ExpiryBox',
                  applicationVersion: '0.1.0',
                  applicationLegalese: '© 2026 ExpiryBox contributors',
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
    showDragHandle: true,
    isScrollControlled: true,
    builder: (context) => SafeArea(
      child: SingleChildScrollView(
        padding: const EdgeInsets.all(AppSpacing.lg),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'Privacy notice',
              style: Theme.of(context).textTheme.headlineSmall,
            ),
            const SizedBox(height: AppSpacing.md),
            const Text(
              'ExpiryBox stores titles, categories, dates, notes, reminder settings, and copies of attachments you explicitly select on this device. It does not require an account, use analytics, upload content, or contact an application server.\n\n'
              'Android or iOS processes notification schedules and system picker interactions. Notification text may be visible on the lock screen according to your system settings. Removing the app normally removes its private data. Deleting an item removes its stored record and attempts to remove its private attachment copies.',
            ),
            const SizedBox(height: AppSpacing.lg),
            Align(
              alignment: Alignment.centerRight,
              child: FilledButton(
                onPressed: () => Navigator.pop(context),
                child: const Text('Done'),
              ),
            ),
          ],
        ),
      ),
    ),
  );
}
