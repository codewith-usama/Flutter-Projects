import 'package:_20q/engine/entropy_calculator.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  const calculator = EntropyCalculator();

  test('uniform distribution has expected entropy', () {
    expect(calculator.calculateEntropy([0.25, 0.25, 0.25, 0.25]), 2);
  });

  test('certain distribution has zero entropy', () {
    expect(calculator.calculateEntropy([1, 0, 0]), 0);
  });

  test('empty and invalid values are safe', () {
    expect(calculator.calculateEntropy([]), 0);
    expect(calculator.calculateEntropy([0, -1, double.nan]), 0);
  });
}
