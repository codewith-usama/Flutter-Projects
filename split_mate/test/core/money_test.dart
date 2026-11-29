import 'package:flutter_test/flutter_test.dart';
import 'package:split_mate/core/domain/domain_failure.dart';
import 'package:split_mate/core/domain/money.dart';
import 'package:split_mate/core/presentation/money_formatter.dart';

void main() {
  group('MoneyParser', () {
    test('converts decimal input to integer minor units', () {
      expect(MoneyParser.parseMinorUnits('1,234.5', 'PKR'), 123450);
      expect(MoneyParser.parseMinorUnits('250', 'JPY'), 250);
    });

    test('rejects floating-point precision beyond the currency', () {
      expect(
        () => MoneyParser.parseMinorUnits('1.001', 'USD'),
        throwsA(isA<ValidationFailure>()),
      );
    });

    test('enforces the supported large-integer boundary', () {
      expect(
        MoneyParser.parseMinorUnits('90000000000000', 'USD'),
        Money.maxMinorUnits,
      );
      expect(
        () => MoneyParser.parseMinorUnits('90000000000000.01', 'USD'),
        throwsA(isA<ValidationFailure>()),
      );
    });

    test('parses percentages exactly without double', () {
      expect(MoneyParser.parsePercentageUnits('33.3333'), 333333);
      expect(MoneyParser.parsePercentageUnits('100'), 1000000);
      expect(
        () => MoneyParser.parsePercentageUnits('10.12345'),
        throwsA(isA<ValidationFailure>()),
      );
    });
  });

  group('Money', () {
    test('requires matching currencies', () {
      const pkr = Money(minorUnits: 100, currencyCode: 'PKR');
      const usd = Money(minorUnits: 100, currencyCode: 'USD');
      expect(() => pkr + usd, throwsA(isA<CurrencyMismatchFailure>()));
    });

    test('adds exact minor units', () {
      const first = Money(minorUnits: 101, currencyCode: 'PKR');
      const second = Money(minorUnits: 99, currencyCode: 'PKR');
      expect((first + second).minorUnits, 200);
    });

    test('rejects arithmetic beyond the supported boundary', () {
      const maximum = Money(
        minorUnits: Money.maxMinorUnits,
        currencyCode: 'PKR',
      );
      const one = Money(minorUnits: 1, currencyCode: 'PKR');
      expect(() => maximum + one, throwsA(isA<ValidationFailure>()));
    });
  });

  test('formatting is locale-aware but arithmetic remains unchanged', () {
    expect(
      MoneyFormatter.format(123456, 'USD', locale: 'en_US'),
      'USD 1,234.56',
    );
    expect(
      MoneyFormatter.format(123456, 'USD', locale: 'de_DE'),
      'USD 1.234.56',
    );
    expect(MoneyFormatter.inputValue(123456, 'USD'), '1234.56');
  });
}
