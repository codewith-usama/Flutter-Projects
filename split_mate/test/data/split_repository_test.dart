import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:split_mate/core/domain/balance_calculator.dart';
import 'package:split_mate/core/domain/models.dart';
import 'package:split_mate/core/domain/split_calculator.dart';
import 'package:split_mate/core/utils/id_generator.dart';
import 'package:split_mate/data/database/app_database.dart';
import 'package:split_mate/data/repositories/split_repository.dart';

void main() {
  late AppDatabase database;
  late SplitRepository repository;

  setUp(() {
    database = AppDatabase(NativeDatabase.memory());
    repository = SplitRepository(database, _SequentialIdGenerator());
  });

  tearDown(() => database.close());

  test(
    'group, expense, edit, settlement, and archive persist atomically',
    () async {
      final groupId = await repository.createGroup(
        name: 'Trip',
        currencyCode: 'PKR',
        memberNames: ['Ali', 'Sara', 'Hamza'],
      );
      var ledger = await repository.loadGroupLedger(groupId);
      final members = ledger.members;
      final amount = 1000;
      final owed = SplitCalculator.equal(
        amountMinor: amount,
        participantIds: members.map((member) => member.id),
      );
      final expense = ExpenseRecord(
        id: 'expense-1',
        groupId: groupId,
        title: 'Dinner',
        amountMinor: amount,
        currencyCode: 'PKR',
        occurredAt: DateTime.utc(2026, 9, 19),
        createdAt: DateTime.utc(2026, 9, 19),
        updatedAt: DateTime.utc(2026, 9, 19),
        splitMode: SplitMode.equal,
        paidBy: {members.first.id: amount},
        owedBy: owed,
      );
      await repository.saveExpense(expense);

      ledger = await repository.loadGroupLedger(groupId);
      expect(ledger.expenses.single.title, 'Dinner');
      expect(
        BalanceCalculator.calculate(
          ledger,
        ).values.fold<int>(0, (a, b) => a + b),
        0,
      );

      await repository.saveExpense(
        ExpenseRecord(
          id: expense.id,
          groupId: groupId,
          title: 'Dinner and dessert',
          amountMinor: amount,
          currencyCode: 'PKR',
          occurredAt: expense.occurredAt,
          createdAt: expense.createdAt,
          updatedAt: DateTime.utc(2026, 9, 20),
          splitMode: SplitMode.exact,
          paidBy: expense.paidBy,
          owedBy: {members[0].id: 0, members[1].id: 400, members[2].id: 600},
          sourceValues: {
            members[0].id: 0,
            members[1].id: 400,
            members[2].id: 600,
          },
        ),
      );
      ledger = await repository.loadGroupLedger(groupId);
      final balances = BalanceCalculator.calculate(ledger);
      await repository.recordSettlement(
        groupId: groupId,
        fromMemberId: members[2].id,
        toMemberId: members[0].id,
        amountMinor: 600,
      );
      expect(balances[members[2].id], -600);
      expect(
        BalanceCalculator.calculate(await repository.loadGroupLedger(groupId)),
        {members[0].id: 400, members[1].id: -400, members[2].id: 0},
      );

      final summary = (await repository.loadGroupSummaries()).single;
      expect(summary.memberCount, 3);
      expect(summary.expenseCount, 1);
      expect(summary.totalExpenseMinor, 1000);
      expect(summary.outstandingMinor, 400);

      await repository.setMemberActive(members[2].id, isActive: false);
      await repository.setGroupArchived(groupId, archived: true);
      ledger = await repository.loadGroupLedger(groupId);
      expect(ledger.group.isArchived, isTrue);
      expect(ledger.members[2].isActive, isFalse);
      expect(ledger.expenses.single.title, 'Dinner and dessert');
    },
  );

  test('rejects duplicate member names case-insensitively', () async {
    expect(
      () => repository.createGroup(
        name: 'Trip',
        currencyCode: 'PKR',
        memberNames: ['Ali', 'ali'],
      ),
      throwsA(isA<Exception>()),
    );
  });

  test(
    'deleting an expense removes its allocations and recalculates',
    () async {
      final groupId = await repository.createGroup(
        name: 'Flat',
        currencyCode: 'USD',
        memberNames: ['Alex', 'Blair'],
      );
      final ledger = await repository.loadGroupLedger(groupId);
      final expense = ExpenseRecord(
        id: 'delete-me',
        groupId: groupId,
        title: 'Utilities',
        amountMinor: 5000,
        currencyCode: 'USD',
        occurredAt: DateTime.utc(2026, 9, 20),
        createdAt: DateTime.utc(2026, 9, 20),
        updatedAt: DateTime.utc(2026, 9, 20),
        splitMode: SplitMode.equal,
        paidBy: {ledger.members.first.id: 5000},
        owedBy: SplitCalculator.equal(
          amountMinor: 5000,
          participantIds: ledger.members.map((member) => member.id),
        ),
      );
      await repository.saveExpense(expense);
      await repository.deleteExpense(expense.id);

      final afterDelete = await repository.loadGroupLedger(groupId);
      expect(afterDelete.expenses, isEmpty);
      expect(
        BalanceCalculator.calculate(
          afterDelete,
        ).values.every((value) => value == 0),
        isTrue,
      );
    },
  );
}

final class _SequentialIdGenerator implements IdGenerator {
  var _next = 0;

  @override
  String next() => 'id-${_next++}';
}
