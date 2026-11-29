import 'package:split_mate/core/domain/domain_failure.dart';
import 'package:split_mate/core/domain/models.dart';

abstract final class BalanceCalculator {
  static Map<String, int> calculate(GroupLedger ledger) {
    final balances = <String, int>{
      for (final member in ledger.members) member.id: 0,
    };
    for (final expense in ledger.expenses) {
      for (final entry in expense.paidBy.entries) {
        _ensureMember(balances, entry.key);
        balances[entry.key] = balances[entry.key]! + entry.value;
      }
      for (final entry in expense.owedBy.entries) {
        _ensureMember(balances, entry.key);
        balances[entry.key] = balances[entry.key]! - entry.value;
      }
    }
    for (final settlement in ledger.settlements) {
      _ensureMember(balances, settlement.fromMemberId);
      _ensureMember(balances, settlement.toMemberId);
      // A debtor paying money reduces their debt; a creditor receiving it
      // reduces the amount still owed to them.
      balances[settlement.fromMemberId] =
          balances[settlement.fromMemberId]! + settlement.amountMinor;
      balances[settlement.toMemberId] =
          balances[settlement.toMemberId]! - settlement.amountMinor;
    }
    final sum = balances.values.fold<int>(0, (a, b) => a + b);
    if (sum != 0) {
      throw const ValidationFailure('Ledger balances do not sum to zero.');
    }
    return Map.unmodifiable(balances);
  }

  static void _ensureMember(Map<String, int> balances, String memberId) {
    if (!balances.containsKey(memberId)) {
      throw ValidationFailure('Ledger references unknown member $memberId.');
    }
  }
}
