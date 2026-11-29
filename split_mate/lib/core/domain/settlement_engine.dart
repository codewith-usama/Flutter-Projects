import 'dart:math' as math;

import 'package:split_mate/core/domain/domain_failure.dart';
import 'package:split_mate/core/domain/models.dart';

abstract final class SettlementEngine {
  static List<SuggestedSettlement> suggest(Map<String, int> balances) {
    if (balances.values.fold<int>(0, (a, b) => a + b) != 0) {
      throw const ValidationFailure('Balances must sum to zero.');
    }
    final debtors =
        balances.entries
            .where((entry) => entry.value < 0)
            .map((entry) => _Position(entry.key, -entry.value))
            .toList()
          ..sort(_positionOrder);
    final creditors =
        balances.entries
            .where((entry) => entry.value > 0)
            .map((entry) => _Position(entry.key, entry.value))
            .toList()
          ..sort(_positionOrder);

    final suggestions = <SuggestedSettlement>[];
    var debtorIndex = 0;
    var creditorIndex = 0;
    while (debtorIndex < debtors.length && creditorIndex < creditors.length) {
      final debtor = debtors[debtorIndex];
      final creditor = creditors[creditorIndex];
      final amount = math.min(debtor.remaining, creditor.remaining);
      suggestions.add(
        SuggestedSettlement(
          fromMemberId: debtor.memberId,
          toMemberId: creditor.memberId,
          amountMinor: amount,
        ),
      );
      debtor.remaining -= amount;
      creditor.remaining -= amount;
      if (debtor.remaining == 0) debtorIndex++;
      if (creditor.remaining == 0) creditorIndex++;
    }
    return List.unmodifiable(suggestions);
  }

  static int _positionOrder(_Position a, _Position b) {
    final amountOrder = b.remaining.compareTo(a.remaining);
    return amountOrder != 0 ? amountOrder : a.memberId.compareTo(b.memberId);
  }
}

final class _Position {
  _Position(this.memberId, this.remaining);

  final String memberId;
  int remaining;
}
