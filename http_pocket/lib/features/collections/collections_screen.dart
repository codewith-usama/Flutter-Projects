import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/theme/app_theme.dart';
import '../workspace/workspace_controller.dart';

class CollectionsScreen extends ConsumerWidget {
  const CollectionsScreen({
    required this.workspace,
    required this.onOpenRequest,
    super.key,
  });

  final WorkspaceState workspace;
  final VoidCallback onOpenRequest;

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
                        'Saved requests',
                        style: Theme.of(context).textTheme.titleLarge,
                      ),
                    ),
                    FilledButton.icon(
                      onPressed: () => _saveCurrent(context, controller),
                      icon: const Icon(Icons.bookmark_add_outlined),
                      label: const Text('Save current'),
                    ),
                  ],
                ),
                const SizedBox(height: AppTheme.space2),
                const Text(
                  'Secret fields are masked before a request is saved. Use environment variables to keep reusable credentials.',
                ),
                const SizedBox(height: AppTheme.space3),
                Expanded(
                  child: workspace.savedRequests.isEmpty
                      ? const Center(child: Text('No saved requests yet.'))
                      : ReorderableListView.builder(
                          itemCount: workspace.savedRequests.length,
                          onReorderItem: (oldIndex, newIndex) {
                            controller.moveSavedRequest(oldIndex, newIndex);
                          },
                          itemBuilder: (context, index) {
                            final request = workspace.savedRequests[index];
                            return Padding(
                              key: ValueKey(request.id),
                              padding: const EdgeInsets.only(
                                bottom: AppTheme.space2,
                              ),
                              child: Card(
                                child: ListTile(
                                  leading: const Icon(Icons.drag_handle),
                                  title: Text(request.name),
                                  subtitle: Text(
                                    [
                                      if (request.folder.isNotEmpty)
                                        request.folder,
                                      request.request.method,
                                      request.request.url,
                                    ].join('  •  '),
                                    maxLines: 2,
                                    overflow: TextOverflow.ellipsis,
                                  ),
                                  onTap: () {
                                    controller.replaceDraft(request.request);
                                    onOpenRequest();
                                  },
                                  trailing: PopupMenuButton<String>(
                                    tooltip: 'Saved request actions',
                                    onSelected: (action) {
                                      if (action == 'duplicate') {
                                        controller.duplicateSavedRequest(
                                          request,
                                        );
                                      } else if (action == 'delete') {
                                        controller.deleteSavedRequest(
                                          request.id,
                                        );
                                      }
                                    },
                                    itemBuilder: (context) => const [
                                      PopupMenuItem(
                                        value: 'duplicate',
                                        child: Text('Duplicate'),
                                      ),
                                      PopupMenuItem(
                                        value: 'delete',
                                        child: Text('Delete'),
                                      ),
                                    ],
                                  ),
                                ),
                              ),
                            );
                          },
                        ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  static Future<void> _saveCurrent(
    BuildContext context,
    WorkspaceController controller,
  ) async {
    final name = TextEditingController();
    final folder = TextEditingController();
    final result = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Save current request'),
        content: SizedBox(
          width: 420,
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              TextField(
                controller: name,
                autofocus: true,
                decoration: const InputDecoration(labelText: 'Name'),
              ),
              const SizedBox(height: AppTheme.space2),
              TextField(
                controller: folder,
                decoration: const InputDecoration(
                  labelText: 'Folder (optional)',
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
            child: const Text('Save'),
          ),
        ],
      ),
    );
    if (result == true && name.text.trim().isNotEmpty) {
      await controller.saveCurrentRequest(name.text, folder.text);
    }
    name.dispose();
    folder.dispose();
  }
}
