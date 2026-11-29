import 'package:split_mate/core/domain/domain_failure.dart';

abstract final class SplitCalculator {
  static Map<String, int> equal({
    required int amountMinor,
    required Iterable<String> participantIds,
  }) {
    final ids = _validatedIds(participantIds);
    return proportional(
      amountMinor: amountMinor,
      weights: {for (final id in ids) id: 1},
    );
  }

  static Map<String, int> exact({
    required int amountMinor,
    required Map<String, int> amounts,
  }) {
    _validateAmount(amountMinor);
    if (amounts.isEmpty || amounts.values.any((value) => value < 0)) {
      throw const ValidationFailure('Exact shares must be zero or greater.');
    }
    final total = amounts.values.fold<int>(0, (sum, value) => sum + value);
    if (total != amountMinor) {
      throw ValidationFailure(
        'Exact shares must add up to the expense amount.',
      );
    }
    return Map.unmodifiable(Map.of(amounts));
  }

  static Map<String, int> percentages({
    required int amountMinor,
    required Map<String, int> percentageUnits,
  }) {
    if (percentageUnits.values.fold<int>(0, (a, b) => a + b) != 1000000) {
      throw const ValidationFailure('Percentages must add up to 100%.');
    }
    return proportional(amountMinor: amountMinor, weights: percentageUnits);
  }

  static Map<String, int> shares({
    required int amountMinor,
    required Map<String, int> shares,
  }) {
    if (shares.values.any((value) => value <= 0)) {
      throw const ValidationFailure('Shares must be greater than zero.');
    }
    return proportional(amountMinor: amountMinor, weights: shares);
  }

  /// Uses largest remainder allocation. Equal remainders are resolved by stable
  /// member ID ordering, so the same input always produces the same result.
  static Map<String, int> proportional({
    required int amountMinor,
    required Map<String, int> weights,
  }) {
    _validateAmount(amountMinor);
    final ids = _validatedIds(weights.keys);
    if (weights.values.any((weight) => weight < 0)) {
      throw const ValidationFailure('Split weights cannot be negative.');
    }
    final totalWeight = weights.values.fold<BigInt>(
      BigInt.zero,
      (sum, value) => sum + BigInt.from(value),
    );
    if (totalWeight <= BigInt.zero) {
      throw const ValidationFailure('At least one split weight is required.');
    }

    final amount = BigInt.from(amountMinor);
    final result = <String, int>{};
    final remainders = <({String id, BigInt remainder})>[];
    var allocated = 0;
    for (final id in ids) {
      final product = amount * BigInt.from(weights[id]!);
      final floor = product ~/ totalWeight;
      final value = floor.toInt();
      result[id] = value;
      allocated += value;
      remainders.add((id: id, remainder: product.remainder(totalWeight)));
    }
    remainders.sort((a, b) {
      final remainderOrder = b.remainder.compareTo(a.remainder);
      return remainderOrder != 0 ? remainderOrder : a.id.compareTo(b.id);
    });
    final unitsLeft = amountMinor - allocated;
    for (var i = 0; i < unitsLeft; i++) {
      final id = remainders[i].id;
      result[id] = result[id]! + 1;
    }
    return Map.unmodifiable(result);
  }

  static List<String> _validatedIds(Iterable<String> source) {
    final ids = source.toSet().toList()..sort();
    if (ids.isEmpty || ids.any((id) => id.trim().isEmpty)) {
      throw const ValidationFailure('Choose at least one participant.');
    }
    return ids;
  }

  static void _validateAmount(int amountMinor) {
    if (amountMinor <= 0) {
      throw const ValidationFailure('Amount must be greater than zero.');
    }
  }
}
