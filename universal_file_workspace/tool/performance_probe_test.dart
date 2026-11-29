import 'dart:async';
import 'dart:io';

import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:image/image.dart' as img;
import 'package:pdf/pdf.dart';
import 'package:pdf/widgets.dart' as pw;
import 'package:pdfrx/pdfrx.dart';
import 'package:universal_file_workspace/core/errors/app_failure.dart';
import 'package:universal_file_workspace/core/resource_policy/resource_policy.dart';
import 'package:universal_file_workspace/engines/image/image_engine.dart';
import 'package:universal_file_workspace/engines/pdf/pdf_engine.dart';
import 'package:universal_file_workspace/engines/text/text_engine.dart';
import 'package:universal_file_workspace/file_core/domain/file_models.dart';
import 'package:universal_file_workspace/persistence/database/app_database.dart';
import 'package:universal_file_workspace/persistence/repositories/recent_files_repository.dart';
import 'package:universal_file_workspace/processing/application/cancellation.dart';

import '../test/support/pdfrx_test_support.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  setUpAll(initializePdfrxForTests);
  tearDownAll(PdfrxEntryFunctions.instance.stopBackgroundWorker);

  test(
    'Phase 1 representative workload probe',
    () async {
      final directory = await Directory.systemTemp.createTemp(
        'fileworkbench_perf_',
      );
      addTearDown(() => directory.delete(recursive: true));
      const imageEngine = ImageEngine(ResourcePolicy());
      const pdfEngine = PdfEngine(ResourcePolicy());
      const textEngine = TextEngine();

      final largeImagePath = '${directory.path}/large-20mp.jpg';
      final large = img.Image(width: 5120, height: 3840, numChannels: 3);
      img.fill(large, color: img.ColorRgb8(56, 108, 176));
      await File(
        largeImagePath,
      ).writeAsBytes(img.encodeJpg(large, quality: 88));
      final largePngPath = '${directory.path}/large-20mp.png';
      await File(largePngPath).writeAsBytes(img.encodePng(large, level: 6));

      final largeOutput = '${directory.path}/large-output.webp';
      await _measure('large-image-20mp', largeOutput, () async {
        await imageEngine.transform(
          inputPath: largeImagePath,
          outputPath: largeOutput,
          config: const ImageTransformConfig(
            outputFormat: ImageOutputFormat.webp,
            scalePercent: 50,
            quality: 82,
          ),
          cancellationToken: CancellationToken(),
          onProgress: (_) {},
        );
      });

      final largePngOutput = '${directory.path}/large-png-output.jpg';
      await _measure('large-png-20mp-to-jpeg', largePngOutput, () async {
        await imageEngine.transform(
          inputPath: largePngPath,
          outputPath: largePngOutput,
          config: const ImageTransformConfig(
            outputFormat: ImageOutputFormat.jpeg,
            scalePercent: 50,
            quality: 82,
          ),
          cancellationToken: CancellationToken(),
          onProgress: (_) {},
        );
      });

      final batchSource = '${directory.path}/batch-source.jpg';
      final batchImage = img.Image(width: 1600, height: 1200, numChannels: 3);
      img.fill(batchImage, color: img.ColorRgb8(190, 116, 52));
      await File(
        batchSource,
      ).writeAsBytes(img.encodeJpg(batchImage, quality: 86));
      final batchPdf = '${directory.path}/batch-15.pdf';
      await _measure('images-to-pdf-15', batchPdf, () async {
        await imageEngine.imagesToPdf(
          inputPaths: List.filled(15, batchSource),
          outputPath: batchPdf,
          config: const ImagesToPdfConfig(),
          cancellationToken: CancellationToken(),
          onProgress: (_) {},
        );
      });
      expect((await pdfEngine.inspect(batchPdf)).pageCount, 15);

      final hundredPagePdf = '${directory.path}/hundred-pages.pdf';
      await _measure('create-100-page-pdf', hundredPagePdf, () async {
        final document = pw.Document();
        for (var page = 1; page <= 100; page++) {
          document.addPage(
            pw.Page(
              pageFormat: PdfPageFormat.a4,
              build: (_) => pw.Center(child: pw.Text('Page $page')),
            ),
          );
        }
        await File(hundredPagePdf).writeAsBytes(await document.save());
      });
      await _measure('inspect-100-page-pdf', null, () async {
        expect((await pdfEngine.inspect(hundredPagePdf)).pageCount, 100);
      });

      final mergedPdf = '${directory.path}/merged-three.pdf';
      await _measure('merge-three-pdfs', mergedPdf, () async {
        await pdfEngine.merge(
          inputPaths: const [
            'test/fixtures/tiny.pdf',
            'test/fixtures/multipage.pdf',
            'test/fixtures/tiny.pdf',
          ],
          outputPath: mergedPdf,
          cancellationToken: CancellationToken(),
          onProgress: (_) {},
        );
      });
      expect((await pdfEngine.inspect(mergedPdf)).pageCount, 5);

      final renderDirectory = '${directory.path}/rendered';
      await _measure('render-10-of-100-pages', renderDirectory, () async {
        final outputs = await pdfEngine.renderPages(
          inputPath: hundredPagePdf,
          pages: const [1, 10, 20, 30, 40, 50, 60, 70, 80, 100],
          outputDirectory: renderDirectory,
          format: PdfImageOutputFormat.jpeg,
          scale: 1.5,
          jpegQuality: 82,
          cancellationToken: CancellationToken(),
          onProgress: (_) {},
        );
        expect(outputs, hasLength(10));
      });

      await _measure(
        'five-repeated-image-operations',
        directory.path,
        () async {
          for (var index = 0; index < 5; index++) {
            await imageEngine.transform(
              inputPath: batchSource,
              outputPath: '${directory.path}/repeat-$index.jpg',
              config: const ImageTransformConfig(
                outputFormat: ImageOutputFormat.jpeg,
                scalePercent: 75,
                quality: 80,
              ),
              cancellationToken: CancellationToken(),
              onProgress: (_) {},
            );
          }
        },
      );

      final largeText = List.generate(
        45000,
        (index) => 'Line $index: local text performance sample.',
      ).join('\n');
      final textPath = '${directory.path}/large-text.txt';
      await _measure('large-text-save-read-count', textPath, () async {
        await textEngine.save(path: textPath, text: largeText);
        final decoded = await textEngine.read(textPath);
        expect(const TextAnalysis().count(decoded.text).lines, 45000);
      });

      final database = AppDatabase(NativeDatabase.memory());
      addTearDown(database.close);
      final recents = RecentFilesRepository(database);
      for (var index = 0; index < 60; index++) {
        await recents.save(_recentDescriptor(index));
      }
      await _measure('recents-query-40-of-60', null, () async {
        expect(await recents.watchAll().first, hasLength(40));
      });

      final cancelledOutput = '${directory.path}/cancelled.jpg';
      await _measure('cancel-large-image', cancelledOutput, () async {
        final token = CancellationToken();
        final future = imageEngine.transform(
          inputPath: largeImagePath,
          outputPath: cancelledOutput,
          config: const ImageTransformConfig(
            outputFormat: ImageOutputFormat.jpeg,
            scalePercent: 60,
          ),
          cancellationToken: token,
          onProgress: (_) {},
        );
        Timer(const Duration(milliseconds: 20), token.cancel);
        await expectLater(
          future,
          throwsA(
            isA<AppFailure>().having(
              (failure) => failure.code,
              'code',
              FailureCode.operationCancelled,
            ),
          ),
        );
        expect(await File(cancelledOutput).exists(), isFalse);
      });

      var cacheBytes = 0;
      await for (final entity in directory.list(recursive: true)) {
        if (entity is File) cacheBytes += await entity.length();
      }
      // This stable prefix makes the explicit probe output easy to retain as
      // release evidence without a benchmark-only dependency.
      // ignore: avoid_print
      print('PERF|managed-fixture-bytes|$cacheBytes');
    },
    timeout: const Timeout(Duration(minutes: 15)),
  );
}

Future<void> _measure(
  String scenario,
  String? outputPath,
  Future<void> Function() action,
) async {
  final before = ProcessInfo.currentRss;
  final stopwatch = Stopwatch()..start();
  await action();
  stopwatch.stop();
  final after = ProcessInfo.currentRss;
  final maxRss = ProcessInfo.maxRss;
  var outputBytes = 0;
  if (outputPath != null) {
    final type = FileSystemEntity.typeSync(outputPath);
    if (type == FileSystemEntityType.file) {
      outputBytes = File(outputPath).lengthSync();
    } else if (type == FileSystemEntityType.directory) {
      await for (final entity in Directory(outputPath).list(recursive: true)) {
        if (entity is File) outputBytes += await entity.length();
      }
    }
  }
  // ignore: avoid_print
  print(
    'PERF|$scenario|elapsedMs=${stopwatch.elapsedMilliseconds}|'
    'rssBefore=$before|rssAfter=$after|maxRss=$maxRss|'
    'outputBytes=$outputBytes',
  );
}

FileDescriptor _recentDescriptor(int index) => FileDescriptor(
  reference: FileReference(
    id: 'perf-$index',
    uri: 'content://performance/$index',
    displayName: 'document-$index.pdf',
    reportedMimeType: 'application/pdf',
    sizeBytes: 1024 + index,
    persistableReadGranted: true,
    sourceKind: FileSourceKind.documentProvider,
  ),
  format: const DetectedFormat(
    kind: DetectedFileKind.pdf,
    confidence: DetectionConfidence.high,
    mime: 'application/pdf',
    extension: 'pdf',
    signatureMatched: true,
  ),
);
