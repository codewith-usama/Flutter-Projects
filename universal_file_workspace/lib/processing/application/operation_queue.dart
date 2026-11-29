import 'dart:async';
import 'dart:collection';

final class OperationQueue {
  OperationQueue({this.maxConcurrent = 1}) : assert(maxConcurrent > 0);

  final int maxConcurrent;
  final Queue<_QueuedTask<Object?>> _pending = Queue();
  int _running = 0;

  int get runningCount => _running;
  int get queuedCount => _pending.length;

  Future<T> schedule<T>(Future<T> Function() task) {
    final completer = Completer<T>();
    _pending.add(
      _QueuedTask<Object?>(() async => task(), completer as Completer<Object?>),
    );
    _drain();
    return completer.future;
  }

  void _drain() {
    while (_running < maxConcurrent && _pending.isNotEmpty) {
      final queued = _pending.removeFirst();
      _running++;
      Future<void>(() async {
        try {
          queued.completer.complete(await queued.task());
        } catch (error, stackTrace) {
          queued.completer.completeError(error, stackTrace);
        } finally {
          _running--;
          _drain();
        }
      });
    }
  }
}

final class _QueuedTask<T> {
  const _QueuedTask(this.task, this.completer);

  final Future<T> Function() task;
  final Completer<T> completer;
}
