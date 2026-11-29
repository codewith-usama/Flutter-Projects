sealed class DomainFailure implements Exception {
  const DomainFailure(this.message);

  final String message;

  @override
  String toString() => message;
}

final class ValidationFailure extends DomainFailure {
  const ValidationFailure(super.message);
}

final class CurrencyMismatchFailure extends DomainFailure {
  const CurrencyMismatchFailure(super.message);
}

final class NotFoundFailure extends DomainFailure {
  const NotFoundFailure(super.message);
}
