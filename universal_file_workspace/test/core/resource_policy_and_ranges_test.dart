import 'package:flutter_test/flutter_test.dart';
import 'package:universal_file_workspace/core/errors/app_failure.dart';
import 'package:universal_file_workspace/core/resource_policy/resource_policy.dart';
import 'package:universal_file_workspace/core/utils/page_range_parser.dart';

void main() {
  group('ResourcePolicy', () {
    const policy = ResourcePolicy(
      minimumFreeBytes: 100,
      editableTextBytes: 10,
      previewTextBytes: 20,
      maxDecodedImagePixels: 100,
    );

    test('estimates decoded RGBA memory', () {
      expect(policy.estimateRgbaBytes(10, 20), 800);
      expect(policy.estimateRgbaBytes(0, 20), 0);
    });

    test('protects minimum free-space margin', () {
      expect(policy.canAllocate(freeBytes: 200, estimatedBytes: 100), isTrue);
      expect(policy.canAllocate(freeBytes: 199, estimatedBytes: 100), isFalse);
      expect(policy.canAllocate(freeBytes: 200, estimatedBytes: -1), isFalse);
    });

    test('applies image pixel limit', () {
      expect(policy.canDecodeImage(10, 10), isTrue);
      expect(policy.canDecodeImage(11, 10), isFalse);
      expect(
        () => policy.requireImageWithinPolicy(11, 10),
        throwsA(isA<AppFailure>()),
      );
    });

    test('assigns text modes at exact boundaries', () {
      expect(policy.textModeFor(10), TextLoadMode.editable);
      expect(policy.textModeFor(11), TextLoadMode.viewOnly);
      expect(policy.textModeFor(20), TextLoadMode.viewOnly);
      expect(policy.textModeFor(21), TextLoadMode.unsupported);
    });
  });

  group('PageRangeParser', () {
    const parser = PageRangeParser();

    test('parses, de-duplicates, and sorts ranges', () {
      expect(parser.parse('5, 1-3, 2, 8-10', pageCount: 10), [
        1,
        2,
        3,
        5,
        8,
        9,
        10,
      ]);
    });

    test('rejects empty input and invalid documents', () {
      expect(() => parser.parse('', pageCount: 5), throwsA(isA<AppFailure>()));
      expect(() => parser.parse('1', pageCount: 0), throwsA(isA<AppFailure>()));
    });

    test('rejects malformed and reversed ranges', () {
      for (final value in ['a', '3-1', '1-2-3', '1,,2', '-2']) {
        expect(
          () => parser.parse(value, pageCount: 5),
          throwsA(isA<AppFailure>()),
          reason: value,
        );
      }
    });

    test('rejects pages outside the document', () {
      expect(
        () => parser.parse('0,2', pageCount: 5),
        throwsA(
          isA<AppFailure>().having(
            (failure) => failure.code,
            'code',
            FailureCode.invalidConfiguration,
          ),
        ),
      );
      expect(() => parser.parse('6', pageCount: 5), throwsA(isA<AppFailure>()));
    });
  });
}
