import 'dart:async';

import 'package:flutter_test/flutter_test.dart';
import 'package:universal_file_workspace/core/errors/app_failure.dart';
import 'package:universal_file_workspace/core/logging/app_logger.dart';
import 'package:universal_file_workspace/core/resource_policy/resource_policy.dart';
import 'package:universal_file_workspace/file_core/domain/file_models.dart';
import 'package:universal_file_workspace/processing/application/cancellation.dart';
import 'package:universal_file_workspace/processing/application/operation_engine.dart';
import 'package:universal_file_workspace/processing/application/operation_queue.dart';
import 'package:universal_file_workspace/processing/domain/operation_models.dart';

void main() {
  group('OperationEngine', () {
    late _TempLifecycle temp;
    late CancellationToken token;
    late List<OperationProgress> progress;
    late OperationContext context;
    const engine = OperationEngine(_Logger());

    setUp(() {
      temp = _TempLifecycle();
      token = CancellationToken();
      progress = [];
      context = OperationContext(
        operationId: 'operation-1',
        cancellationToken: token,
        tempLifecycle: temp,
        progressSink: progress.add,
        resourcePolicy: const ResourcePolicy(),
      );
    });

    test('runs validation, estimate, execute, and preserves outputs', () async {
      final operation = _Operation(
        estimateValue: const OperationEstimate(units: 2),
        execution: const OperationExecution(
          outputs: [
            OutputArtifact(
              id: 'out',
              path: '/managed/result.pdf',
              displayName: 'result.pdf',
              mimeType: 'application/pdf',
              kind: DetectedFileKind.pdf,
            ),
          ],
        ),
      );
      final result = await engine.run(operation, context);
      expect(result.status, OperationStatus.success);
      expect(operation.calls, ['validate', 'estimate', 'execute']);
      expect(progress.first.stage, 'prepare');
      expect(temp.preserved, {'/managed/result.pdf'});
      expect(temp.cleaned, isTrue);
    });

    test('reports partial success and warnings', () async {
      final result = await engine.run(
        _Operation(
          execution: const OperationExecution(
            outputs: [],
            warnings: ['one input failed'],
            partial: true,
          ),
        ),
        context,
      );
      expect(result.status, OperationStatus.partialSuccess);
      expect(result.warnings, ['one input failed']);
      expect(temp.cleaned, isTrue);
    });

    test('maps typed failure and always cleans up', () async {
      final result = await engine.run(
        _Operation(
          error: const AppFailure(
            FailureCode.decodeFailure,
            'malformed fixture',
          ),
        ),
        context,
      );
      expect(result.status, OperationStatus.failure);
      expect(result.failure?.code, FailureCode.decodeFailure);
      expect(temp.cleaned, isTrue);
      expect(temp.preserved, isEmpty);
    });

    test('cancellation before work never reports success', () async {
      token.cancel();
      final operation = _Operation();
      final result = await engine.run(operation, context);
      expect(result.status, OperationStatus.cancelled);
      expect(operation.calls, isEmpty);
      expect(temp.cleaned, isTrue);
    });

    test('cancellation during execute discards outputs', () async {
      final result = await engine.run(
        _Operation(
          beforeReturn: token.cancel,
          execution: const OperationExecution(
            outputs: [
              OutputArtifact(
                id: 'out',
                path: '/managed/late.pdf',
                displayName: 'late.pdf',
                mimeType: 'application/pdf',
                kind: DetectedFileKind.pdf,
              ),
            ],
          ),
        ),
        context,
      );
      expect(result.status, OperationStatus.cancelled);
      expect(temp.preserved, isEmpty);
    });

    test('maps unknown exceptions without exposing their content', () async {
      final result = await engine.run(
        _Operation(error: StateError('secret path /private/user.txt')),
        context,
      );
      expect(result.status, OperationStatus.failure);
      expect(result.failure?.code, FailureCode.unknown);
      expect(result.failure?.message, isNot(contains('/private')));
    });
  });

  group('OperationQueue', () {
    test('runs heavy operations conservatively in FIFO order', () async {
      final queue = OperationQueue();
      final firstGate = Completer<void>();
      final order = <String>[];
      final first = queue.schedule(() async {
        order.add('first-start');
        await firstGate.future;
        order.add('first-end');
        return 1;
      });
      final second = queue.schedule(() async {
        order.add('second');
        return 2;
      });
      await Future<void>.delayed(Duration.zero);
      expect(queue.runningCount, 1);
      expect(queue.queuedCount, 1);
      expect(order, ['first-start']);
      firstGate.complete();
      expect(await first, 1);
      expect(await second, 2);
      expect(order, ['first-start', 'first-end', 'second']);
    });

    test('continues draining after a task fails', () async {
      final queue = OperationQueue();
      final failure = queue.schedule<void>(() => throw StateError('expected'));
      final next = queue.schedule(() async => 42);
      await expectLater(failure, throwsStateError);
      expect(await next, 42);
    });
  });

  group('OperationProgress', () {
    test(
      'clamps determinate fraction and preserves indeterminate progress',
      () {
        expect(
          const OperationProgress(
            stage: 'x',
            message: 'x',
            completedUnits: 20,
            totalUnits: 10,
          ).fraction,
          1,
        );
        expect(
          const OperationProgress(stage: 'x', message: 'x').fraction,
          isNull,
        );
      },
    );
  });
}

final class _Operation implements FileOperation {
  _Operation({
    this.execution = const OperationExecution(outputs: []),
    this.estimateValue = const OperationEstimate(),
    this.error,
    this.beforeReturn,
  });

  final OperationExecution execution;
  final OperationEstimate estimateValue;
  final Object? error;
  final void Function()? beforeReturn;
  final List<String> calls = [];

  @override
  OperationKind get kind => OperationKind.export;

  @override
  Future<void> validate() async => calls.add('validate');

  @override
  Future<OperationEstimate> estimate() async {
    calls.add('estimate');
    return estimateValue;
  }

  @override
  Future<OperationExecution> execute(OperationContext context) async {
    calls.add('execute');
    if (error != null) throw error!;
    beforeReturn?.call();
    return execution;
  }
}

final class _TempLifecycle implements TempLifecycle {
  bool cleaned = false;
  Set<String> preserved = {};

  @override
  Future<void> cleanupOperation(
    String operationId, {
    Set<String> preserve = const {},
  }) async {
    cleaned = true;
    preserved = preserve;
  }

  @override
  Future<String> createOperationDirectory(String operationId) async =>
      '/tmp/$operationId';
}

final class _Logger implements AppLogger {
  const _Logger();

  @override
  void debug(String event, {Map<String, Object?> fields = const {}}) {}

  @override
  void warning(
    String event, {
    Object? error,
    Map<String, Object?> fields = const {},
  }) {}
}
