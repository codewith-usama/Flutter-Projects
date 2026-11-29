import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../app/dependencies.dart';
import '../../core/utils/formatters.dart';
import '../../processing/domain/operation_models.dart';
import '../common/file_widgets.dart';
import 'operation_tracker.dart';

final class OperationsScreen extends ConsumerWidget {
  const OperationsScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final tracked = ref.watch(operationTrackerProvider);
    final history = ref.watch(operationHistoryProvider);
    return CustomScrollView(
      slivers: [
        SliverAppBar.large(title: const Text('Operations')),
        if (tracked.isNotEmpty)
          SliverPadding(
            padding: const EdgeInsets.symmetric(horizontal: 12),
            sliver: SliverList.builder(
              itemCount: tracked.length,
              itemBuilder: (context, index) =>
                  _TrackedCard(operation: tracked[index]),
            ),
          ),
        history.when(
          loading: () => const SliverToBoxAdapter(
            child: Padding(
              padding: EdgeInsets.all(24),
              child: Center(child: CircularProgressIndicator()),
            ),
          ),
          error: (error, stackTrace) => const SliverFillRemaining(
            child: EmptyState(
              icon: Icons.error_outline,
              title: 'History unavailable',
              message: 'Operation history could not be loaded.',
            ),
          ),
          data: (rows) {
            final trackedIds = tracked.map((operation) => operation.id).toSet();
            final past = rows
                .where((row) => !trackedIds.contains(row.id))
                .toList();
            if (past.isEmpty && tracked.isEmpty) {
              return const SliverFillRemaining(
                child: EmptyState(
                  icon: Icons.sync_outlined,
                  title: 'No operations yet',
                  message:
                      'Your recent conversions and document operations will appear here.',
                ),
              );
            }
            return SliverPadding(
              padding: const EdgeInsets.fromLTRB(12, 8, 12, 24),
              sliver: SliverList.builder(
                itemCount: past.length,
                itemBuilder: (context, index) {
                  final row = past[index];
                  return ListTile(
                    leading: Icon(_statusIcon(row.status)),
                    title: Text(_operationLabel(row.kind)),
                    subtitle: Text(
                      '${row.status} · ${formatDuration(row.durationMillis == null ? null : Duration(milliseconds: row.durationMillis!))}',
                    ),
                    trailing: Text(
                      '${row.outputCount} output${row.outputCount == 1 ? '' : 's'}',
                    ),
                  );
                },
              ),
            );
          },
        ),
      ],
    );
  }
}

final class _TrackedCard extends ConsumerWidget {
  const _TrackedCard({required this.operation});

  final TrackedOperation operation;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final progress = operation.progress;
    final running = operation.status == OperationStatus.running;
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Expanded(
                  child: Text(
                    _operationLabel(operation.kind.name),
                    style: Theme.of(context).textTheme.titleMedium,
                  ),
                ),
                if (running)
                  TextButton(
                    onPressed: () => ref
                        .read(operationTrackerProvider.notifier)
                        .cancel(operation.id),
                    child: const Text('Cancel'),
                  )
                else
                  IconButton(
                    tooltip: 'Dismiss',
                    onPressed: () => ref
                        .read(operationTrackerProvider.notifier)
                        .dismiss(operation.id),
                    icon: const Icon(Icons.close),
                  ),
              ],
            ),
            Text(progress?.message ?? operation.status.name),
            const SizedBox(height: 8),
            Semantics(
              label: progress?.message ?? operation.status.name,
              value: progress?.fraction == null
                  ? null
                  : '${(progress!.fraction! * 100).round()} percent',
              child: LinearProgressIndicator(
                value: running ? progress?.fraction : 1,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

String _operationLabel(String kind) => kind
    .replaceAllMapped(RegExp(r'([A-Z])'), (match) => ' ${match.group(1)}')
    .trim()
    .replaceFirstMapped(RegExp('^.'), (match) => match.group(0)!.toUpperCase());

IconData _statusIcon(String status) => switch (status) {
  'success' => Icons.check_circle_outline,
  'partialSuccess' => Icons.warning_amber_outlined,
  'cancelled' => Icons.cancel_outlined,
  'failure' => Icons.error_outline,
  'interrupted' => Icons.pause_circle_outline,
  _ => Icons.sync,
};
