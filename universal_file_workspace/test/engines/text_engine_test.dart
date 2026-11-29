import 'dart:convert';
import 'dart:io';
import 'dart:typed_data';

import 'package:flutter_test/flutter_test.dart';
import 'package:universal_file_workspace/core/errors/app_failure.dart';
import 'package:universal_file_workspace/engines/text/text_engine.dart';
import 'package:universal_file_workspace/processing/application/cancellation.dart';

import '../support/test_files.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  const codec = TextCodecService();

  group('TextCodecService', () {
    test('decodes strict UTF-8', () {
      final value = codec.decode(Uint8List.fromList(utf8.encode('café')));
      expect(value.text, 'café');
      expect(value.encoding, TextEncodingKind.utf8);
    });

    test('round-trips UTF-8 BOM', () {
      final encoded = codec.encode('hello', TextEncodingKind.utf8Bom);
      expect(encoded.take(3), [0xef, 0xbb, 0xbf]);
      final decoded = codec.decode(encoded);
      expect(decoded.text, 'hello');
      expect(decoded.encoding, TextEncodingKind.utf8Bom);
    });

    test('round-trips both UTF-16 byte orders', () {
      for (final encoding in [
        TextEncodingKind.utf16LittleEndian,
        TextEncodingKind.utf16BigEndian,
      ]) {
        final decoded = codec.decode(codec.encode('AΩ', encoding));
        expect(decoded.text, 'AΩ');
        expect(decoded.encoding, encoding);
      }
    });

    test('rejects malformed UTF-8 instead of replacing bytes', () {
      expect(
        () => codec.decode(Uint8List.fromList([0xc3, 0x28])),
        throwsA(
          isA<AppFailure>().having(
            (failure) => failure.code,
            'code',
            FailureCode.unsupportedFormat,
          ),
        ),
      );
    });

    test('rejects incomplete UTF-16 code units', () {
      expect(
        () => codec.decode(Uint8List.fromList([0xff, 0xfe, 0x41])),
        throwsA(isA<AppFailure>()),
      );
    });
  });

  group('TextAnalysis', () {
    const analysis = TextAnalysis();

    test('counts empty and multiline Unicode text', () {
      expect(analysis.count('').lines, 0);
      final counts = analysis.count('one two\n😀 three');
      expect(counts.lines, 2);
      expect(counts.words, 4);
      expect(counts.characters, 15);
    });

    test('finds non-overlapping matches with optional case sensitivity', () {
      expect(analysis.find('Alpha alpha ALPHA', 'alpha'), [0, 6, 12]);
      expect(analysis.find('Alpha alpha', 'alpha', caseSensitive: true), [6]);
      expect(analysis.find('abc', ''), isEmpty);
    });
  });

  group('TextEngine', () {
    late Directory directory;
    const engine = TextEngine();

    setUp(() async => directory = await freshTemp('text'));
    tearDown(() async => directory.delete(recursive: true));

    test(
      'merges in selected order with exact separator and progress',
      () async {
        final a = File('${directory.path}/a.txt')..writeAsStringSync('first');
        final b = File('${directory.path}/b.txt')..writeAsStringSync('second');
        final progress = <int?>[];
        final output = '${directory.path}/merged.txt';
        await engine.merge(
          inputPaths: [b.path, a.path],
          outputPath: output,
          separator: '\n---\n',
          cancellationToken: CancellationToken(),
          onProgress: (value) => progress.add(value.completedUnits),
        );
        expect(File(output).readAsStringSync(), 'second\n---\nfirst');
        expect(progress, [1, 2]);
      },
    );

    test('merge validates count and separator length', () async {
      await expectLater(
        engine.merge(
          inputPaths: const [],
          outputPath: '${directory.path}/x',
          separator: '',
          cancellationToken: CancellationToken(),
          onProgress: (_) {},
        ),
        throwsA(isA<AppFailure>()),
      );
    });

    test('creates a non-empty PDF for supported Unicode scripts', () async {
      final output = '${directory.path}/text.pdf';
      await engine.toPdf(
        text: 'Local résumé · Ελληνικά · Кириллица',
        outputPath: output,
        config: const TextToPdfConfig(title: 'Notes'),
        cancellationToken: CancellationToken(),
        onProgress: (_) {},
      );
      final bytes = File(output).readAsBytesSync();
      expect(bytes, isNotEmpty);
      expect(ascii.decode(bytes.take(4).toList()), '%PDF');
    });

    test('rejects text the built-in PDF font cannot preserve', () async {
      await expectLater(
        engine.toPdf(
          text: 'مرحبا',
          outputPath: '${directory.path}/unsupported.pdf',
          config: const TextToPdfConfig(),
          cancellationToken: CancellationToken(),
          onProgress: (_) {},
        ),
        throwsA(
          isA<AppFailure>().having(
            (failure) => failure.code,
            'code',
            FailureCode.unsupportedFormat,
          ),
        ),
      );
    });
  });
}
