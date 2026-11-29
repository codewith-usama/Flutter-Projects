import 'dart:math';

import 'package:flutter_test/flutter_test.dart';
import 'package:split_mate/core/domain/balance_calculator.dart';
import 'package:split_mate/core/domain/models.dart';
import 'package:split_mate/core/domain/settlement_engine.dart';
import 'package:split_mate/core/domain/split_calculator.dart';

void main() {
  group('balances and settlements', () {
    test('multiple payers and participants produce exact net balances', () {
      final ledger = _ledger(
        expenses: [
          _expense(
            amount: 1000,
            paidBy: {'a': 700, 'b': 300},
            owedBy: {'a': 250, 'b': 250, 'c': 500},
          ),
        ],
      );
      final balances = BalanceCalculator.calculate(ledger);
      expect(balances, {'a': 450, 'b': 50, 'c': -500});
      expect(balances.values.fold<int>(0, (a, b) => a + b), 0);
    });

    test('payer can also be a participant', () {
      final ledger = _ledger(
        expenses: [
          _expense(
            amount: 900,
            paidBy: {'a': 900},
            owedBy: {'a': 300, 'b': 300, 'c': 300},
          ),
        ],
      );
      expect(BalanceCalculator.calculate(ledger), {
        'a': 600,
        'b': -300,
        'c': -300,
      });
    });

    test('suggestions are deterministic and settle every balance', () {
      final balances = {'a': 600, 'b': -300, 'c': -300};
      final suggestions = SettlementEngine.suggest(balances);
      expect(
        suggestions.map(
          (item) =>
              '${item.fromMemberId}->${item.toMemberId}:${item.amountMinor}',
        ),
        ['b->a:300', 'c->a:300'],
      );
      final settledLedger = _ledger(
        expenses: [
          _expense(
            amount: 900,
            paidBy: {'a': 900},
            owedBy: {'a': 300, 'b': 300, 'c': 300},
          ),
        ],
        settlements: [
          for (final item in suggestions)
            SettlementRecord(
              id: '${item.fromMemberId}-${item.toMemberId}',
              groupId: 'g',
              fromMemberId: item.fromMemberId,
              toMemberId: item.toMemberId,
              amountMinor: item.amountMinor,
              occurredAt: DateTime.utc(2026),
              createdAt: DateTime.utc(2026),
            ),
        ],
      );
      expect(
        BalanceCalculator.calculate(
          settledLedger,
        ).values.every((value) => value == 0),
        isTrue,
      );
    });

    test('random expense ledgers always settle to all-zero balances', () {
      final random = Random(20260919);
      for (var run = 0; run < 200; run++) {
        final expenses = <ExpenseRecord>[];
        for (var index = 0; index < 1 + random.nextInt(20); index++) {
          final amount = 1 + random.nextInt(1000000);
          final participants = ['a', 'b', 'c']..shuffle(random);
          final count = 1 + random.nextInt(3);
          expenses.add(
            _expense(
              id: 'e-$run-$index',
              amount: amount,
              paidBy: {participants.first: amount},
              owedBy: SplitCalculator.equal(
                amountMinor: amount,
                participantIds: participants.take(count),
              ),
            ),
          );
        }
        final ledger = _ledger(expenses: expenses);
        final balances = BalanceCalculator.calculate(ledger);
        expect(balances.values.fold<int>(0, (a, b) => a + b), 0);
        final suggestions = SettlementEngine.suggest(balances);
        final settled = _ledger(
          expenses: expenses,
          settlements: [
            for (var i = 0; i < suggestions.length; i++)
              SettlementRecord(
                id: 's-$i',
                groupId: 'g',
                fromMemberId: suggestions[i].fromMemberId,
                toMemberId: suggestions[i].toMemberId,
                amountMinor: suggestions[i].amountMinor,
                occurredAt: DateTime.utc(2026),
                createdAt: DateTime.utc(2026),
              ),
          ],
        );
        expect(
          BalanceCalculator.calculate(
            settled,
          ).values.every((value) => value == 0),
          isTrue,
        );
      }
    });
  });
}

GroupLedger _ledger({
  required List<ExpenseRecord> expenses,
  List<SettlementRecord> settlements = const [],
}) {
  return GroupLedger(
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
      MemberRecord(
        id: 'c',
        groupId: 'g',
        displayName: 'Hamza',
        isActive: true,
        sortOrder: 2,
      ),
    ],
    expenses: expenses,
    settlements: settlements,
  );
}

ExpenseRecord _expense({
  String id = 'e',
  required int amount,
  required Map<String, int> paidBy,
  required Map<String, int> owedBy,
}) {
  return ExpenseRecord(
    id: id,
    groupId: 'g',
    title: 'Expense',
    amountMinor: amount,
    currencyCode: 'PKR',
    occurredAt: DateTime.utc(2026),
    createdAt: DateTime.utc(2026),
    updatedAt: DateTime.utc(2026),
    splitMode: SplitMode.equal,
    paidBy: paidBy,
    owedBy: owedBy,
  );
}
