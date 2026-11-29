import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';
import 'package:split_mate/app/providers.dart';
import 'package:split_mate/core/domain/domain_failure.dart';
import 'package:split_mate/core/domain/models.dart';
import 'package:split_mate/core/domain/money.dart';
import 'package:split_mate/core/domain/split_calculator.dart';
import 'package:split_mate/core/presentation/money_formatter.dart';

class ExpenseEditorPage extends ConsumerStatefulWidget {
  const ExpenseEditorPage({required this.ledger, this.expense, super.key});

  final GroupLedger ledger;
  final ExpenseRecord? expense;

  @override
  ConsumerState<ExpenseEditorPage> createState() => _ExpenseEditorPageState();
}

class _ExpenseEditorPageState extends ConsumerState<ExpenseEditorPage> {
  final _formKey = GlobalKey<FormState>();
  late final TextEditingController _amountController;
  late final TextEditingController _titleController;
  late final TextEditingController _notesController;
  final _payerControllers = <String, TextEditingController>{};
  final _splitControllers = <String, TextEditingController>{};
  late final Set<String> _participantIds;
  late SplitMode _mode;
  late String _singlePayerId;
  late bool _multiplePayers;
  late DateTime _occurredDate;
  String? _category;
  var _saving = false;
  String? _saveError;

  GroupLedger get _ledger => widget.ledger;
  ExpenseRecord? get _existing => widget.expense;

  List<MemberRecord> get _availableMembers => _ledger.members
      .where(
        (member) =>
            member.isActive ||
            _participantIds.contains(member.id) ||
            (_existing?.paidBy.containsKey(member.id) ?? false),
      )
      .toList(growable: false);

  @override
  void initState() {
    super.initState();
    final expense = _existing;
    final activeMembers = _ledger.members
        .where((member) => member.isActive)
        .toList();
    final initialMembers = activeMembers.isNotEmpty
        ? activeMembers
        : _ledger.members;
    _amountController = TextEditingController(
      text: expense == null
          ? ''
          : MoneyFormatter.inputValue(
              expense.amountMinor,
              expense.currencyCode,
            ),
    );
    _titleController = TextEditingController(text: expense?.title ?? '');
    _notesController = TextEditingController(text: expense?.notes ?? '');
    _participantIds =
        expense?.owedBy.keys.toSet() ??
        initialMembers.map((member) => member.id).toSet();
    _mode = expense?.splitMode ?? SplitMode.equal;
    _multiplePayers = (expense?.paidBy.length ?? 1) > 1;
    _singlePayerId =
        expense?.paidBy.keys.firstOrNull ?? initialMembers.first.id;
    _occurredDate = expense?.occurredAt.toLocal() ?? DateTime.now();
    _category = expense?.category;

    for (final member in _ledger.members) {
      final payerAmount = expense?.paidBy[member.id];
      _payerControllers[member.id] = TextEditingController(
        text: payerAmount != null
            ? MoneyFormatter.inputValue(payerAmount, _ledger.group.currencyCode)
            : '',
      );
      _splitControllers[member.id] = TextEditingController(
        text: _initialSplitValue(member.id),
      );
    }
    if (expense == null) _applyModeDefaults(force: true);
  }

  @override
  void dispose() {
    _amountController.dispose();
    _titleController.dispose();
    _notesController.dispose();
    for (final controller in _payerControllers.values) {
      controller.dispose();
    }
    for (final controller in _splitControllers.values) {
      controller.dispose();
    }
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(_existing == null ? 'Add expense' : 'Edit expense'),
        actions: [
          TextButton(
            onPressed: _saving ? null : _save,
            child: _saving
                ? const SizedBox.square(
                    dimension: 20,
                    child: CircularProgressIndicator(strokeWidth: 2),
                  )
                : const Text('Save'),
          ),
          const SizedBox(width: 8),
        ],
      ),
      body: Form(
        key: _formKey,
        child: ListView(
          padding: const EdgeInsets.fromLTRB(16, 8, 16, 40),
          children: [
            Center(
              child: ConstrainedBox(
                constraints: const BoxConstraints(maxWidth: 720),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    TextFormField(
                      controller: _amountController,
                      autofocus: _existing == null,
                      keyboardType: const TextInputType.numberWithOptions(
                        decimal: true,
                      ),
                      inputFormatters: [
                        FilteringTextInputFormatter.allow(RegExp(r'[0-9.,]')),
                      ],
                      style: Theme.of(context).textTheme.headlineMedium,
                      decoration: InputDecoration(
                        labelText: 'Amount',
                        prefixText: '${_ledger.group.currencyCode} ',
                      ),
                      onChanged: (_) => setState(() {}),
                      validator: (value) {
                        try {
                          MoneyParser.parseMinorUnits(
                            value ?? '',
                            _ledger.group.currencyCode,
                          );
                          return null;
                        } on Object catch (error) {
                          return error.toString();
                        }
                      },
                    ),
                    const SizedBox(height: 16),
                    TextFormField(
                      controller: _titleController,
                      textCapitalization: TextCapitalization.sentences,
                      maxLength: 80,
                      decoration: const InputDecoration(
                        labelText: 'What was it for?',
                        hintText: 'Dinner',
                      ),
                      validator: (value) =>
                          value == null || value.trim().isEmpty
                          ? 'Enter a title.'
                          : null,
                    ),
                    const SizedBox(height: 8),
                    _SectionCard(
                      title: 'Paid by',
                      child: Column(
                        children: [
                          SwitchListTile(
                            contentPadding: EdgeInsets.zero,
                            value: _multiplePayers,
                            title: const Text('Multiple payers'),
                            subtitle: const Text(
                              'Turn on when more than one person contributed.',
                            ),
                            onChanged: (value) {
                              setState(() {
                                _multiplePayers = value;
                                if (value &&
                                    _payerControllers[_singlePayerId]!
                                        .text
                                        .isEmpty) {
                                  _payerControllers[_singlePayerId]!.text =
                                      _amountController.text;
                                }
                              });
                            },
                          ),
                          if (!_multiplePayers)
                            DropdownButtonFormField<String>(
                              isExpanded: true,
                              initialValue: _singlePayerId,
                              decoration: const InputDecoration(
                                labelText: 'Payer',
                              ),
                              items: _availableMembers
                                  .map(
                                    (member) => DropdownMenuItem(
                                      value: member.id,
                                      child: Text(member.displayName),
                                    ),
                                  )
                                  .toList(),
                              onChanged: (value) =>
                                  setState(() => _singlePayerId = value!),
                            )
                          else
                            ..._availableMembers.map(
                              (member) => Padding(
                                padding: const EdgeInsets.only(bottom: 8),
                                child: TextField(
                                  controller: _payerControllers[member.id],
                                  keyboardType:
                                      const TextInputType.numberWithOptions(
                                        decimal: true,
                                      ),
                                  decoration: InputDecoration(
                                    labelText: member.displayName,
                                    suffixText: _ledger.group.currencyCode,
                                  ),
                                  onChanged: (_) => setState(() {}),
                                ),
                              ),
                            ),
                        ],
                      ),
                    ),
                    const SizedBox(height: 16),
                    _SectionCard(
                      title: 'Split between',
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.stretch,
                        children: [
                          ..._availableMembers.map(
                            (member) => CheckboxListTile(
                              contentPadding: EdgeInsets.zero,
                              value: _participantIds.contains(member.id),
                              title: Text(member.displayName),
                              subtitle: member.isActive
                                  ? null
                                  : const Text('Inactive member'),
                              onChanged: (value) {
                                setState(() {
                                  if (value ?? false) {
                                    _participantIds.add(member.id);
                                  } else {
                                    _participantIds.remove(member.id);
                                  }
                                  _applyModeDefaults();
                                });
                              },
                            ),
                          ),
                          const SizedBox(height: 8),
                          DropdownButtonFormField<SplitMode>(
                            isExpanded: true,
                            initialValue: _mode,
                            decoration: const InputDecoration(
                              labelText: 'Split method',
                            ),
                            items: const [
                              DropdownMenuItem(
                                value: SplitMode.equal,
                                child: Text('Equally'),
                              ),
                              DropdownMenuItem(
                                value: SplitMode.exact,
                                child: Text('Exact amounts'),
                              ),
                              DropdownMenuItem(
                                value: SplitMode.percentage,
                                child: Text('Percentages'),
                              ),
                              DropdownMenuItem(
                                value: SplitMode.shares,
                                child: Text('Shares / weights'),
                              ),
                            ],
                            onChanged: (value) {
                              setState(() {
                                _mode = value!;
                                _applyModeDefaults(force: true);
                              });
                            },
                          ),
                          const SizedBox(height: 12),
                          if (_mode == SplitMode.equal)
                            _EqualPreview(
                              allocation: _equalPreview(),
                              members: _availableMembers,
                              currencyCode: _ledger.group.currencyCode,
                            )
                          else
                            ..._availableMembers
                                .where(
                                  (member) =>
                                      _participantIds.contains(member.id),
                                )
                                .map(
                                  (member) => Padding(
                                    padding: const EdgeInsets.only(bottom: 8),
                                    child: TextField(
                                      controller: _splitControllers[member.id],
                                      keyboardType:
                                          const TextInputType.numberWithOptions(
                                            decimal: true,
                                          ),
                                      decoration: InputDecoration(
                                        labelText: member.displayName,
                                        suffixText: _splitSuffix,
                                      ),
                                      onChanged: (_) => setState(() {}),
                                    ),
                                  ),
                                ),
                          const SizedBox(height: 4),
                          _AllocationStatus(status: _allocationStatus()),
                        ],
                      ),
                    ),
                    const SizedBox(height: 16),
                    _SectionCard(
                      title: 'Details',
                      child: Column(
                        children: [
                          ListTile(
                            contentPadding: EdgeInsets.zero,
                            leading: const Icon(Icons.calendar_today_outlined),
                            title: const Text('Date'),
                            trailing: Text(
                              DateFormat.yMMMd().format(_occurredDate),
                            ),
                            onTap: _chooseDate,
                          ),
                          const SizedBox(height: 8),
                          DropdownButtonFormField<String?>(
                            isExpanded: true,
                            initialValue: _category,
                            decoration: const InputDecoration(
                              labelText: 'Category (optional)',
                            ),
                            items: const [
                              DropdownMenuItem(
                                value: null,
                                child: Text('None'),
                              ),
                              DropdownMenuItem(
                                value: 'Food',
                                child: Text('Food'),
                              ),
                              DropdownMenuItem(
                                value: 'Travel',
                                child: Text('Travel'),
                              ),
                              DropdownMenuItem(
                                value: 'Stay',
                                child: Text('Stay'),
                              ),
                              DropdownMenuItem(
                                value: 'Shopping',
                                child: Text('Shopping'),
                              ),
                              DropdownMenuItem(
                                value: 'Other',
                                child: Text('Other'),
                              ),
                            ],
                            onChanged: (value) =>
                                setState(() => _category = value),
                          ),
                          const SizedBox(height: 12),
                          TextFormField(
                            controller: _notesController,
                            minLines: 2,
                            maxLines: 5,
                            maxLength: 500,
                            textCapitalization: TextCapitalization.sentences,
                            decoration: const InputDecoration(
                              labelText: 'Notes (optional)',
                              alignLabelWithHint: true,
                            ),
                          ),
                        ],
                      ),
                    ),
                    if (_saveError != null) ...[
                      const SizedBox(height: 12),
                      Text(
                        _saveError!,
                        style: TextStyle(
                          color: Theme.of(context).colorScheme.error,
                        ),
                      ),
                    ],
                    const SizedBox(height: 20),
                    FilledButton.icon(
                      onPressed: _saving ? null : _save,
                      icon: const Icon(Icons.check),
                      label: Text(
                        _existing == null ? 'Save expense' : 'Save changes',
                      ),
                    ),
                    if (_existing != null) ...[
                      const SizedBox(height: 8),
                      Text(
                        'Saving changes recalculates the group balances immediately.',
                        textAlign: TextAlign.center,
                        style: Theme.of(context).textTheme.bodySmall,
                      ),
                    ],
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  String get _splitSuffix => switch (_mode) {
    SplitMode.exact => _ledger.group.currencyCode,
    SplitMode.percentage => '%',
    SplitMode.shares => 'shares',
    SplitMode.equal => '',
  };

  String _initialSplitValue(String memberId) {
    final expense = _existing;
    if (expense == null || !expense.owedBy.containsKey(memberId)) return '';
    return switch (_mode) {
      SplitMode.equal => '',
      SplitMode.exact => MoneyFormatter.inputValue(
        expense.owedBy[memberId]!,
        expense.currencyCode,
      ),
      SplitMode.percentage => _formatPercentage(
        expense.sourceValues[memberId] ?? 0,
      ),
      SplitMode.shares => (expense.sourceValues[memberId] ?? 1).toString(),
    };
  }

  void _applyModeDefaults({bool force = false}) {
    if (_participantIds.isEmpty) return;
    switch (_mode) {
      case SplitMode.equal:
        return;
      case SplitMode.exact:
        try {
          final amount = MoneyParser.parseMinorUnits(
            _amountController.text,
            _ledger.group.currencyCode,
          );
          final equal = SplitCalculator.equal(
            amountMinor: amount,
            participantIds: _participantIds,
          );
          for (final entry in equal.entries) {
            if (force || _splitControllers[entry.key]!.text.isEmpty) {
              _splitControllers[entry.key]!.text = MoneyFormatter.inputValue(
                entry.value,
                _ledger.group.currencyCode,
              );
            }
          }
        } on Object {
          return;
        }
      case SplitMode.percentage:
        final equal = SplitCalculator.equal(
          amountMinor: 1000000,
          participantIds: _participantIds,
        );
        for (final entry in equal.entries) {
          if (force || _splitControllers[entry.key]!.text.isEmpty) {
            _splitControllers[entry.key]!.text = _formatPercentage(entry.value);
          }
        }
      case SplitMode.shares:
        for (final id in _participantIds) {
          if (force || _splitControllers[id]!.text.isEmpty) {
            _splitControllers[id]!.text = '1';
          }
        }
    }
  }

  Map<String, int>? _equalPreview() {
    try {
      return SplitCalculator.equal(
        amountMinor: MoneyParser.parseMinorUnits(
          _amountController.text,
          _ledger.group.currencyCode,
        ),
        participantIds: _participantIds,
      );
    } on Object {
      return null;
    }
  }

  _AllocationStatusData _allocationStatus() {
    try {
      final allocation = _buildAllocation();
      final allocated = allocation.owed.values.fold<int>(0, (a, b) => a + b);
      return _AllocationStatusData(
        valid: true,
        message:
            'Allocated ${MoneyFormatter.format(allocated, _ledger.group.currencyCode)} of '
            '${MoneyFormatter.format(allocation.amountMinor, _ledger.group.currencyCode)}',
      );
    } on Object catch (error) {
      return _AllocationStatusData(valid: false, message: error.toString());
    }
  }

  _ExpenseAllocation _buildAllocation() {
    final amount = MoneyParser.parseMinorUnits(
      _amountController.text,
      _ledger.group.currencyCode,
    );
    final paid = <String, int>{};
    if (_multiplePayers) {
      for (final member in _availableMembers) {
        final input = _payerControllers[member.id]!.text.trim();
        if (input.isNotEmpty) {
          paid[member.id] = MoneyParser.parseMinorUnits(
            input,
            _ledger.group.currencyCode,
          );
        }
      }
      if (paid.values.fold<int>(0, (a, b) => a + b) != amount) {
        throw const ValidationFailure(
          'Payer contributions must add up to the expense amount.',
        );
      }
    } else {
      paid[_singlePayerId] = amount;
    }

    final source = <String, int>{};
    late final Map<String, int> owed;
    switch (_mode) {
      case SplitMode.equal:
        owed = SplitCalculator.equal(
          amountMinor: amount,
          participantIds: _participantIds,
        );
      case SplitMode.exact:
        for (final id in _participantIds) {
          source[id] = MoneyParser.parseMinorUnits(
            _splitControllers[id]!.text,
            _ledger.group.currencyCode,
            allowZero: true,
          );
        }
        owed = SplitCalculator.exact(amountMinor: amount, amounts: source);
      case SplitMode.percentage:
        for (final id in _participantIds) {
          source[id] = MoneyParser.parsePercentageUnits(
            _splitControllers[id]!.text,
          );
        }
        owed = SplitCalculator.percentages(
          amountMinor: amount,
          percentageUnits: source,
        );
      case SplitMode.shares:
        for (final id in _participantIds) {
          final value = int.tryParse(_splitControllers[id]!.text.trim());
          if (value == null) {
            throw const ValidationFailure('Shares must be whole numbers.');
          }
          source[id] = value;
        }
        owed = SplitCalculator.shares(amountMinor: amount, shares: source);
    }
    return _ExpenseAllocation(
      amountMinor: amount,
      paid: paid,
      owed: owed,
      source: source,
    );
  }

  Future<void> _chooseDate() async {
    final selected = await showDatePicker(
      context: context,
      firstDate: DateTime(2000),
      lastDate: DateTime.now().add(const Duration(days: 365)),
      initialDate: _occurredDate,
    );
    if (selected != null) setState(() => _occurredDate = selected);
  }

  Future<void> _save() async {
    if (!_formKey.currentState!.validate()) return;
    setState(() {
      _saving = true;
      _saveError = null;
    });
    try {
      final allocation = _buildAllocation();
      final now = DateTime.now().toUtc();
      final occurredAt = DateTime(
        _occurredDate.year,
        _occurredDate.month,
        _occurredDate.day,
        12,
      ).toUtc();
      await ref
          .read(repositoryProvider)
          .saveExpense(
            ExpenseRecord(
              id: _existing?.id ?? ref.read(idGeneratorProvider).next(),
              groupId: _ledger.group.id,
              title: _titleController.text,
              amountMinor: allocation.amountMinor,
              currencyCode: _ledger.group.currencyCode,
              occurredAt: occurredAt,
              notes: _notesController.text,
              category: _category,
              createdAt: _existing?.createdAt ?? now,
              updatedAt: now,
              splitMode: _mode,
              paidBy: allocation.paid,
              owedBy: allocation.owed,
              sourceValues: allocation.source,
            ),
          );
      if (mounted) Navigator.pop(context);
    } on Object catch (error) {
      if (mounted) {
        setState(() {
          _saving = false;
          _saveError = error.toString();
        });
      }
    }
  }

  String _formatPercentage(int units) {
    final whole = units ~/ 10000;
    final fraction = units.remainder(10000).toString().padLeft(4, '0');
    final trimmed = fraction.replaceFirst(RegExp(r'0+$'), '');
    return trimmed.isEmpty ? '$whole' : '$whole.$trimmed';
  }
}

final class _ExpenseAllocation {
  const _ExpenseAllocation({
    required this.amountMinor,
    required this.paid,
    required this.owed,
    required this.source,
  });

  final int amountMinor;
  final Map<String, int> paid;
  final Map<String, int> owed;
  final Map<String, int> source;
}

final class _AllocationStatusData {
  const _AllocationStatusData({required this.valid, required this.message});

  final bool valid;
  final String message;
}

class _AllocationStatus extends StatelessWidget {
  const _AllocationStatus({required this.status});

  final _AllocationStatusData status;

  @override
  Widget build(BuildContext context) {
    final color = status.valid
        ? Theme.of(context).colorScheme.primary
        : Theme.of(context).colorScheme.error;
    return Semantics(
      liveRegion: true,
      label: status.message,
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(
            status.valid ? Icons.check_circle_outline : Icons.error_outline,
            color: color,
            size: 20,
          ),
          const SizedBox(width: 8),
          Expanded(
            child: Text(
              status.message,
              style: Theme.of(
                context,
              ).textTheme.bodySmall?.copyWith(color: color),
            ),
          ),
        ],
      ),
    );
  }
}

class _EqualPreview extends StatelessWidget {
  const _EqualPreview({
    required this.allocation,
    required this.members,
    required this.currencyCode,
  });

  final Map<String, int>? allocation;
  final List<MemberRecord> members;
  final String currencyCode;

  @override
  Widget build(BuildContext context) {
    if (allocation == null) return const SizedBox.shrink();
    return Column(
      children: [
        for (final member in members)
          if (allocation!.containsKey(member.id))
            Padding(
              padding: const EdgeInsets.symmetric(vertical: 6),
              child: Row(
                children: [
                  Expanded(child: Text(member.displayName)),
                  Text(
                    MoneyFormatter.format(
                      allocation![member.id]!,
                      currencyCode,
                    ),
                  ),
                ],
              ),
            ),
      ],
    );
  }
}

class _SectionCard extends StatelessWidget {
  const _SectionCard({required this.title, required this.child});

  final String title;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Text(title, style: Theme.of(context).textTheme.titleMedium),
            const SizedBox(height: 12),
            child,
          ],
        ),
      ),
    );
  }
}
