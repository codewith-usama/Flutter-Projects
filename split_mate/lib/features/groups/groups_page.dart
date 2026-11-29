import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:split_mate/app/providers.dart';
import 'package:split_mate/core/domain/models.dart';
import 'package:split_mate/core/domain/money.dart';
import 'package:split_mate/core/presentation/app_theme.dart';
import 'package:split_mate/core/presentation/money_formatter.dart';
import 'package:split_mate/core/services/app_settings.dart';
import 'package:split_mate/features/common/async_error_view.dart';
import 'package:split_mate/features/group/group_detail_page.dart';

class GroupsPage extends ConsumerWidget {
  const GroupsPage({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final groups = ref.watch(groupSummariesProvider);
    return Column(
      children: [
        _PageHeader(onAdd: () => _createGroup(context, ref)),
        Expanded(
          child: groups.when(
            loading: () => const Center(child: CircularProgressIndicator()),
            error: (error, stackTrace) => AsyncErrorView(
              message: 'Could not load groups. ${error.toString()}',
              onRetry: () => ref.invalidate(groupSummariesProvider),
            ),
            data: (items) => _GroupList(
              groups: items,
              onOpen: (group) => _openGroup(context, group),
              onCreate: () => _createGroup(context, ref),
            ),
          ),
        ),
      ],
    );
  }

  Future<void> _createGroup(BuildContext context, WidgetRef ref) async {
    final defaultCurrency =
        ref.read(settingsProvider).value?.defaultCurrency ?? 'PKR';
    final id = await showDialog<String>(
      context: context,
      builder: (context) => CreateGroupDialog(defaultCurrency: defaultCurrency),
    );
    if (id != null && context.mounted) {
      await Navigator.of(context).push<void>(
        MaterialPageRoute(builder: (_) => GroupDetailPage(groupId: id)),
      );
    }
  }

  Future<void> _openGroup(BuildContext context, GroupSummary group) {
    return Navigator.of(context).push<void>(
      MaterialPageRoute(
        builder: (_) => GroupDetailPage(groupId: group.group.id),
      ),
    );
  }
}

class _PageHeader extends StatelessWidget {
  const _PageHeader({required this.onAdd});

  final VoidCallback onAdd;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(24, 24, 16, 16),
      child: Row(
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Groups',
                  style: Theme.of(context).textTheme.headlineMedium,
                ),
                const SizedBox(height: 4),
                Text(
                  'Shared expenses, kept on this device.',
                  style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                    color: Theme.of(context).colorScheme.onSurfaceVariant,
                  ),
                ),
              ],
            ),
          ),
          IconButton.filled(
            onPressed: onAdd,
            tooltip: 'Create group',
            icon: const Icon(Icons.add),
          ),
        ],
      ),
    );
  }
}

class _GroupList extends StatelessWidget {
  const _GroupList({
    required this.groups,
    required this.onOpen,
    required this.onCreate,
  });

  final List<GroupSummary> groups;
  final ValueChanged<GroupSummary> onOpen;
  final VoidCallback onCreate;

  @override
  Widget build(BuildContext context) {
    if (groups.isEmpty) {
      return _EmptyGroups(onCreate: onCreate);
    }
    final active = groups.where((item) => !item.group.isArchived).toList();
    final archived = groups.where((item) => item.group.isArchived).toList();
    return CustomScrollView(
      slivers: [
        SliverPadding(
          padding: const EdgeInsets.fromLTRB(16, 0, 16, 32),
          sliver: SliverList.list(
            children: [
              if (active.isNotEmpty) ...[
                const _SectionLabel('Active'),
                ...active.map(
                  (group) => Padding(
                    padding: const EdgeInsets.only(bottom: 12),
                    child: _GroupCard(group: group, onTap: () => onOpen(group)),
                  ),
                ),
              ],
              if (archived.isNotEmpty) ...[
                const SizedBox(height: 12),
                const _SectionLabel('Archived'),
                ...archived.map(
                  (group) => Padding(
                    padding: const EdgeInsets.only(bottom: 12),
                    child: _GroupCard(group: group, onTap: () => onOpen(group)),
                  ),
                ),
              ],
            ],
          ),
        ),
      ],
    );
  }
}

class _SectionLabel extends StatelessWidget {
  const _SectionLabel(this.text);

  final String text;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(4, 8, 4, 10),
      child: Text(text, style: Theme.of(context).textTheme.titleSmall),
    );
  }
}

class _GroupCard extends StatelessWidget {
  const _GroupCard({required this.group, required this.onTap});

  final GroupSummary group;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    return Card(
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(AppRadii.medium),
        child: LayoutBuilder(
          builder: (context, constraints) => Padding(
            padding: const EdgeInsets.all(16),
            child: constraints.maxWidth < 420
                ? Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      Row(
                        children: [
                          CircleAvatar(
                            backgroundColor: colors.primaryContainer,
                            foregroundColor: colors.onPrimaryContainer,
                            child: Text(
                              group.group.name.characters.first.toUpperCase(),
                            ),
                          ),
                          const SizedBox(width: 12),
                          Expanded(
                            child: Text(
                              group.group.name,
                              style: Theme.of(context).textTheme.titleMedium,
                            ),
                          ),
                          const Icon(Icons.chevron_right),
                        ],
                      ),
                      const SizedBox(height: 12),
                      Text(
                        '${group.memberCount} members • ${group.expenseCount} expenses',
                        style: Theme.of(context).textTheme.bodySmall?.copyWith(
                          color: colors.onSurfaceVariant,
                        ),
                      ),
                      const SizedBox(height: 4),
                      Text(
                        '${MoneyFormatter.format(group.outstandingMinor, group.group.currencyCode)} outstanding',
                        style: Theme.of(context).textTheme.labelLarge,
                      ),
                    ],
                  )
                : Row(
                    children: [
                      CircleAvatar(
                        backgroundColor: colors.primaryContainer,
                        foregroundColor: colors.onPrimaryContainer,
                        child: Text(
                          group.group.name.characters.first.toUpperCase(),
                        ),
                      ),
                      const SizedBox(width: 16),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              group.group.name,
                              maxLines: 2,
                              overflow: TextOverflow.ellipsis,
                              style: Theme.of(context).textTheme.titleMedium,
                            ),
                            const SizedBox(height: 4),
                            Text(
                              '${group.memberCount} members • ${group.expenseCount} expenses',
                              style: Theme.of(context).textTheme.bodySmall
                                  ?.copyWith(color: colors.onSurfaceVariant),
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(width: 12),
                      Column(
                        crossAxisAlignment: CrossAxisAlignment.end,
                        children: [
                          Text(
                            MoneyFormatter.format(
                              group.outstandingMinor,
                              group.group.currencyCode,
                            ),
                            style: Theme.of(context).textTheme.labelLarge,
                          ),
                          Text(
                            'outstanding',
                            style: Theme.of(context).textTheme.bodySmall
                                ?.copyWith(color: colors.onSurfaceVariant),
                          ),
                        ],
                      ),
                      const SizedBox(width: 4),
                      const Icon(Icons.chevron_right),
                    ],
                  ),
          ),
        ),
      ),
    );
  }
}

class _EmptyGroups extends StatelessWidget {
  const _EmptyGroups({required this.onCreate});

  final VoidCallback onCreate;

  @override
  Widget build(BuildContext context) {
    return Center(
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 420),
        child: Padding(
          padding: const EdgeInsets.all(32),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(
                Icons.group_add_outlined,
                size: 56,
                color: Theme.of(context).colorScheme.primary,
              ),
              const SizedBox(height: 16),
              Text(
                'Start with a group',
                style: Theme.of(context).textTheme.headlineSmall,
              ),
              const SizedBox(height: 8),
              const Text(
                'Add people manually, record expenses, and see exactly who owes whom.',
                textAlign: TextAlign.center,
              ),
              const SizedBox(height: 20),
              FilledButton.icon(
                onPressed: onCreate,
                icon: const Icon(Icons.add),
                label: const Text('Create group'),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class CreateGroupDialog extends ConsumerStatefulWidget {
  const CreateGroupDialog({required this.defaultCurrency, super.key});

  final String defaultCurrency;

  @override
  ConsumerState<CreateGroupDialog> createState() => _CreateGroupDialogState();
}

class _CreateGroupDialogState extends ConsumerState<CreateGroupDialog> {
  final _formKey = GlobalKey<FormState>();
  final _nameController = TextEditingController();
  final _membersController = TextEditingController();
  late String _currencyCode = widget.defaultCurrency;
  var _saving = false;
  String? _error;

  @override
  void dispose() {
    _nameController.dispose();
    _membersController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      title: const Text('New group'),
      content: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 440),
        child: Form(
          key: _formKey,
          child: SingleChildScrollView(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                TextFormField(
                  controller: _nameController,
                  autofocus: true,
                  textCapitalization: TextCapitalization.words,
                  maxLength: 80,
                  decoration: const InputDecoration(
                    labelText: 'Group name',
                    hintText: 'Weekend in Lahore',
                  ),
                  validator: (value) => value == null || value.trim().isEmpty
                      ? 'Enter a group name.'
                      : null,
                ),
                const SizedBox(height: 12),
                DropdownButtonFormField<String>(
                  isExpanded: true,
                  initialValue: _currencyCode,
                  decoration: const InputDecoration(labelText: 'Currency'),
                  items: CurrencyCatalog.supported
                      .map(
                        (currency) => DropdownMenuItem(
                          value: currency.code,
                          child: Text('${currency.code} • ${currency.symbol}'),
                        ),
                      )
                      .toList(),
                  onChanged: (value) => setState(() => _currencyCode = value!),
                ),
                const SizedBox(height: 12),
                TextFormField(
                  controller: _membersController,
                  minLines: 3,
                  maxLines: 6,
                  textCapitalization: TextCapitalization.words,
                  decoration: const InputDecoration(
                    labelText: 'Members',
                    hintText: 'Ali\nSara\nHamza',
                    helperText:
                        'One name per line. No Contacts permission needed.',
                    alignLabelWithHint: true,
                  ),
                  validator: (value) => value == null || value.trim().isEmpty
                      ? 'Add at least one member.'
                      : null,
                ),
                if (_error != null) ...[
                  const SizedBox(height: 12),
                  Text(
                    _error!,
                    style: TextStyle(
                      color: Theme.of(context).colorScheme.error,
                    ),
                  ),
                ],
              ],
            ),
          ),
        ),
      ),
      actions: [
        TextButton(
          onPressed: _saving ? null : () => Navigator.pop(context),
          child: const Text('Cancel'),
        ),
        FilledButton(
          onPressed: _saving ? null : _save,
          child: _saving
              ? const SizedBox.square(
                  dimension: 20,
                  child: CircularProgressIndicator(strokeWidth: 2),
                )
              : const Text('Create'),
        ),
      ],
    );
  }

  Future<void> _save() async {
    if (!_formKey.currentState!.validate()) return;
    setState(() {
      _saving = true;
      _error = null;
    });
    try {
      final id = await ref
          .read(repositoryProvider)
          .createGroup(
            name: _nameController.text,
            currencyCode: _currencyCode,
            memberNames: _membersController.text.split('\n'),
          );
      if (mounted) Navigator.pop(context, id);
    } on Object catch (error) {
      if (mounted) {
        setState(() {
          _saving = false;
          _error = error.toString();
        });
      }
    }
  }
}
