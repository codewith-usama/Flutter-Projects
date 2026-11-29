import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/http/models.dart';
import '../../core/theme/app_theme.dart';
import '../workspace/workspace_controller.dart';

class HistoryScreen extends ConsumerWidget {
  const HistoryScreen({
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
                        'History',
                        style: Theme.of(context).textTheme.titleLarge,
                      ),
                    ),
                    if (workspace.history.isNotEmpty)
                      TextButton.icon(
                        onPressed: () => _confirmClear(context, controller),
                        icon: const Icon(Icons.delete_sweep_outlined),
                        label: const Text('Clear'),
                      ),
                  ],
                ),
                const SizedBox(height: AppTheme.space3),
                Expanded(
                  child: workspace.history.isEmpty
                      ? const _EmptyHistory()
                      : ListView.separated(
                          itemCount: workspace.history.length,
                          separatorBuilder: (_, _) =>
                              const SizedBox(height: AppTheme.space2),
                          itemBuilder: (context, index) {
                            final item = workspace.history[index];
                            return Card(
                              child: ListTile(
                                leading: _StatusAvatar(item: item),
                                title: Text(
                                  '${item.request.method}  ${item.request.url}',
                                  maxLines: 2,
                                  overflow: TextOverflow.ellipsis,
                                ),
                                subtitle: Text(_metadata(item)),
                                trailing: PopupMenuButton<String>(
                                  tooltip: 'History actions',
                                  onSelected: (action) async {
                                    controller.replaceDraft(item.request);
                                    onOpenRequest();
                                    if (action == 'rerun') {
                                      await controller.send();
                                    }
                                  },
                                  itemBuilder: (context) => const [
                                    PopupMenuItem(
                                      value: 'edit',
                                      child: ListTile(
                                        contentPadding: EdgeInsets.zero,
                                        leading: Icon(Icons.edit_outlined),
                                        title: Text('Edit request'),
                                      ),
                                    ),
                                    PopupMenuItem(
                                      value: 'rerun',
                                      child: ListTile(
                                        contentPadding: EdgeInsets.zero,
                                        leading: Icon(Icons.replay),
                                        title: Text('Rerun'),
                                      ),
                                    ),
                                  ],
                                ),
                                onTap: () {
                                  controller.replaceDraft(item.request);
                                  onOpenRequest();
                                },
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

  static String _metadata(HistoryEntry entry) {
    final local = entry.createdAt.toLocal();
    final timestamp =
        '${local.year}-${_two(local.month)}-${_two(local.day)} '
        '${_two(local.hour)}:${_two(local.minute)}';
    final metrics = <String>[timestamp];
    if (entry.elapsedMs != null) metrics.add('${entry.elapsedMs} ms');
    if (entry.responseBytes != null) metrics.add('${entry.responseBytes} B');
    if (entry.failureKind != null) metrics.add(entry.failureKind!.name);
    return metrics.join('  •  ');
  }

  static String _two(int value) => value.toString().padLeft(2, '0');

  static Future<void> _confirmClear(
    BuildContext context,
    WorkspaceController controller,
  ) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Clear request history?'),
        content: const Text('This removes all local history metadata.'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: const Text('Cancel'),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(context, true),
            child: const Text('Clear'),
          ),
        ],
      ),
    );
    if (confirmed == true) await controller.clearHistory();
  }
}

class _StatusAvatar extends StatelessWidget {
  const _StatusAvatar({required this.item});

  final HistoryEntry item;

  @override
  Widget build(BuildContext context) {
    if (item.statusCode != null) {
      final color = StatusColors.forCode(context, item.statusCode!);
      return CircleAvatar(
        backgroundColor: color.withValues(alpha: 0.12),
        foregroundColor: color,
        child: Text(
          item.statusCode.toString(),
          style: const TextStyle(fontSize: 11, fontWeight: FontWeight.bold),
        ),
      );
    }
    return CircleAvatar(
      backgroundColor: Theme.of(context).colorScheme.errorContainer,
      foregroundColor: Theme.of(context).colorScheme.onErrorContainer,
      child: const Icon(Icons.error_outline),
    );
  }
}

class _EmptyHistory extends StatelessWidget {
  const _EmptyHistory();

  @override
  Widget build(BuildContext context) => const Center(
    child: Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        Icon(Icons.history, size: 48),
        SizedBox(height: AppTheme.space3),
        Text('Sent requests will appear here.'),
        SizedBox(height: AppTheme.space1),
        Text('Response bodies are never stored in history.'),
      ],
    ),
  );
}
