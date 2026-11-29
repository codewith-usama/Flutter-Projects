import 'package:flutter/material.dart';

import '../../core/design_system.dart';
import '../../domain/local_date.dart';
import '../../domain/models.dart';
import '../../widgets/item_card.dart';

final class HomeScreen extends StatelessWidget {
  const HomeScreen({
    required this.items,
    required this.now,
    required this.onAdd,
    required this.onOpen,
    super.key,
  });

  final List<ExpiryItem> items;
  final DateTime now;
  final VoidCallback onAdd;
  final ValueChanged<String> onOpen;

  @override
  Widget build(BuildContext context) {
    final today = LocalDate.fromDateTime(now);
    final active = items.where((item) => !item.isArchived).toList()
      ..sort((a, b) => a.expiryDate.compareTo(b.expiryDate));
    if (active.isEmpty) return _EmptyHome(onAdd: onAdd);
    final overdue = active
        .where((item) => item.daysRemaining(today) < 0)
        .toList();
    final week = active
        .where(
          (item) =>
              item.daysRemaining(today) >= 0 && item.daysRemaining(today) <= 7,
        )
        .toList();
    final month = active
        .where(
          (item) =>
              item.daysRemaining(today) > 7 && item.daysRemaining(today) <= 30,
        )
        .toList();
    final later = active
        .where((item) => item.daysRemaining(today) > 30)
        .toList();

    return CustomScrollView(
      key: const PageStorageKey('upcoming'),
      slivers: [
        SliverPadding(
          padding: const EdgeInsets.fromLTRB(
            AppSpacing.md,
            AppSpacing.sm,
            AppSpacing.md,
            AppSpacing.lg,
          ),
          sliver: SliverList.list(
            children: [
              Text(
                'What needs attention',
                style: Theme.of(context).textTheme.titleMedium,
              ),
              const SizedBox(height: AppSpacing.sm),
              Row(
                children: [
                  Expanded(
                    child: _SummaryCard(
                      label: 'Overdue',
                      count: overdue.length,
                      icon: Icons.warning_amber_rounded,
                    ),
                  ),
                  const SizedBox(width: AppSpacing.sm),
                  Expanded(
                    child: _SummaryCard(
                      label: 'Next 7 days',
                      count: week.length,
                      icon: Icons.event_outlined,
                    ),
                  ),
                  const SizedBox(width: AppSpacing.sm),
                  Expanded(
                    child: _SummaryCard(
                      label: 'Active',
                      count: active.length,
                      icon: Icons.inventory_2_outlined,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: AppSpacing.lg),
              ..._section(context, 'Overdue', overdue, today),
              ..._section(context, 'Next 7 days', week, today),
              ..._section(context, 'Next 30 days', month, today),
              ..._section(context, 'Later', later, today),
            ],
          ),
        ),
      ],
    );
  }

  List<Widget> _section(
    BuildContext context,
    String title,
    List<ExpiryItem> sectionItems,
    LocalDate today,
  ) {
    if (sectionItems.isEmpty) return const [];
    return [
      Row(
        children: [
          Text(title, style: Theme.of(context).textTheme.titleLarge),
          const SizedBox(width: AppSpacing.sm),
          Text(
            '${sectionItems.length}',
            style: Theme.of(context).textTheme.labelLarge,
          ),
        ],
      ),
      const SizedBox(height: AppSpacing.sm),
      for (final item in sectionItems) ...[
        ItemCard(item: item, today: today, onTap: () => onOpen(item.id)),
        const SizedBox(height: AppSpacing.sm),
      ],
      const SizedBox(height: AppSpacing.md),
    ];
  }
}

final class _SummaryCard extends StatelessWidget {
  const _SummaryCard({
    required this.label,
    required this.count,
    required this.icon,
  });
  final String label;
  final int count;
  final IconData icon;

  @override
  Widget build(BuildContext context) => Card(
    child: Padding(
      padding: const EdgeInsets.all(AppSpacing.md),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(icon, size: 20, color: Theme.of(context).colorScheme.primary),
          const SizedBox(height: AppSpacing.sm),
          Text('$count', style: Theme.of(context).textTheme.headlineSmall),
          Text(label, maxLines: 2, overflow: TextOverflow.ellipsis),
        ],
      ),
    ),
  );
}

final class _EmptyHome extends StatelessWidget {
  const _EmptyHome({required this.onAdd});
  final VoidCallback onAdd;

  @override
  Widget build(BuildContext context) => Center(
    child: SingleChildScrollView(
      padding: const EdgeInsets.all(AppSpacing.xl),
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 420),
        child: Column(
          children: [
            Icon(
              Icons.event_available_outlined,
              size: 64,
              color: Theme.of(context).colorScheme.primary,
            ),
            const SizedBox(height: AppSpacing.lg),
            Text(
              'Nothing expires unnoticed',
              textAlign: TextAlign.center,
              style: Theme.of(context).textTheme.headlineSmall,
            ),
            const SizedBox(height: AppSpacing.sm),
            const Text(
              'Add a document, warranty, subscription, or household item. Your data stays on this device.',
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: AppSpacing.lg),
            FilledButton.icon(
              onPressed: onAdd,
              icon: const Icon(Icons.add),
              label: const Text('Add first item'),
            ),
          ],
        ),
      ),
    ),
  );
}
