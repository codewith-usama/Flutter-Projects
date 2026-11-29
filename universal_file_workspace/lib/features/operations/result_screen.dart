import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../app/dependencies.dart';
import '../../core/utils/formatters.dart';
import '../../file_core/domain/file_models.dart';
import '../../processing/domain/operation_models.dart';
import '../common/file_widgets.dart';
import '../text_tools/text_editor_screen.dart';
import '../viewer/file_viewer_screen.dart';
import '../workspace/file_action_screen.dart';

final class ResultScreen extends ConsumerWidget {
  const ResultScreen({required this.result, super.key});

  final OperationResult result;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final success =
        result.status == OperationStatus.success ||
        result.status == OperationStatus.partialSuccess;
    return Scaffold(
      appBar: AppBar(title: const Text('Operation result')),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          Icon(
            success ? Icons.check_circle_outline : Icons.error_outline,
            size: 56,
            color: success
                ? Theme.of(context).colorScheme.primary
                : Theme.of(context).colorScheme.error,
          ),
          const SizedBox(height: 12),
          Text(
            _title,
            textAlign: TextAlign.center,
            style: Theme.of(context).textTheme.headlineSmall,
          ),
          if (result.failure != null) ...[
            const SizedBox(height: 8),
            Text(result.failure!.message, textAlign: TextAlign.center),
          ],
          if (result.warnings.isNotEmpty) ...[
            const SizedBox(height: 16),
            Card(
              child: Padding(
                padding: const EdgeInsets.all(16),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text('Completed with warnings'),
                    const SizedBox(height: 8),
                    for (final warning in result.warnings) Text('• $warning'),
                  ],
                ),
              ),
            ),
          ],
          const SizedBox(height: 16),
          for (final artifact in result.outputs)
            Card(
              child: Column(
                children: [
                  ListTile(
                    leading: Icon(iconForFile(artifact.kind)),
                    title: Text(artifact.displayName),
                    subtitle: Text(
                      '${artifact.mimeType} · ${formatBytes(artifact.sizeBytes)}',
                    ),
                  ),
                  Padding(
                    padding: const EdgeInsets.fromLTRB(8, 0, 8, 8),
                    child: Wrap(
                      spacing: 8,
                      runSpacing: 8,
                      children: [
                        OutlinedButton.icon(
                          onPressed: () => _preview(context, ref, artifact),
                          icon: const Icon(Icons.visibility_outlined),
                          label: const Text('Preview'),
                        ),
                        OutlinedButton.icon(
                          onPressed: () => _save(context, ref, artifact),
                          icon: const Icon(Icons.save_alt),
                          label: const Text('Save'),
                        ),
                        OutlinedButton.icon(
                          onPressed: () => ref
                              .read(artifactServiceProvider)
                              .share([artifact]),
                          icon: const Icon(Icons.share_outlined),
                          label: const Text('Share'),
                        ),
                        FilledButton.tonalIcon(
                          onPressed: () => _moreActions(context, ref, artifact),
                          icon: const Icon(Icons.auto_fix_high_outlined),
                          label: const Text('More actions'),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          if (result.outputs.length > 1)
            FilledButton.icon(
              onPressed: () =>
                  ref.read(artifactServiceProvider).share(result.outputs),
              icon: const Icon(Icons.share_outlined),
              label: const Text('Share all results'),
            ),
        ],
      ),
    );
  }

  String get _title => switch (result.status) {
    OperationStatus.success => 'Ready',
    OperationStatus.partialSuccess => 'Partially complete',
    OperationStatus.cancelled => 'Cancelled',
    OperationStatus.interrupted => 'Interrupted',
    _ => 'Could not complete operation',
  };

  Future<FileDescriptor> _descriptor(WidgetRef ref, OutputArtifact artifact) =>
      ref.read(workspaceServiceProvider).addGenerated(artifact);

  Future<void> _preview(
    BuildContext context,
    WidgetRef ref,
    OutputArtifact artifact,
  ) async {
    final file = await _descriptor(ref, artifact);
    if (!context.mounted) return;
    await Navigator.of(context).push(
      MaterialPageRoute<void>(
        builder: (_) => file.format.isText
            ? TextEditorScreen(file: file)
            : FileViewerScreen(file: file),
      ),
    );
  }

  Future<void> _moreActions(
    BuildContext context,
    WidgetRef ref,
    OutputArtifact artifact,
  ) async {
    final file = await _descriptor(ref, artifact);
    if (!context.mounted) return;
    await Navigator.of(context).push(
      MaterialPageRoute<void>(builder: (_) => FileActionScreen(file: file)),
    );
  }

  Future<void> _save(
    BuildContext context,
    WidgetRef ref,
    OutputArtifact artifact,
  ) async {
    final saved = await ref.read(artifactServiceProvider).save(artifact);
    if (!context.mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text(saved ? 'Saved successfully' : 'Save cancelled')),
    );
  }
}
