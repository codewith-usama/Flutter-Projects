import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:package_info_plus/package_info_plus.dart';

import '../../core/http/models.dart';
import '../../core/theme/app_theme.dart';
import '../workspace/workspace_controller.dart';

class SettingsScreen extends ConsumerWidget {
  const SettingsScreen({required this.workspace, super.key});

  final WorkspaceState workspace;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final controller = ref.read(workspaceProvider.notifier);
    final settings = workspace.settings;
    return SafeArea(
      top: false,
      child: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 820),
          child: ListView(
            padding: const EdgeInsets.all(AppTheme.space4),
            children: [
              Text('Settings', style: Theme.of(context).textTheme.titleLarge),
              const SizedBox(height: AppTheme.space3),
              _Section(
                title: 'Appearance',
                children: [
                  Padding(
                    padding: const EdgeInsets.all(AppTheme.space4),
                    child: SegmentedButton<AppThemePreference>(
                      segments: const [
                        ButtonSegment(
                          value: AppThemePreference.system,
                          icon: Icon(Icons.brightness_auto),
                          label: Text('System'),
                        ),
                        ButtonSegment(
                          value: AppThemePreference.light,
                          icon: Icon(Icons.light_mode_outlined),
                          label: Text('Light'),
                        ),
                        ButtonSegment(
                          value: AppThemePreference.dark,
                          icon: Icon(Icons.dark_mode_outlined),
                          label: Text('Dark'),
                        ),
                      ],
                      selected: {settings.theme},
                      onSelectionChanged: (value) => controller.updateSettings(
                        settings.copyWith(theme: value.single),
                      ),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: AppTheme.space3),
              _Section(
                title: 'Network',
                children: [
                  SwitchListTile(
                    value: settings.followRedirects,
                    onChanged: (value) => controller.updateSettings(
                      settings.copyWith(followRedirects: value),
                    ),
                    title: const Text('Follow redirects'),
                    subtitle: const Text('At most 5 redirects per request'),
                  ),
                  ListTile(
                    title: const Text('Request timeout'),
                    subtitle: const Text('Connect, read, and overall limit'),
                    trailing: DropdownButton<int>(
                      value: settings.timeoutSeconds,
                      items: const [
                        DropdownMenuItem(value: 10, child: Text('10 s')),
                        DropdownMenuItem(value: 30, child: Text('30 s')),
                        DropdownMenuItem(value: 60, child: Text('60 s')),
                        DropdownMenuItem(value: 120, child: Text('120 s')),
                      ],
                      onChanged: (value) {
                        if (value != null) {
                          controller.updateSettings(
                            settings.copyWith(timeoutSeconds: value),
                          );
                        }
                      },
                    ),
                  ),
                  ListTile(
                    title: const Text('Maximum response body'),
                    subtitle: const Text(
                      'Reception stops when this cap is reached',
                    ),
                    trailing: DropdownButton<int>(
                      value: settings.maxResponseBytes,
                      items: const [
                        DropdownMenuItem(
                          value: 256 * 1024,
                          child: Text('256 KB'),
                        ),
                        DropdownMenuItem(
                          value: 1024 * 1024,
                          child: Text('1 MB'),
                        ),
                        DropdownMenuItem(
                          value: 2 * 1024 * 1024,
                          child: Text('2 MB'),
                        ),
                        DropdownMenuItem(
                          value: 5 * 1024 * 1024,
                          child: Text('5 MB'),
                        ),
                      ],
                      onChanged: (value) {
                        if (value != null) {
                          controller.updateSettings(
                            settings.copyWith(maxResponseBytes: value),
                          );
                        }
                      },
                    ),
                  ),
                  SwitchListTile(
                    value: settings.allowCleartext,
                    onChanged: (value) async {
                      if (value && !await _confirmCleartext(context)) {
                        return;
                      }
                      await controller.updateSettings(
                        settings.copyWith(allowCleartext: value),
                      );
                    },
                    title: const Text('Allow cleartext HTTP'),
                    subtitle: const Text(
                      'Off by default. HTTPS certificate verification is never disabled.',
                    ),
                    secondary: const Icon(Icons.no_encryption_outlined),
                  ),
                ],
              ),
              const SizedBox(height: AppTheme.space3),
              _Section(
                title: 'Local data',
                children: [
                  ListTile(
                    title: const Text('History limit'),
                    subtitle: const Text('Entries also expire after 30 days'),
                    trailing: DropdownButton<int>(
                      value: settings.historyLimit,
                      items: const [
                        DropdownMenuItem(value: 25, child: Text('25')),
                        DropdownMenuItem(value: 50, child: Text('50')),
                        DropdownMenuItem(value: 100, child: Text('100')),
                        DropdownMenuItem(value: 250, child: Text('250')),
                      ],
                      onChanged: (value) {
                        if (value != null) {
                          controller.updateSettings(
                            settings.copyWith(historyLimit: value),
                          );
                        }
                      },
                    ),
                  ),
                  ListTile(
                    leading: const Icon(Icons.history),
                    title: const Text('Request history'),
                    subtitle: Text(
                      '${workspace.history.length} entries; response bodies are not stored',
                    ),
                    trailing: TextButton(
                      onPressed: workspace.history.isEmpty
                          ? null
                          : controller.clearHistory,
                      child: const Text('Clear'),
                    ),
                  ),
                  const ListTile(
                    leading: Icon(Icons.shield_outlined),
                    title: Text('Secret storage'),
                    subtitle: Text(
                      'Secret environment values use platform secure storage. Headers are redacted from history and saved requests.',
                    ),
                  ),
                ],
              ),
              const SizedBox(height: AppTheme.space3),
              _Section(
                title: 'Privacy & about',
                children: [
                  ListTile(
                    leading: const Icon(Icons.privacy_tip_outlined),
                    title: const Text('Privacy model'),
                    subtitle: const Text(
                      'No account, analytics, or HTTP Pocket backend',
                    ),
                    onTap: () => _showPrivacy(context),
                  ),
                  ListTile(
                    leading: const Icon(Icons.policy_outlined),
                    title: const Text('Open-source licenses'),
                    onTap: () => showLicensePage(
                      context: context,
                      applicationName: 'HTTP Pocket',
                    ),
                  ),
                  FutureBuilder<PackageInfo>(
                    future: PackageInfo.fromPlatform(),
                    builder: (context, snapshot) => ListTile(
                      leading: const Icon(Icons.info_outline),
                      title: const Text('HTTP Pocket'),
                      subtitle: Text(
                        snapshot.hasData
                            ? 'Version ${snapshot.data!.version} (${snapshot.data!.buildNumber})'
                            : 'Version information unavailable',
                      ),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: AppTheme.space4),
            ],
          ),
        ),
      ),
    );
  }

  static Future<bool> _confirmCleartext(BuildContext context) async =>
      await showDialog<bool>(
        context: context,
        builder: (context) => AlertDialog(
          icon: const Icon(Icons.warning_amber_rounded),
          title: const Text('Allow insecure HTTP?'),
          content: const Text(
            'Cleartext traffic can be read or changed by others on the network. Enable it only for a development endpoint you trust. This does not weaken HTTPS verification.',
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(context, false),
              child: const Text('Keep disabled'),
            ),
            FilledButton(
              onPressed: () => Navigator.pop(context, true),
              child: const Text('Allow HTTP'),
            ),
          ],
        ),
      ) ??
      false;

  static Future<void> _showPrivacy(BuildContext context) => showDialog<void>(
    context: context,
    builder: (context) => AlertDialog(
      title: const Text('Privacy model'),
      content: const SingleChildScrollView(
        child: Text(
          'HTTP Pocket has no account system, analytics SDK, advertising SDK, or app-owned backend.\n\n'
          'Requests travel directly from this device to the destination you enter. That destination receives the URL, headers, body, and network metadata you choose to send.\n\n'
          'Request history and saved requests stay in app-private local storage. Response bodies are not stored in history. Values marked secret use platform secure storage and are masked in exports and normal UI.\n\n'
          'Uninstalling the app removes its local data according to Android platform behavior.',
        ),
      ),
      actions: [
        FilledButton(
          onPressed: () => Navigator.pop(context),
          child: const Text('Done'),
        ),
      ],
    ),
  );
}

class _Section extends StatelessWidget {
  const _Section({required this.title, required this.children});

  final String title;
  final List<Widget> children;

  @override
  Widget build(BuildContext context) => Card(
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Padding(
          padding: const EdgeInsets.fromLTRB(
            AppTheme.space4,
            AppTheme.space4,
            AppTheme.space4,
            AppTheme.space1,
          ),
          child: Text(title, style: Theme.of(context).textTheme.titleMedium),
        ),
        ...children,
      ],
    ),
  );
}
