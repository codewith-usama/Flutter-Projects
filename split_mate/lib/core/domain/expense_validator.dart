import 'package:split_mate/core/domain/domain_failure.dart';
import 'package:split_mate/core/domain/models.dart';

abstract final class ExpenseValidator {
  static void validate(ExpenseRecord expense, GroupLedger ledger) {
    if (expense.groupId != ledger.group.id) {
      throw const ValidationFailure('Expense belongs to a different group.');
    }
    if (expense.currencyCode != ledger.group.currencyCode) {
      throw CurrencyMismatchFailure(
        'This group uses ${ledger.group.currencyCode}.',
      );
    }
    if (expense.title.trim().isEmpty || expense.title.trim().length > 80) {
      throw const ValidationFailure(
        'Title must be between 1 and 80 characters.',
      );
    }
    if (expense.notes != null && expense.notes!.length > 500) {
      throw const ValidationFailure('Notes cannot exceed 500 characters.');
    }
    if (expense.amountMinor <= 0) {
      throw const ValidationFailure('Amount must be greater than zero.');
    }
    final memberIds = ledger.members.map((member) => member.id).toSet();
    final referencedIds = {...expense.paidBy.keys, ...expense.owedBy.keys};
    if (!memberIds.containsAll(referencedIds)) {
      throw const ValidationFailure('Expense references an unknown member.');
    }
    if (expense.paidBy.isEmpty || expense.owedBy.isEmpty) {
      throw const ValidationFailure('Select a payer and participants.');
    }
    if (expense.paidBy.values.any((value) => value < 0) ||
        expense.owedBy.values.any((value) => value < 0)) {
      throw const ValidationFailure('Allocated amounts cannot be negative.');
    }
    final paid = expense.paidBy.values.fold<int>(0, (a, b) => a + b);
    final owed = expense.owedBy.values.fold<int>(0, (a, b) => a + b);
    if (paid != expense.amountMinor || owed != expense.amountMinor) {
      throw const ValidationFailure(
        'Paid and owed allocations must equal the expense amount.',
      );
    }
  }
}
