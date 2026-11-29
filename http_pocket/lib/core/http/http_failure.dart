enum HttpFailureKind {
  invalidUrl,
  cleartextBlocked,
  dns,
  connectionRefused,
  timeout,
  tls,
  redirect,
  cancelled,
  unsupportedEncoding,
  invalidRequest,
  network,
  unknown,
}

class HttpFailure implements Exception {
  const HttpFailure(this.kind, this.message, {this.recovery});

  final HttpFailureKind kind;
  final String message;
  final String? recovery;

  @override
  String toString() => message;
}
