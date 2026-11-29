import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:pdfrx/pdfrx.dart';
import 'package:universal_file_workspace/core/errors/app_failure.dart';
import 'package:universal_file_workspace/core/resource_policy/resource_policy.dart';
import 'package:universal_file_workspace/engines/pdf/pdf_engine.dart';
import 'package:universal_file_workspace/processing/application/cancellation.dart';

import '../support/test_files.dart';
import '../support/pdfrx_test_support.dart';

void main() {
  setUpAll(initializePdfrxForTests);
  tearDownAll(PdfrxEntryFunctions.instance.stopBackgroundWorker);
  const engine = PdfEngine(ResourcePolicy());
  late Directory directory;

  setUp(() async => directory = await freshTemp('pdf'));
  tearDown(() async => directory.delete(recursive: true));

  test('inspects valid multipage PDF', () async {
    final info = await engine.inspect('test/fixtures/multipage.pdf');
    expect(info.pageCount, 3);
    expect(info.encrypted, isFalse);
  });

  test('maps corrupt input to malformed-file failure', () async {
    await expectLater(
      engine.inspect('test/fixtures/corrupt.pdf'),
      throwsA(
        isA<AppFailure>().having(
          (failure) => failure.code,
          'code',
          FailureCode.malformedFile,
        ),
      ),
    );
  });

  test('merge preserves selected document and page order', () async {
    final output = '${directory.path}/merged.pdf';
    await engine.merge(
      inputPaths: const [
        'test/fixtures/multipage.pdf',
        'test/fixtures/tiny.pdf',
      ],
      outputPath: output,
      cancellationToken: CancellationToken(),
      onProgress: (_) {},
    );
    final document = await PdfDocument.openFile(output);
    try {
      expect(document.pages, hasLength(4));
      expect(
        (await document.pages.first.loadStructuredText()).fullText,
        contains('Multipage page 1'),
      );
      expect(
        (await document.pages.last.loadStructuredText()).fullText,
        contains('Tiny page 1'),
      );
    } finally {
      await document.dispose();
    }
  });

  test(
    'extract preserves requested page order and rejects empty selection',
    () async {
      final output = '${directory.path}/extracted.pdf';
      await engine.extract(
        inputPath: 'test/fixtures/multipage.pdf',
        pages: const [3, 1],
        outputPath: output,
        cancellationToken: CancellationToken(),
        onProgress: (_) {},
      );
      final document = await PdfDocument.openFile(output);
      try {
        expect(document.pages, hasLength(2));
        expect(
          (await document.pages.first.loadStructuredText()).fullText,
          contains('Multipage page 3'),
        );
      } finally {
        await document.dispose();
      }
      await expectLater(
        engine.extract(
          inputPath: 'test/fixtures/multipage.pdf',
          pages: const [],
          outputPath: '${directory.path}/empty.pdf',
          cancellationToken: CancellationToken(),
          onProgress: (_) {},
        ),
        throwsA(isA<AppFailure>()),
      );
    },
  );

  test('reorder requires every page exactly once', () async {
    final output = '${directory.path}/reordered.pdf';
    await engine.reorder(
      inputPath: 'test/fixtures/multipage.pdf',
      pageOrder: const [3, 2, 1],
      outputPath: output,
      cancellationToken: CancellationToken(),
      onProgress: (_) {},
    );
    final document = await PdfDocument.openFile(output);
    try {
      expect(
        (await document.pages.first.loadStructuredText()).fullText,
        contains('Multipage page 3'),
      );
    } finally {
      await document.dispose();
    }
    await expectLater(
      engine.reorder(
        inputPath: 'test/fixtures/multipage.pdf',
        pageOrder: const [1, 1, 2],
        outputPath: '${directory.path}/invalid.pdf',
        cancellationToken: CancellationToken(),
        onProgress: (_) {},
      ),
      throwsA(isA<AppFailure>()),
    );
  });

  test('rotates selected pages without rasterizing the document', () async {
    final output = '${directory.path}/rotated.pdf';
    await engine.rotate(
      inputPath: 'test/fixtures/multipage.pdf',
      pageRotations: const {2: 90},
      outputPath: output,
      cancellationToken: CancellationToken(),
      onProgress: (_) {},
    );
    expect((await engine.inspect(output)).pageCount, 3);
  });

  test(
    'renders selected pages sequentially with deterministic names',
    () async {
      final progress = <int?>[];
      final outputs = await engine.renderPages(
        inputPath: 'test/fixtures/multipage.pdf',
        pages: const [1, 3],
        outputDirectory: directory.path,
        format: PdfImageOutputFormat.png,
        scale: 1,
        jpegQuality: 85,
        cancellationToken: CancellationToken(),
        onProgress: (value) => progress.add(value.completedUnits),
      );
      expect(outputs, hasLength(2));
      expect(outputs.map((value) => value.pageNumber), [1, 3]);
      expect(outputs.every((value) => File(value.path).existsSync()), isTrue);
      expect(progress, [1, 2]);
    },
  );

  test('validates render settings before opening the PDF', () async {
    await expectLater(
      engine.renderPages(
        inputPath: 'test/fixtures/multipage.pdf',
        pages: const [],
        outputDirectory: directory.path,
        format: PdfImageOutputFormat.jpeg,
        scale: 4,
        jpegQuality: 85,
        cancellationToken: CancellationToken(),
        onProgress: (_) {},
      ),
      throwsA(isA<AppFailure>()),
    );
  });
}
