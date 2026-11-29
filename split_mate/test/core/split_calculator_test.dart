import 'dart:math';

import 'package:flutter_test/flutter_test.dart';
import 'package:split_mate/core/domain/domain_failure.dart';
import 'package:split_mate/core/domain/split_calculator.dart';

void main() {
  group('SplitCalculator', () {
    test('equal split allocates indivisible remainder by stable member ID', () {
      final result = SplitCalculator.equal(
        amountMinor: 100,
        participantIds: ['c', 'a', 'b'],
      );
      expect(result, {'a': 34, 'b': 33, 'c': 33});
    });

    test('exact split must equal the expense total', () {
      expect(
        () => SplitCalculator.exact(
          amountMinor: 100,
          amounts: {'a': 40, 'b': 59},
        ),
        throwsA(isA<ValidationFailure>()),
      );
    });

    test('percentages use largest remainder deterministically', () {
      final result = SplitCalculator.percentages(
        amountMinor: 10,
        percentageUnits: {'b': 333333, 'c': 333333, 'a': 333334},
      );
      expect(result, {'a': 4, 'b': 3, 'c': 3});
    });

    test('share weights allocate exactly', () {
      final result = SplitCalculator.shares(
        amountMinor: 999,
        shares: {'a': 1, 'b': 2, 'c': 3},
      );
      expect(result, {'a': 167, 'b': 333, 'c': 499});
      expect(result.values.fold<int>(0, (a, b) => a + b), 999);
    });

    test('one participant receives the full amount', () {
      expect(SplitCalculator.equal(amountMinor: 12345, participantIds: ['a']), {
        'a': 12345,
      });
    });

    test('excluded members are absent from the allocation', () {
      final result = SplitCalculator.equal(
        amountMinor: 101,
        participantIds: ['included-b', 'included-a'],
      );
      expect(result, {'included-a': 51, 'included-b': 50});
      expect(result, isNot(contains('excluded')));
    });

    test('rejects zero amounts and empty participants', () {
      expect(
        () => SplitCalculator.equal(amountMinor: 0, participantIds: ['a']),
        throwsA(isA<ValidationFailure>()),
      );
      expect(
        () => SplitCalculator.equal(amountMinor: 10, participantIds: []),
        throwsA(isA<ValidationFailure>()),
      );
      expect(
        () => SplitCalculator.equal(amountMinor: -10, participantIds: ['a']),
        throwsA(isA<ValidationFailure>()),
      );
    });

    test('random valid weighted splits always preserve the total', () {
      final random = Random(7429);
      for (var run = 0; run < 500; run++) {
        final memberCount = 1 + random.nextInt(30);
        final amount = 1 + random.nextInt(1000000000);
        final weights = <String, int>{
          for (var i = 0; i < memberCount; i++)
            'member-${i.toString().padLeft(2, '0')}': 1 + random.nextInt(1000),
        };
        final result = SplitCalculator.proportional(
          amountMinor: amount,
          weights: weights,
        );
        expect(result.values.fold<int>(0, (a, b) => a + b), amount);
        expect(result.values.every((value) => value >= 0), isTrue);
        expect(
          SplitCalculator.proportional(
            amountMinor: amount,
            weights: Map.fromEntries(weights.entries.toList().reversed),
          ),
          result,
        );
      }
    });
  });
}
