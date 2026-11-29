import 'package:split_mate/core/domain/domain_failure.dart';

abstract final class CurrencyPolicy {
  static void requireGroupCurrency({
    required String groupCurrency,
    required String expenseCurrency,
  }) {
    if (groupCurrency != expenseCurrency) {
      throw CurrencyMismatchFailure(
        'This group uses $groupCurrency. Currency conversion is not supported.',
      );
    }
  }
}
