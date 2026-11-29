import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';
import 'package:split_mate/app/providers.dart';
import 'package:split_mate/core/domain/balance_calculator.dart';
import 'package:split_mate/core/domain/models.dart';
import 'package:split_mate/core/domain/settlement_engine.dart';
import 'package:split_mate/core/presentation/money_formatter.dart';
import 'package:split_mate/core/services/report_builder.dart';
import 'package:split_mate/features/common/async_error_view.dart';
import 'package:split_mate/features/expense/expense_editor_page.dart';

class GroupDetailPage extends ConsumerWidget {
  const GroupDetailPage({required this.groupId, super.key});

  final String groupId;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final ledger = ref.watch(groupLedgerProvider(groupId));
    return ledger.when(
      loading: () =>
          const Scaffold(body: Center(child: CircularProgressIndicator())),
      error: (error, stackTrace) => Scaffold(
        appBar: AppBar(),
        body: AsyncErrorView(
          message: 'Could not load this group. ${error.toString()}',
          onRetry: () => ref.invalidate(groupLedgerProvider(groupId)),
        ),
      ),
      data: (data) => _GroupDetailBody(ledger: data),
    );
  }
}

class _GroupDetailBody extends ConsumerWidget {
  const _GroupDetailBody({required this.ledger});

  final GroupLedger ledger;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return DefaultTabController(
      length: 3,
      child: Scaffold(
        appBar: AppBar(
          title: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(ledger.group.name, overflow: TextOverflow.ellipsis),
              Text(
                '${ledger.group.currencyCode} • ${ledger.members.where((member) => member.isActive).length} active members',
                style: Theme.of(context).textTheme.bodySmall,
              ),
            ],
          ),
          actions: [
            IconButton(
              onPressed: () => showModalBottomSheet<void>(
                context: context,
                isScrollControlled: true,
                showDragHandle: true,
                builder: (_) => MembersSheet(ledger: ledger),
              ),
              tooltip: 'Manage members',
              icon: const Icon(Icons.group_outlined),
            ),
            PopupMenuButton<_GroupAction>(
              tooltip: 'Group actions',
              onSelected: (action) => _handleAction(context, ref, action),
              itemBuilder: (context) => [
                const PopupMenuItem(
                  value: _GroupAction.shareSummary,
                  child: ListTile(
                    leading: Icon(Icons.share_outlined),
                    title: Text('Share summary'),
                    contentPadding: EdgeInsets.zero,
                  ),
                ),
                const PopupMenuItem(
                  value: _GroupAction.shareCsv,
                  child: ListTile(
                    leading: Icon(Icons.table_view_outlined),
                    title: Text('Share CSV'),
                    contentPadding: EdgeInsets.zero,
                  ),
                ),
                PopupMenuItem(
                  value: _GroupAction.archive,
                  child: ListTile(
                    leading: Icon(
                      ledger.group.isArchived
                          ? Icons.unarchive_outlined
                          : Icons.archive_outlined,
                    ),
                    title: Text(
                      ledger.group.isArchived ? 'Unarchive' : 'Archive group',
                    ),
                    contentPadding: EdgeInsets.zero,
                  ),
                ),
              ],
            ),
          ],
          bottom: const TabBar(
            tabs: [
              Tab(text: 'Expenses'),
              Tab(text: 'Balances'),
              Tab(text: 'Settle up'),
            ],
          ),
        ),
        body: TabBarView(
          children: [
            ExpensesTab(ledger: ledger),
            BalancesTab(ledger: ledger),
            SettlementsTab(ledger: ledger),
          ],
        ),
        floatingActionButton: ledger.group.isArchived
            ? null
            : FloatingActionButton.extended(
                onPressed: () => Navigator.of(context).push<void>(
                  MaterialPageRoute(
                    builder: (_) => ExpenseEditorPage(ledger: ledger),
                  ),
                ),
                icon: const Icon(Icons.add),
                label: const Text('Expense'),
              ),
      ),
    );
  }

  Future<void> _handleAction(
    BuildContext context,
    WidgetRef ref,
    _GroupAction action,
  ) async {
    try {
      switch (action) {
        case _GroupAction.shareSummary:
          await ref
              .read(shareServiceProvider)
              .shareText(
                title: '${ledger.group.name} — SplitMate summary',
                text: ReportBuilder.text(ledger),
              );
        case _GroupAction.shareCsv:
          await ref
              .read(shareServiceProvider)
              .shareText(
                title: '${ledger.group.name} — SplitMate CSV',
                text: ReportBuilder.csv(ledger),
              );
        case _GroupAction.archive:
          await ref
              .read(repositoryProvider)
              .setGroupArchived(
                ledger.group.id,
                archived: !ledger.group.isArchived,
              );
      }
    } on Object catch (error) {
      if (context.mounted) {
        ScaffoldMessenger.of(
          context,
        ).showSnackBar(SnackBar(content: Text('Action failed: $error')));
      }
    }
  }
}

enum _GroupAction { shareSummary, shareCsv, archive }

class ExpensesTab extends ConsumerWidget {
  const ExpensesTab({required this.ledger, super.key});

  final GroupLedger ledger;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    if (ledger.expenses.isEmpty && ledger.settlements.isEmpty) {
      return const _EmptyTab(
        icon: Icons.receipt_long_outlined,
        title: 'No activity yet',
        message: 'Add the first expense to start calculating balances.',
      );
    }
    final members = {for (final member in ledger.members) member.id: member};
    return ListView(
      padding: const EdgeInsets.fromLTRB(16, 16, 16, 96),
      children: [
        if (ledger.expenses.isNotEmpty) ...[
          _ListHeading(
            title: 'Expense history',
            trailing: '${ledger.expenses.length}',
          ),
          const SizedBox(height: 8),
          Card(
            child: Column(
              children: [
                for (var i = 0; i < ledger.expenses.length; i++) ...[
                  _ExpenseTile(
                    expense: ledger.expenses[i],
                    ledger: ledger,
                    payerNames: ledger.expenses[i].paidBy.keys
                        .map((id) => members[id]?.displayName ?? 'Unknown')
                        .join(', '),
                    onEdit: ledger.group.isArchived
                        ? null
                        : () => Navigator.of(context).push<void>(
                            MaterialPageRoute(
                              builder: (_) => ExpenseEditorPage(
                                ledger: ledger,
                                expense: ledger.expenses[i],
                              ),
                            ),
                          ),
                    onDelete: ledger.group.isArchived
                        ? null
                        : () =>
                              _deleteExpense(context, ref, ledger.expenses[i]),
                  ),
                  if (i != ledger.expenses.length - 1)
                    const Divider(height: 1, indent: 72),
                ],
              ],
            ),
          ),
        ],
        if (ledger.settlements.isNotEmpty) ...[
          const SizedBox(height: 24),
          _ListHeading(
            title: 'Recorded payments',
            trailing: '${ledger.settlements.length}',
          ),
          const SizedBox(height: 8),
          Card(
            child: Column(
              children: [
                for (var i = 0; i < ledger.settlements.length; i++) ...[
                  InkWell(
                    onLongPress: ledger.group.isArchived
                        ? null
                        : () => _deleteSettlement(
                            context,
                            ref,
                            ledger.settlements[i],
                          ),
                    child: Padding(
                      padding: const EdgeInsets.all(16),
                      child: Row(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          const CircleAvatar(
                            child: Icon(Icons.done_all, size: 20),
                          ),
                          const SizedBox(width: 12),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  '${members[ledger.settlements[i].fromMemberId]!.displayName} paid '
                                  '${members[ledger.settlements[i].toMemberId]!.displayName}',
                                ),
                                const SizedBox(height: 4),
                                Text(
                                  '${DateFormat.yMMMd().format(ledger.settlements[i].occurredAt.toLocal())} • '
                                  '${MoneyFormatter.format(ledger.settlements[i].amountMinor, ledger.group.currencyCode)}',
                                  style: Theme.of(context).textTheme.bodySmall,
                                ),
                              ],
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                  if (i != ledger.settlements.length - 1)
                    const Divider(height: 1, indent: 72),
                ],
              ],
            ),
          ),
        ],
      ],
    );
  }

  Future<void> _deleteExpense(
    BuildContext context,
    WidgetRef ref,
    ExpenseRecord expense,
  ) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Delete expense?'),
        content: Text(
          '“${expense.title}” will be removed and all balances will be recalculated.',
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
    if (confirmed == true) {
      await ref.read(repositoryProvider).deleteExpense(expense.id);
    }
  }

  Future<void> _deleteSettlement(
    BuildContext context,
    WidgetRef ref,
    SettlementRecord settlement,
  ) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Remove recorded payment?'),
        content: const Text(
          'This only removes the offline record. Balances will be recalculated.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: const Text('Cancel'),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(context, true),
            child: const Text('Remove'),
          ),
        ],
      ),
    );
    if (confirmed == true) {
      await ref.read(repositoryProvider).deleteSettlement(settlement.id);
    }
  }
}

class _ExpenseTile extends StatelessWidget {
  const _ExpenseTile({
    required this.expense,
    required this.ledger,
    required this.payerNames,
    required this.onEdit,
    required this.onDelete,
  });

  final ExpenseRecord expense;
  final GroupLedger ledger;
  final String payerNames;
  final VoidCallback? onEdit;
  final VoidCallback? onDelete;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 12, 4, 12),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          CircleAvatar(child: Icon(_categoryIcon(expense.category), size: 20)),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  expense.title,
                  style: Theme.of(context).textTheme.titleMedium,
                ),
                const SizedBox(height: 4),
                Text(
                  'Paid by $payerNames • ${DateFormat.yMMMd().format(expense.occurredAt.toLocal())}',
                  style: Theme.of(context).textTheme.bodySmall,
                ),
                const SizedBox(height: 4),
                Text(
                  MoneyFormatter.format(
                    expense.amountMinor,
                    expense.currencyCode,
                  ),
                  style: Theme.of(context).textTheme.labelLarge,
                ),
              ],
            ),
          ),
          PopupMenuButton<_ExpenseAction>(
            enabled: onEdit != null,
            tooltip: 'Expense actions',
            onSelected: (value) => value == _ExpenseAction.edit
                ? onEdit?.call()
                : onDelete?.call(),
            itemBuilder: (context) => const [
              PopupMenuItem(value: _ExpenseAction.edit, child: Text('Edit')),
              PopupMenuItem(
                value: _ExpenseAction.delete,
                child: Text('Delete'),
              ),
            ],
          ),
        ],
      ),
    );
  }

  IconData _categoryIcon(String? category) => switch (category) {
    'Food' => Icons.restaurant_outlined,
    'Travel' => Icons.directions_car_outlined,
    'Stay' => Icons.hotel_outlined,
    'Shopping' => Icons.shopping_bag_outlined,
    _ => Icons.receipt_long_outlined,
  };
}

enum _ExpenseAction { edit, delete }

class BalancesTab extends StatelessWidget {
  const BalancesTab({required this.ledger, super.key});

  final GroupLedger ledger;

  @override
  Widget build(BuildContext context) {
    final balances = BalanceCalculator.calculate(ledger);
    return ListView(
      padding: const EdgeInsets.fromLTRB(16, 20, 16, 32),
      children: [
        Text(
          'Current balances',
          style: Theme.of(context).textTheme.headlineSmall,
        ),
        const SizedBox(height: 4),
        Text(
          'Positive means the group owes them; negative means they owe the group.',
          style: Theme.of(context).textTheme.bodyMedium?.copyWith(
            color: Theme.of(context).colorScheme.onSurfaceVariant,
          ),
        ),
        const SizedBox(height: 16),
        Card(
          child: Column(
            children: [
              for (var i = 0; i < ledger.members.length; i++) ...[
                _BalanceTile(
                  member: ledger.members[i],
                  balance: balances[ledger.members[i].id] ?? 0,
                  currencyCode: ledger.group.currencyCode,
                ),
                if (i != ledger.members.length - 1)
                  const Divider(height: 1, indent: 72),
              ],
            ],
          ),
        ),
        const SizedBox(height: 16),
        const _InfoCard(
          icon: Icons.calculate_outlined,
          text:
              'Balances include every recorded expense and offline payment. SplitMate never moves money.',
        ),
      ],
    );
  }
}

class _BalanceTile extends StatelessWidget {
  const _BalanceTile({
    required this.member,
    required this.balance,
    required this.currencyCode,
  });

  final MemberRecord member;
  final int balance;
  final String currencyCode;

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    final isPositive = balance > 0;
    final isNegative = balance < 0;
    final label = isPositive
        ? 'gets ${MoneyFormatter.format(balance, currencyCode)}'
        : isNegative
        ? 'owes ${MoneyFormatter.format(-balance, currencyCode)}'
        : 'is settled';
    final color = isPositive
        ? colors.primary
        : isNegative
        ? colors.error
        : colors.onSurfaceVariant;
    final icon = isPositive
        ? Icons.south_west
        : isNegative
        ? Icons.north_east
        : Icons.check;
    return Semantics(
      label: '${member.displayName} $label',
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            CircleAvatar(child: Text(member.displayName.characters.first)),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    member.displayName,
                    style: Theme.of(context).textTheme.titleMedium,
                  ),
                  if (!member.isActive) const Text('Inactive member'),
                  const SizedBox(height: 4),
                  Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Icon(icon, color: color, size: 18),
                      const SizedBox(width: 6),
                      Expanded(
                        child: Text(
                          label,
                          style: Theme.of(
                            context,
                          ).textTheme.labelLarge?.copyWith(color: color),
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class SettlementsTab extends ConsumerWidget {
  const SettlementsTab({required this.ledger, super.key});

  final GroupLedger ledger;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final members = {for (final member in ledger.members) member.id: member};
    final balances = BalanceCalculator.calculate(ledger);
    final suggestions = SettlementEngine.suggest(balances);
    return ListView(
      padding: const EdgeInsets.fromLTRB(16, 20, 16, 32),
      children: [
        Text(
          'Suggested settlements',
          style: Theme.of(context).textTheme.headlineSmall,
        ),
        const SizedBox(height: 4),
        Text(
          'A deterministic way to bring every balance to zero.',
          style: Theme.of(context).textTheme.bodyMedium?.copyWith(
            color: Theme.of(context).colorScheme.onSurfaceVariant,
          ),
        ),
        const SizedBox(height: 16),
        if (suggestions.isEmpty)
          const _EmptyTab(
            icon: Icons.celebration_outlined,
            title: 'Everyone is settled',
            message: 'There are no outstanding transfers for this group.',
            compact: true,
          )
        else
          ...suggestions.map(
            (suggestion) => Padding(
              padding: const EdgeInsets.only(bottom: 12),
              child: Card(
                child: Padding(
                  padding: const EdgeInsets.all(16),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      Row(
                        children: [
                          Expanded(
                            child: Text(
                              members[suggestion.fromMemberId]!.displayName,
                              style: Theme.of(context).textTheme.titleMedium,
                            ),
                          ),
                          const Padding(
                            padding: EdgeInsets.symmetric(horizontal: 8),
                            child: Icon(Icons.arrow_forward),
                          ),
                          Expanded(
                            child: Text(
                              members[suggestion.toMemberId]!.displayName,
                              textAlign: TextAlign.end,
                              style: Theme.of(context).textTheme.titleMedium,
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 12),
                      Text(
                        MoneyFormatter.format(
                          suggestion.amountMinor,
                          ledger.group.currencyCode,
                        ),
                        textAlign: TextAlign.center,
                        style: Theme.of(context).textTheme.headlineSmall,
                      ),
                      if (!ledger.group.isArchived) ...[
                        const SizedBox(height: 12),
                        OutlinedButton.icon(
                          onPressed: () => _record(context, ref, suggestion),
                          icon: const Icon(Icons.check_circle_outline),
                          label: const Text('Record as paid'),
                        ),
                      ],
                    ],
                  ),
                ),
              ),
            ),
          ),
        const SizedBox(height: 8),
        const _InfoCard(
          icon: Icons.info_outline,
          text:
              'These are suggestions only. SplitMate does not hold, send, or receive money. “Record as paid” creates an offline bookkeeping entry.',
        ),
      ],
    );
  }

  Future<void> _record(
    BuildContext context,
    WidgetRef ref,
    SuggestedSettlement suggestion,
  ) async {
    final members = {for (final member in ledger.members) member.id: member};
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Record payment?'),
        content: Text(
          'Record that ${members[suggestion.fromMemberId]!.displayName} paid '
          '${members[suggestion.toMemberId]!.displayName} '
          '${MoneyFormatter.format(suggestion.amountMinor, ledger.group.currencyCode)}? '
          'No money will be transferred.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: const Text('Cancel'),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(context, true),
            child: const Text('Record'),
          ),
        ],
      ),
    );
    if (confirmed == true) {
      await ref
          .read(repositoryProvider)
          .recordSettlement(
            groupId: ledger.group.id,
            fromMemberId: suggestion.fromMemberId,
            toMemberId: suggestion.toMemberId,
            amountMinor: suggestion.amountMinor,
          );
    }
  }
}

class MembersSheet extends ConsumerStatefulWidget {
  const MembersSheet({required this.ledger, super.key});

  final GroupLedger ledger;

  @override
  ConsumerState<MembersSheet> createState() => _MembersSheetState();
}

class _MembersSheetState extends ConsumerState<MembersSheet> {
  final _controller = TextEditingController();
  var _saving = false;
  String? _error;

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final ledger =
        ref.watch(groupLedgerProvider(widget.ledger.group.id)).value ??
        widget.ledger;
    return SafeArea(
      child: Padding(
        padding: EdgeInsets.fromLTRB(
          16,
          0,
          16,
          16 + MediaQuery.viewInsetsOf(context).bottom,
        ),
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 600, maxHeight: 640),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Text('Members', style: Theme.of(context).textTheme.headlineSmall),
              const SizedBox(height: 4),
              Text(
                'Deactivating a member keeps all historical expenses intact.',
                style: Theme.of(context).textTheme.bodyMedium,
              ),
              const SizedBox(height: 12),
              Flexible(
                child: ListView.builder(
                  shrinkWrap: true,
                  itemCount: ledger.members.length,
                  itemBuilder: (context, index) {
                    final member = ledger.members[index];
                    return SwitchListTile(
                      value: member.isActive,
                      title: Text(member.displayName),
                      subtitle: Text(member.isActive ? 'Active' : 'Inactive'),
                      onChanged: ledger.group.isArchived
                          ? null
                          : (value) => ref
                                .read(repositoryProvider)
                                .setMemberActive(member.id, isActive: value),
                    );
                  },
                ),
              ),
              if (!ledger.group.isArchived) ...[
                const Divider(),
                Row(
                  children: [
                    Expanded(
                      child: TextField(
                        controller: _controller,
                        textCapitalization: TextCapitalization.words,
                        decoration: InputDecoration(
                          labelText: 'Add member',
                          errorText: _error,
                        ),
                        onSubmitted: (_) => _add(),
                      ),
                    ),
                    const SizedBox(width: 8),
                    IconButton.filled(
                      onPressed: _saving ? null : _add,
                      tooltip: 'Add member',
                      icon: const Icon(Icons.add),
                    ),
                  ],
                ),
              ],
            ],
          ),
        ),
      ),
    );
  }

  Future<void> _add() async {
    setState(() {
      _saving = true;
      _error = null;
    });
    try {
      await ref
          .read(repositoryProvider)
          .addMember(widget.ledger.group.id, _controller.text);
      _controller.clear();
      if (mounted) Navigator.pop(context);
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

class _ListHeading extends StatelessWidget {
  const _ListHeading({required this.title, required this.trailing});

  final String title;
  final String trailing;

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Expanded(
          child: Text(title, style: Theme.of(context).textTheme.titleSmall),
        ),
        Text(trailing, style: Theme.of(context).textTheme.labelMedium),
      ],
    );
  }
}

class _InfoCard extends StatelessWidget {
  const _InfoCard({required this.icon, required this.text});

  final IconData icon;
  final String text;

  @override
  Widget build(BuildContext context) {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Icon(icon, color: Theme.of(context).colorScheme.primary),
            const SizedBox(width: 12),
            Expanded(child: Text(text)),
          ],
        ),
      ),
    );
  }
}

class _EmptyTab extends StatelessWidget {
  const _EmptyTab({
    required this.icon,
    required this.title,
    required this.message,
    this.compact = false,
  });

  final IconData icon;
  final String title;
  final String message;
  final bool compact;

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Padding(
        padding: EdgeInsets.all(compact ? 24 : 40),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(icon, size: 48, color: Theme.of(context).colorScheme.primary),
            const SizedBox(height: 12),
            Text(title, style: Theme.of(context).textTheme.titleLarge),
            const SizedBox(height: 6),
            Text(message, textAlign: TextAlign.center),
          ],
        ),
      ),
    );
  }
}
