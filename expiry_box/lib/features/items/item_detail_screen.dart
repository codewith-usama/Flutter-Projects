import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/app_exception.dart';
import '../../core/design_system.dart';
import '../../core/providers.dart';
import '../../domain/local_date.dart';
import '../../domain/models.dart';
import 'item_form_screen.dart';

final class ItemDetailScreen extends ConsumerStatefulWidget {
  const ItemDetailScreen({required this.itemId, super.key});
  final String itemId;

  @override
  ConsumerState<ItemDetailScreen> createState() => _ItemDetailScreenState();
}

final class _ItemDetailScreenState extends ConsumerState<ItemDetailScreen> {
  late Future<ItemBundle?> _bundle;

  @override
  void initState() {
    super.initState();
    _reload();
  }

  void _reload() {
    _bundle = ref.read(itemRepositoryProvider).getBundle(widget.itemId);
  }

  @override
  Widget build(BuildContext context) => Scaffold(
    appBar: AppBar(
      title: const Text('Item details'),
      actions: [
        FutureBuilder(
          future: _bundle,
          builder: (context, snapshot) => IconButton(
            tooltip: 'Edit item',
            onPressed: snapshot.data == null
                ? null
                : () => _edit(snapshot.data!),
            icon: const Icon(Icons.edit_outlined),
          ),
        ),
      ],
    ),
    body: FutureBuilder<ItemBundle?>(
      future: _bundle,
      builder: (context, snapshot) {
        if (snapshot.connectionState != ConnectionState.done) {
          return const Center(child: CircularProgressIndicator());
        }
        if (snapshot.hasError) {
          return _ErrorView(onRetry: () => setState(_reload));
        }
        final bundle = snapshot.data;
        if (bundle == null) {
          return const Center(child: Text('This item no longer exists.'));
        }
        return _Details(
          bundle: bundle,
          now: ref.watch(nowProvider),
          onOpenAttachment: _openAttachment,
          onArchive: () => _archive(bundle),
          onDelete: () => _delete(bundle),
        );
      },
    ),
  );

  Future<void> _edit(ItemBundle bundle) async {
    final changed = await Navigator.of(context).push<bool>(
      MaterialPageRoute(builder: (_) => ItemFormScreen(existing: bundle)),
    );
    if (changed == true && mounted) setState(_reload);
  }

  Future<void> _openAttachment(Attachment attachment) async {
    try {
      await ref.read(attachmentStoreProvider).open(attachment);
    } on AppException catch (error) {
      _message(error.message);
    } catch (_) {
      _message('The attachment could not be opened.');
    }
  }

  Future<void> _archive(ItemBundle bundle) async {
    await ref
        .read(itemsProvider.notifier)
        .archive(bundle.item.id, !bundle.item.isArchived);
    if (mounted) setState(_reload);
  }

  Future<void> _delete(ItemBundle bundle) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Delete this item?'),
        content: const Text(
          'Its reminders and app-owned attachment copies will also be removed. This cannot be undone.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: const Text('Cancel'),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(context, true),
            child: const Text('Delete'),
          ),
        ],
      ),
    );
    if (confirmed != true) return;
    await ref.read(itemsProvider.notifier).delete(bundle.item.id);
    if (mounted) {
      Navigator.of(context).pop();
    }
  }

  void _message(String message) {
    if (mounted) {
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(SnackBar(content: Text(message)));
    }
  }
}

final class _Details extends StatelessWidget {
  const _Details({
    required this.bundle,
    required this.now,
    required this.onOpenAttachment,
    required this.onArchive,
    required this.onDelete,
  });
  final ItemBundle bundle;
  final DateTime now;
  final ValueChanged<Attachment> onOpenAttachment;
  final VoidCallback onArchive;
  final VoidCallback onDelete;

  @override
  Widget build(BuildContext context) {
    final item = bundle.item;
    final today = LocalDate.fromDateTime(now);
    final days = item.daysRemaining(today);
    return ListView(
      padding: const EdgeInsets.all(AppSpacing.md),
      children: [
        Card(
          child: Padding(
            padding: const EdgeInsets.all(AppSpacing.lg),
            child: Column(
              children: [
                Icon(
                  days < 0
                      ? Icons.warning_amber_rounded
                      : Icons.event_available_outlined,
                  size: 40,
                  color: Theme.of(context).colorScheme.primary,
                ),
                const SizedBox(height: AppSpacing.md),
                Text(
                  item.title,
                  textAlign: TextAlign.center,
                  style: Theme.of(context).textTheme.headlineSmall,
                ),
                const SizedBox(height: AppSpacing.xs),
                Text(item.category.label),
                const SizedBox(height: AppSpacing.lg),
                Text(
                  item.expiryDate.format('EEEE, d MMMM y'),
                  style: Theme.of(context).textTheme.titleLarge,
                ),
                const SizedBox(height: AppSpacing.xs),
                Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Icon(
                      days < 0 ? Icons.error_outline : Icons.schedule,
                      size: 18,
                    ),
                    const SizedBox(width: AppSpacing.xs),
                    Text(
                      item.statusLabel(today),
                      style: Theme.of(context).textTheme.titleMedium,
                    ),
                  ],
                ),
                if (item.isArchived) ...[
                  const SizedBox(height: AppSpacing.sm),
                  const Chip(
                    avatar: Icon(Icons.archive_outlined),
                    label: Text('Archived'),
                  ),
                ],
              ],
            ),
          ),
        ),
        if (item.startDate case final date?) ...[
          const SizedBox(height: AppSpacing.md),
          _InfoRow(
            icon: Icons.play_circle_outline,
            label: 'Started / purchased',
            value: date.format(),
          ),
        ],
        const SizedBox(height: AppSpacing.lg),
        Text('Reminders', style: Theme.of(context).textTheme.titleMedium),
        const SizedBox(height: AppSpacing.sm),
        if (bundle.reminders.isEmpty)
          const Text('No reminders set')
        else
          for (final reminder in bundle.reminders)
            _InfoRow(
              icon: Icons.notifications_none,
              label: reminder.offsetDays == 0
                  ? 'On expiry day'
                  : '${reminder.offsetDays} days before',
              value:
                  '${reminder.hour.toString().padLeft(2, '0')}:${reminder.minute.toString().padLeft(2, '0')}',
            ),
        if (bundle.attachments.isNotEmpty) ...[
          const SizedBox(height: AppSpacing.lg),
          Text('Attachments', style: Theme.of(context).textTheme.titleMedium),
          const SizedBox(height: AppSpacing.sm),
          for (final attachment in bundle.attachments)
            Card(
              child: ListTile(
                onTap: () => onOpenAttachment(attachment),
                leading: Icon(
                  attachment.mimeType.startsWith('image/')
                      ? Icons.image_outlined
                      : Icons.description_outlined,
                ),
                title: Text(
                  attachment.displayName,
                  overflow: TextOverflow.ellipsis,
                ),
                subtitle: const Text('Stored privately on this device'),
                trailing: const Icon(Icons.open_in_new),
              ),
            ),
        ],
        if (item.notes.isNotEmpty) ...[
          const SizedBox(height: AppSpacing.lg),
          Text('Notes', style: Theme.of(context).textTheme.titleMedium),
          const SizedBox(height: AppSpacing.sm),
          SelectableText(item.notes),
        ],
        const SizedBox(height: AppSpacing.xl),
        OutlinedButton.icon(
          onPressed: onArchive,
          icon: Icon(
            item.isArchived ? Icons.unarchive_outlined : Icons.archive_outlined,
          ),
          label: Text(item.isArchived ? 'Restore item' : 'Archive item'),
        ),
        const SizedBox(height: AppSpacing.sm),
        TextButton.icon(
          style: TextButton.styleFrom(
            foregroundColor: Theme.of(context).colorScheme.error,
          ),
          onPressed: onDelete,
          icon: const Icon(Icons.delete_outline),
          label: const Text('Delete item'),
        ),
        const SizedBox(height: AppSpacing.lg),
      ],
    );
  }
}

final class _InfoRow extends StatelessWidget {
  const _InfoRow({
    required this.icon,
    required this.label,
    required this.value,
  });
  final IconData icon;
  final String label;
  final String value;

  @override
  Widget build(BuildContext context) => ListTile(
    contentPadding: EdgeInsets.zero,
    leading: Icon(icon),
    title: Text(label),
    trailing: Text(value),
  );
}

final class _ErrorView extends StatelessWidget {
  const _ErrorView({required this.onRetry});
  final VoidCallback onRetry;

  @override
  Widget build(BuildContext context) => Center(
    child: Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        const Icon(Icons.error_outline, size: 48),
        const SizedBox(height: AppSpacing.md),
        const Text('Could not load this item'),
        TextButton(onPressed: onRetry, child: const Text('Try again')),
      ],
    ),
  );
}
