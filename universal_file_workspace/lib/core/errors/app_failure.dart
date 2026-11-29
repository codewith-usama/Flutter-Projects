enum FailureCode {
  permissionRevoked,
  fileNotFound,
  unsupportedFormat,
  malformedFile,
  encryptedPdfUnsupported,
  invalidConfiguration,
  insufficientStorage,
  fileTooLarge,
  decodeFailure,
  encodeFailure,
  pdfEngineFailure,
  destinationWriteFailure,
  operationCancelled,
  resourceLimitExceeded,
  platformFailure,
  unknown,
}

final class AppFailure implements Exception {
  const AppFailure(this.code, this.message, {this.cause});

  final FailureCode code;
  final String message;
  final Object? cause;

  @override
  String toString() => 'AppFailure(${code.name}): $message';
}

AppFailure mapFailure(
  Object error, {
  String fallback = 'The operation failed.',
}) {
  if (error is AppFailure) return error;
  return AppFailure(FailureCode.unknown, fallback, cause: error);
}
