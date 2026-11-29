import 'package:flutter_test/flutter_test.dart';
import 'package:universal_file_workspace/core/errors/app_failure.dart';
import 'package:universal_file_workspace/core/resource_policy/resource_policy.dart';
import 'package:universal_file_workspace/file_core/application/output_naming_service.dart';
import 'package:universal_file_workspace/processing/application/cancellation.dart';
import 'package:universal_file_workspace/processing/application/temp_file_manager.dart';

void main() {
  group('CancellationToken listeners', () {
    test('fires listeners once and ignores repeated cancellation', () {
      final token = CancellationToken();
      var calls = 0;
      token.addCancelListener(() => calls++);
      token.cancel();
      token.cancel();
      expect(calls, 1);
      expect(token.isCancelled, isTrue);
    });

    test(
      'removed listener is not called and one failure does not stop next',
      () {
        final token = CancellationToken();
        var calls = 0;
        final remove = token.addCancelListener(() => calls += 100);
        remove();
        token.addCancelListener(() => throw StateError('expected'));
        token.addCancelListener(() => calls++);
        token.cancel();
        expect(calls, 1);
      },
    );

    test('late listener is called immediately', () {
      final token = CancellationToken()..cancel();
      var called = false;
      token.addCancelListener(() => called = true);
      expect(called, isTrue);
    });
  });

  group('TempFileManager storage reserve', () {
    test('rejects work that would cross the free-space reserve', () async {
      final manager = TempFileManager(
        const ResourcePolicy(minimumFreeBytes: 128 * 1024 * 1024),
        const OutputNamingService(),
        () async => 200 * 1024 * 1024,
      );
      await expectLater(
        manager.ensureCapacity(estimatedBytes: 100 * 1024 * 1024),
        throwsA(
          isA<AppFailure>().having(
            (failure) => failure.code,
            'code',
            FailureCode.insufficientStorage,
          ),
        ),
      );
    });

    test(
      'continues when platform capacity is unavailable or sufficient',
      () async {
        final unavailable = TempFileManager(
          const ResourcePolicy(),
          const OutputNamingService(),
          () async => null,
        );
        final sufficient = TempFileManager(
          const ResourcePolicy(),
          const OutputNamingService(),
          () async => 512 * 1024 * 1024,
        );
        await unavailable.ensureCapacity(estimatedBytes: 400 * 1024 * 1024);
        await sufficient.ensureCapacity(estimatedBytes: 128 * 1024 * 1024);
      },
    );
  });
}
