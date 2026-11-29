import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../app/dependencies.dart';
import '../common/file_widgets.dart';
import 'file_action_screen.dart';

final class WorkspaceScreen extends ConsumerWidget {
  const WorkspaceScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final recents = ref.watch(recentFilesProvider);
    return CustomScrollView(
      slivers: [
        SliverAppBar.large(
          title: const Text('Workspace'),
          actions: [
            IconButton(
              tooltip: 'Clear recents',
              onPressed: () => _confirmClear(context, ref),
              icon: const Icon(Icons.delete_sweep_outlined),
            ),
          ],
        ),
        recents.when(
          loading: () => const SliverFillRemaining(
            child: Center(child: CircularProgressIndicator()),
          ),
          error: (error, stackTrace) => const SliverFillRemaining(
            child: EmptyState(
              icon: Icons.error_outline,
              title: 'Recents unavailable',
              message: 'The local recent-file list could not be loaded.',
            ),
          ),
          data: (files) => files.isEmpty
              ? const SliverFillRemaining(
                  child: EmptyState(
                    icon: Icons.folder_open_outlined,
                    title: 'No recent files',
                    message: 'Files you open or create will appear here.',
                  ),
                )
              : SliverPadding(
                  padding: const EdgeInsets.fromLTRB(8, 0, 8, 24),
                  sliver: SliverList.builder(
                    itemCount: files.length,
                    itemBuilder: (context, index) {
                      final file = files[index];
                      return FileListTile(
                        file: file,
                        onTap: () => Navigator.of(context).push(
                          MaterialPageRoute<void>(
                            builder: (_) => FileActionScreen(file: file),
                          ),
                        ),
                        trailing: IconButton(
                          tooltip: 'Remove from recents',
                          onPressed: () async {
                            await ref
                                .read(workspaceServiceProvider)
                                .remove(file);
                          },
                          icon: const Icon(Icons.close),
                        ),
                      );
                    },
                  ),
                ),
        ),
      ],
    );
  }

  Future<void> _confirmClear(BuildContext context, WidgetRef ref) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Clear recents?'),
        content: const Text(
          'This removes local references and releases persisted access when no longer needed. Original files are not deleted.',
        ),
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
    if (confirmed == true) {
      await ref.read(workspaceServiceProvider).clearRecents();
    }
  }
}
