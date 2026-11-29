import 'package:flutter/material.dart';

import '../core/design_system.dart';
import '../domain/local_date.dart';
import '../domain/models.dart';

final class ItemCard extends StatelessWidget {
  const ItemCard({
    required this.item,
    required this.today,
    required this.onTap,
    super.key,
  });

  final ExpiryItem item;
  final LocalDate today;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final days = item.daysRemaining(today);
    final color = statusColor(context, days);
    return Card(
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(AppRadii.card),
        child: Padding(
          padding: const EdgeInsets.all(AppSpacing.md),
          child: Row(
            children: [
              Container(
                width: 44,
                height: 44,
                decoration: BoxDecoration(
                  color: color.withValues(alpha: 0.12),
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Icon(_iconFor(item.category), color: color),
              ),
              const SizedBox(width: AppSpacing.md),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      item.title,
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                      style: Theme.of(context).textTheme.titleMedium,
                    ),
                    const SizedBox(height: AppSpacing.xs),
                    Text(
                      '${item.category.label} · ${item.expiryDate.format()}',
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                      style: Theme.of(context).textTheme.bodySmall,
                    ),
                  ],
                ),
              ),
              const SizedBox(width: AppSpacing.sm),
              Semantics(
                label: item.statusLabel(today),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.end,
                  children: [
                    Icon(
                      days < 0
                          ? Icons.warning_amber_rounded
                          : Icons.schedule_rounded,
                      size: 18,
                      color: color,
                    ),
                    const SizedBox(height: AppSpacing.xs),
                    Text(
                      item.statusLabel(today),
                      textAlign: TextAlign.end,
                      style: Theme.of(
                        context,
                      ).textTheme.labelMedium?.copyWith(color: color),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

IconData _iconFor(ItemCategory category) => switch (category) {
  ItemCategory.document => Icons.badge_outlined,
  ItemCategory.warranty => Icons.verified_user_outlined,
  ItemCategory.insurance => Icons.health_and_safety_outlined,
  ItemCategory.subscription => Icons.autorenew_rounded,
  ItemCategory.vehicle => Icons.directions_car_outlined,
  ItemCategory.certification => Icons.workspace_premium_outlined,
  ItemCategory.household => Icons.home_outlined,
  ItemCategory.other => Icons.inventory_2_outlined,
};
