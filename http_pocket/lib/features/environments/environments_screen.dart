import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/http/models.dart';
import '../../core/security/secret_redactor.dart';
import '../../core/theme/app_theme.dart';
import '../workspace/workspace_controller.dart';

class EnvironmentsScreen extends ConsumerWidget {
  const EnvironmentsScreen({required this.workspace, super.key});

  final WorkspaceState workspace;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final controller = ref.read(workspaceProvider.notifier);
    return SafeArea(
      top: false,
      child: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 920),
          child: Padding(
            padding: const EdgeInsets.all(AppTheme.space4),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Row(
                  children: [
                    Expanded(
                      child: Text(
                        'Environments',
                        style: Theme.of(context).textTheme.titleLarge,
                      ),
                    ),
                    FilledButton.icon(
                      onPressed: () => _addEnvironment(context, controller),
                      icon: const Icon(Icons.add),
                      label: const Text('New'),
                    ),
                  ],
                ),
                const SizedBox(height: AppTheme.space2),
                const Text(
                  'Use {{name}} in URLs, parameters, headers, and bodies. Secret values stay in platform secure storage.',
                ),
                const SizedBox(height: AppTheme.space3),
                Expanded(
                  child: workspace.environments.isEmpty
                      ? const Center(child: Text('No environments yet.'))
                      : ListView.separated(
                          itemCount: workspace.environments.length,
                          separatorBuilder: (_, _) =>
                              const SizedBox(height: AppTheme.space2),
                          itemBuilder: (context, index) => _EnvironmentCard(
                            environment: workspace.environments[index],
                            onActivate: () => controller.setActiveEnvironment(
                              workspace.environments[index].id,
                            ),
                            onAdd: () => _addValue(
                              context,
                              controller,
                              workspace.environments[index],
                            ),
                            onDeleteEnvironment: () =>
                                controller.deleteEnvironment(
                                  workspace.environments[index].id,
                                ),
                            onDeleteValue: (id) =>
                                controller.deleteEnvironmentValue(
                                  workspace.environments[index].id,
                                  id,
                                ),
                          ),
                        ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  static Future<void> _addEnvironment(
    BuildContext context,
    WorkspaceController controller,
  ) async {
    final name = TextEditingController();
    final result = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('New environment'),
        content: TextField(
          controller: name,
          autofocus: true,
          decoration: const InputDecoration(
            labelText: 'Name',
            hintText: 'Local development',
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: const Text('Cancel'),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(context, true),
            child: const Text('Create'),
          ),
        ],
      ),
    );
    if (result == true && name.text.trim().isNotEmpty) {
      await controller.addEnvironment(name.text);
    }
    name.dispose();
  }

  static Future<void> _addValue(
    BuildContext context,
    WorkspaceController controller,
    Environment environment,
  ) async {
    final key = TextEditingController();
    final value = TextEditingController();
    var isSecret = false;
    final result = await showDialog<bool>(
      context: context,
      builder: (context) => StatefulBuilder(
        builder: (context, setState) => AlertDialog(
          title: Text('Add value to ${environment.name}'),
          content: SizedBox(
            width: 440,
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                TextField(
                  controller: key,
                  autofocus: true,
                  decoration: const InputDecoration(labelText: 'Variable name'),
                  onChanged: (text) {
                    if (SecretRedactor.isSensitiveName(text)) {
                      setState(() => isSecret = true);
                    }
                  },
                ),
                const SizedBox(height: AppTheme.space2),
                TextField(
                  controller: value,
                  obscureText: isSecret,
                  autocorrect: false,
                  enableSuggestions: false,
                  decoration: const InputDecoration(labelText: 'Value'),
                ),
                SwitchListTile(
                  contentPadding: EdgeInsets.zero,
                  value: isSecret,
                  onChanged: (value) => setState(() => isSecret = value),
                  title: const Text('Secret value'),
                  subtitle: const Text(
                    'Store with Android Keystore protection',
                  ),
                ),
              ],
            ),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(context, false),
              child: const Text('Cancel'),
            ),
            FilledButton(
              onPressed: () => Navigator.pop(context, true),
              child: const Text('Add'),
            ),
          ],
        ),
      ),
    );
    if (result == true && key.text.trim().isNotEmpty) {
      await controller.addEnvironmentValue(
        environment.id,
        key.text,
        value.text,
        isSecret,
      );
    }
    key.dispose();
    value.dispose();
  }
}

class _EnvironmentCard extends StatelessWidget {
  const _EnvironmentCard({
    required this.environment,
    required this.onActivate,
    required this.onAdd,
    required this.onDeleteEnvironment,
    required this.onDeleteValue,
  });

  final Environment environment;
  final VoidCallback onActivate;
  final VoidCallback onAdd;
  final VoidCallback onDeleteEnvironment;
  final ValueChanged<String> onDeleteValue;

  @override
  Widget build(BuildContext context) => Card(
    child: Padding(
      padding: const EdgeInsets.all(AppTheme.space3),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            children: [
              IconButton(
                onPressed: onActivate,
                tooltip: environment.isActive
                    ? 'Active environment'
                    : 'Set active environment',
                icon: Icon(
                  environment.isActive
                      ? Icons.radio_button_checked
                      : Icons.radio_button_unchecked,
                ),
              ),
              Expanded(
                child: Text(
                  environment.name,
                  style: Theme.of(context).textTheme.titleMedium,
                ),
              ),
              if (environment.isActive) const Chip(label: Text('Active')),
              IconButton(
                onPressed: onDeleteEnvironment,
                tooltip: 'Delete environment',
                icon: const Icon(Icons.delete_outline),
              ),
            ],
          ),
          if (environment.values.isEmpty)
            const Padding(
              padding: EdgeInsets.all(AppTheme.space3),
              child: Text('No variables in this environment.'),
            )
          else
            for (final value in environment.values)
              ListTile(
                dense: true,
                leading: Icon(value.isSecret ? Icons.lock : Icons.text_fields),
                title: Text(value.key),
                subtitle: Text(
                  value.isSecret ? SecretRedactor.mask : value.value,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
                trailing: IconButton(
                  onPressed: () => onDeleteValue(value.id),
                  tooltip: 'Delete variable',
                  icon: const Icon(Icons.remove_circle_outline),
                ),
              ),
          Align(
            alignment: Alignment.centerLeft,
            child: TextButton.icon(
              onPressed: onAdd,
              icon: const Icon(Icons.add),
              label: const Text('Add variable'),
            ),
          ),
        ],
      ),
    ),
  );
}
