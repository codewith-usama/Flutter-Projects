import 'dart:async';

import '../../core/errors/app_failure.dart';

final class CancellationToken {
  final Completer<void> _cancelled = Completer<void>();
  final Set<void Function()> _listeners = {};

  bool get isCancelled => _cancelled.isCompleted;
  Future<void> get whenCancelled => _cancelled.future;

  void cancel() {
    if (_cancelled.isCompleted) return;
    _cancelled.complete();
    final listeners = _listeners.toList(growable: false);
    _listeners.clear();
    for (final listener in listeners) {
      try {
        listener();
      } on Object {
        // Cancellation must still reach the remaining listeners. Individual
        // operations own any asynchronous cleanup/reporting failure.
      }
    }
  }

  void Function() addCancelListener(void Function() listener) {
    if (isCancelled) {
      listener();
      return () {};
    }
    _listeners.add(listener);
    return () => _listeners.remove(listener);
  }

  void throwIfCancelled() {
    if (isCancelled) {
      throw const AppFailure(
        FailureCode.operationCancelled,
        'The operation was cancelled.',
      );
    }
  }
}
