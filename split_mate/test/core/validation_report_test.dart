import 'package:flutter_test/flutter_test.dart';
import 'package:split_mate/core/domain/currency_policy.dart';
import 'package:split_mate/core/domain/domain_failure.dart';
import 'package:split_mate/core/domain/expense_validator.dart';
import 'package:split_mate/core/domain/models.dart';
import 'package:split_mate/core/services/report_builder.dart';

void main() {
  final ledger = GroupLedger(
    group: GroupRecord(
      id: 'g',
      name: 'Trip',
      currencyCode: 'PKR',
      createdAt: DateTime.utc(2026),
    ),
    members: const [
      MemberRecord(
        id: 'a',
        groupId: 'g',
        displayName: 'Ali',
        isActive: true,
        sortOrder: 0,
      ),
      MemberRecord(
        id: 'b',
        groupId: 'g',
        displayName: 'Sara',
        isActive: true,
        sortOrder: 1,
      ),
    ],
    expenses: [
      ExpenseRecord(
        id: 'e',
        groupId: 'g',
        title: 'Dinner, "dessert"',
        amountMinor: 10000,
        currencyCode: 'PKR',
        occurredAt: DateTime.utc(2026, 9, 19),
        createdAt: DateTime.utc(2026, 9, 19),
        updatedAt: DateTime.utc(2026, 9, 19),
        splitMode: SplitMode.equal,
        paidBy: const {'a': 10000},
        owedBy: const {'a': 5000, 'b': 5000},
      ),
    ],
    settlements: const [],
  );

  test('valid expense passes centralized validation', () {
    expect(
      () => ExpenseValidator.validate(ledger.expenses.single, ledger),
      returnsNormally,
    );
  });

  test('validator rejects mismatched totals and currency', () {
    final invalid = ExpenseRecord(
      id: 'e2',
      groupId: 'g',
      title: 'Taxi',
      amountMinor: 100,
      currencyCode: 'USD',
      occurredAt: DateTime.utc(2026),
      createdAt: DateTime.utc(2026),
      updatedAt: DateTime.utc(2026),
      splitMode: SplitMode.exact,
      paidBy: const {'a': 90},
      owedBy: const {'b': 100},
    );
    expect(
      () => ExpenseValidator.validate(invalid, ledger),
      throwsA(isA<CurrencyMismatchFailure>()),
    );
    expect(
      () => CurrencyPolicy.requireGroupCurrency(
        groupCurrency: 'PKR',
        expenseCurrency: 'USD',
      ),
      throwsA(isA<CurrencyMismatchFailure>()),
    );
  });

  test('text report explains balances, settlement, and limitation', () {
    final report = ReportBuilder.text(ledger);
    expect(report, contains('Ali gets PKR 50.00'));
    expect(report, contains('Sara owes PKR 50.00'));
    expect(report, contains('Sara pays Ali PKR 50.00'));
    expect(report, contains('does not transfer money'));
  });

  test('CSV report uses minor units and escapes user-entered text', () {
    final csv = ReportBuilder.csv(ledger);
    expect(csv, contains('amount_minor,currency'));
    expect(csv, contains('10000,PKR'));
    expect(csv, contains('"Dinner, ""dessert"""'));
  });
}
