import 'dart:async';

import 'package:flutter/material.dart';

import '../../core/design_system.dart';
import '../../domain/local_date.dart';
import '../../domain/models.dart';
import '../../domain/policies.dart';
import '../../widgets/item_card.dart';

final class ItemsScreen extends StatefulWidget {
  const ItemsScreen({
    required this.items,
    required this.now,
    required this.onOpen,
    super.key,
  });
  final List<ExpiryItem> items;
  final DateTime now;
  final ValueChanged<String> onOpen;

  @override
  State<ItemsScreen> createState() => _ItemsScreenState();
}

final class _ItemsScreenState extends State<ItemsScreen> {
  final _search = TextEditingController();
  Timer? _debounce;
  String _query = '';
  ItemFilter _filter = ItemFilter.active;
  ItemCategory? _category;

  @override
  void dispose() {
    _debounce?.cancel();
    _search.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final filtered = applyItemFilter(
      widget.items,
      filter: _filter,
      query: _query,
      now: widget.now,
      category: _category,
    );
    final today = LocalDate.fromDateTime(widget.now);
    return ListView(
      key: const PageStorageKey('items'),
      padding: const EdgeInsets.fromLTRB(
        AppSpacing.md,
        AppSpacing.sm,
        AppSpacing.md,
        96,
      ),
      children: [
        SearchBar(
          controller: _search,
          hintText: 'Search titles, categories, and notes',
          leading: const Icon(Icons.search),
          trailing: [
            if (_search.text.isNotEmpty)
              IconButton(
                tooltip: 'Clear search',
                onPressed: () {
                  _search.clear();
                  setState(() => _query = '');
                },
                icon: const Icon(Icons.close),
              ),
          ],
          onChanged: (value) {
            _debounce?.cancel();
            _debounce = Timer(
              const Duration(milliseconds: 250),
              () => mounted ? setState(() => _query = value) : null,
            );
            setState(() {});
          },
        ),
        const SizedBox(height: AppSpacing.md),
        SingleChildScrollView(
          scrollDirection: Axis.horizontal,
          child: Row(
            children: [
              for (final filter in ItemFilter.values) ...[
                FilterChip(
                  selected: _filter == filter,
                  label: Text(_filterLabel(filter)),
                  onSelected: (_) => setState(() => _filter = filter),
                ),
                const SizedBox(width: AppSpacing.sm),
              ],
            ],
          ),
        ),
        const SizedBox(height: AppSpacing.sm),
        DropdownButtonFormField<ItemCategory?>(
          initialValue: _category,
          decoration: const InputDecoration(
            labelText: 'Category',
            prefixIcon: Icon(Icons.filter_list),
          ),
          items: [
            const DropdownMenuItem(value: null, child: Text('All categories')),
            for (final category in ItemCategory.values)
              DropdownMenuItem(value: category, child: Text(category.label)),
          ],
          onChanged: (value) => setState(() => _category = value),
        ),
        const SizedBox(height: AppSpacing.lg),
        Text(
          '${filtered.length} ${filtered.length == 1 ? 'item' : 'items'}',
          style: Theme.of(context).textTheme.titleMedium,
        ),
        const SizedBox(height: AppSpacing.sm),
        if (filtered.isEmpty)
          Padding(
            padding: const EdgeInsets.symmetric(vertical: AppSpacing.xl),
            child: Column(
              children: [
                const Icon(Icons.search_off_rounded, size: 48),
                const SizedBox(height: AppSpacing.md),
                Text(
                  'No items match these filters',
                  style: Theme.of(context).textTheme.titleMedium,
                ),
                TextButton(
                  onPressed: () {
                    _search.clear();
                    setState(() {
                      _query = '';
                      _filter = ItemFilter.active;
                      _category = null;
                    });
                  },
                  child: const Text('Clear filters'),
                ),
              ],
            ),
          )
        else
          for (final item in filtered) ...[
            ItemCard(
              item: item,
              today: today,
              onTap: () => widget.onOpen(item.id),
            ),
            const SizedBox(height: AppSpacing.sm),
          ],
      ],
    );
  }
}

String _filterLabel(ItemFilter filter) => switch (filter) {
  ItemFilter.active => 'Active',
  ItemFilter.overdue => 'Overdue',
  ItemFilter.upcoming => 'Upcoming',
  ItemFilter.archived => 'Archived',
};
