import 'package:intl/intl.dart';
import 'package:split_mate/core/domain/money.dart';

abstract final class MoneyFormatter {
  static String format(
    int minorUnits,
    String currencyCode, {
    String? locale,
    bool includeCode = true,
  }) {
    final metadata = CurrencyCatalog.metadata(currencyCode);
    final factor = _powerOfTen(metadata.minorDigits);
    final absolute = minorUnits.abs();
    final whole = absolute ~/ factor;
    final fraction = absolute.remainder(factor);
    final number = NumberFormat.decimalPattern(locale).format(whole);
    final fractionText = metadata.minorDigits == 0
        ? ''
        : '.${fraction.toString().padLeft(metadata.minorDigits, '0')}';
    final sign = minorUnits < 0 ? '−' : '';
    final prefix = includeCode ? '$currencyCode ' : '${metadata.symbol} ';
    return '$sign$prefix$number$fractionText';
  }

  static String inputValue(int minorUnits, String currencyCode) {
    final digits = CurrencyCatalog.metadata(currencyCode).minorDigits;
    final factor = _powerOfTen(digits);
    if (digits == 0) return minorUnits.toString();
    return '${minorUnits ~/ factor}.${minorUnits.remainder(factor).toString().padLeft(digits, '0')}';
  }

  static int _powerOfTen(int exponent) {
    var result = 1;
    for (var i = 0; i < exponent; i++) {
      result *= 10;
    }
    return result;
  }
}
