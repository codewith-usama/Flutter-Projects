import 'package:split_mate/core/domain/domain_failure.dart';

final class CurrencyMetadata {
  const CurrencyMetadata({
    required this.code,
    required this.symbol,
    required this.minorDigits,
  });

  final String code;
  final String symbol;
  final int minorDigits;
}

abstract final class CurrencyCatalog {
  static const supported = <CurrencyMetadata>[
    CurrencyMetadata(code: 'PKR', symbol: 'Rs', minorDigits: 2),
    CurrencyMetadata(code: 'USD', symbol: r'$', minorDigits: 2),
    CurrencyMetadata(code: 'EUR', symbol: '€', minorDigits: 2),
    CurrencyMetadata(code: 'GBP', symbol: '£', minorDigits: 2),
    CurrencyMetadata(code: 'INR', symbol: '₹', minorDigits: 2),
    CurrencyMetadata(code: 'AED', symbol: 'AED', minorDigits: 2),
    CurrencyMetadata(code: 'JPY', symbol: '¥', minorDigits: 0),
  ];

  static CurrencyMetadata metadata(String code) => supported.firstWhere(
    (currency) => currency.code == code,
    orElse: () => CurrencyMetadata(
      code: code.toUpperCase(),
      symbol: code.toUpperCase(),
      minorDigits: 2,
    ),
  );
}

final class Money implements Comparable<Money> {
  const Money({required this.minorUnits, required this.currencyCode});

  static const int maxMinorUnits = 9000000000000000;

  final int minorUnits;
  final String currencyCode;

  Money operator +(Money other) {
    _requireSameCurrency(other);
    return Money(
      minorUnits: _checked(minorUnits + other.minorUnits),
      currencyCode: currencyCode,
    );
  }

  Money operator -(Money other) {
    _requireSameCurrency(other);
    return Money(
      minorUnits: _checked(minorUnits - other.minorUnits),
      currencyCode: currencyCode,
    );
  }

  Money operator -() =>
      Money(minorUnits: _checked(-minorUnits), currencyCode: currencyCode);

  void _requireSameCurrency(Money other) {
    if (currencyCode != other.currencyCode) {
      throw CurrencyMismatchFailure(
        'Cannot combine $currencyCode and ${other.currencyCode}.',
      );
    }
  }

  static int _checked(int value) {
    if (value.abs() > maxMinorUnits) {
      throw const ValidationFailure('Amount exceeds the supported range.');
    }
    return value;
  }

  @override
  int compareTo(Money other) {
    _requireSameCurrency(other);
    return minorUnits.compareTo(other.minorUnits);
  }

  @override
  bool operator ==(Object other) =>
      other is Money &&
      other.minorUnits == minorUnits &&
      other.currencyCode == currencyCode;

  @override
  int get hashCode => Object.hash(minorUnits, currencyCode);

  @override
  String toString() => '$currencyCode $minorUnits';
}

abstract final class MoneyParser {
  static int parseMinorUnits(
    String input,
    String currencyCode, {
    bool allowZero = false,
  }) {
    final metadata = CurrencyCatalog.metadata(currencyCode);
    final normalized = input.trim().replaceAll(',', '');
    if (!RegExp(r'^\d+(?:\.\d+)?$').hasMatch(normalized)) {
      throw const ValidationFailure('Enter a valid positive amount.');
    }
    final parts = normalized.split('.');
    if (parts.length == 2 && parts[1].length > metadata.minorDigits) {
      throw ValidationFailure(
        '$currencyCode supports ${metadata.minorDigits} decimal places.',
      );
    }
    final whole = int.parse(parts[0]);
    final fraction = metadata.minorDigits == 0
        ? 0
        : int.parse(
            (parts.length == 2 ? parts[1] : '').padRight(
              metadata.minorDigits,
              '0',
            ),
          );
    final factor = _powerOfTen(metadata.minorDigits);
    final value = whole * factor + fraction;
    if (value < 0 ||
        (!allowZero && value == 0) ||
        value > Money.maxMinorUnits) {
      throw ValidationFailure(
        allowZero
            ? 'Amount must be zero or greater.'
            : 'Amount must be greater than zero.',
      );
    }
    return value;
  }

  /// Parses a percentage without floating point. 100% equals 1,000,000 units.
  static int parsePercentageUnits(String input) {
    final normalized = input.trim();
    if (!RegExp(r'^\d+(?:\.\d{0,4})?$').hasMatch(normalized)) {
      throw const ValidationFailure(
        'Enter a percentage with up to 4 decimal places.',
      );
    }
    final parts = normalized.split('.');
    final whole = int.parse(parts[0]);
    final fraction = int.parse(
      (parts.length == 2 ? parts[1] : '').padRight(4, '0'),
    );
    final value = whole * 10000 + fraction;
    if (value < 0 || value > 1000000) {
      throw const ValidationFailure('Percentage must be between 0 and 100.');
    }
    return value;
  }

  static int _powerOfTen(int exponent) {
    var result = 1;
    for (var i = 0; i < exponent; i++) {
      result *= 10;
    }
    return result;
  }
}
