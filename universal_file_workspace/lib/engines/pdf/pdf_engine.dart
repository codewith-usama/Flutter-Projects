import 'dart:io';
import 'dart:isolate';

import 'package:image/image.dart' as img;
import 'package:path/path.dart' as p;
import 'package:pdfrx/pdfrx.dart';

import '../../core/errors/app_failure.dart';
import '../../core/resource_policy/resource_policy.dart';
import '../../processing/application/cancellation.dart';
import '../../processing/domain/operation_models.dart';

enum PdfImageOutputFormat { png, jpeg }

final class PdfInfo {
  const PdfInfo({required this.pageCount, required this.encrypted});

  final int pageCount;
  final bool encrypted;
}

final class PdfRenderResult {
  const PdfRenderResult({
    required this.path,
    required this.pageNumber,
    required this.sizeBytes,
  });

  final String path;
  final int pageNumber;
  final int sizeBytes;
}

final class PdfEngine {
  const PdfEngine(this._resourcePolicy);

  final ResourcePolicy _resourcePolicy;

  Future<PdfInfo> inspect(String path) async {
    PdfDocument? document;
    try {
      document = await PdfDocument.openFile(path);
      if (document.isEncrypted) {
        throw const AppFailure(
          FailureCode.encryptedPdfUnsupported,
          'Password-protected PDFs are not supported in Phase 1.',
        );
      }
      return PdfInfo(pageCount: document.pages.length, encrypted: false);
    } on PdfPasswordException catch (error) {
      throw AppFailure(
        FailureCode.encryptedPdfUnsupported,
        'Password-protected PDFs are not supported in Phase 1.',
        cause: error,
      );
    } on AppFailure {
      rethrow;
    } catch (error) {
      throw AppFailure(
        FailureCode.malformedFile,
        'The PDF is corrupt or unsupported.',
        cause: error,
      );
    } finally {
      await document?.dispose();
    }
  }

  Future<int> merge({
    required List<String> inputPaths,
    required String outputPath,
    required CancellationToken cancellationToken,
    required void Function(OperationProgress progress) onProgress,
  }) async {
    if (inputPaths.length < 2) {
      throw const AppFailure(
        FailureCode.invalidConfiguration,
        'Select at least two PDFs to merge.',
      );
    }
    final documents = <PdfDocument>[];
    PdfDocument? output;
    try {
      final pages = <PdfPage>[];
      for (var index = 0; index < inputPaths.length; index++) {
        cancellationToken.throwIfCancelled();
        final document = await _openValidated(inputPaths[index]);
        documents.add(document);
        pages.addAll(document.pages);
        onProgress(
          OperationProgress(
            stage: 'validatePdf',
            message: 'Validating PDFs…',
            completedUnits: index + 1,
            totalUnits: inputPaths.length,
          ),
        );
      }
      cancellationToken.throwIfCancelled();
      output = await PdfDocument.createNew(sourceName: outputPath);
      output.pages = pages;
      onProgress(
        const OperationProgress(
          stage: 'encodePdf',
          message: 'Writing merged PDF…',
        ),
      );
      final bytes = await output.encodePdf();
      cancellationToken.throwIfCancelled();
      final file = File(outputPath)..createSync(recursive: true);
      await file.writeAsBytes(bytes, flush: true);
      return file.length();
    } catch (error) {
      await _deletePartial(outputPath);
      throw _mapPdfError(error);
    } finally {
      await output?.dispose();
      for (final document in documents) {
        await document.dispose();
      }
    }
  }

  Future<int> extract({
    required String inputPath,
    required List<int> pages,
    required String outputPath,
    required CancellationToken cancellationToken,
    required void Function(OperationProgress progress) onProgress,
  }) => _rebuild(
    inputPath: inputPath,
    outputPath: outputPath,
    cancellationToken: cancellationToken,
    onProgress: onProgress,
    pageBuilder: (document) {
      if (pages.isEmpty ||
          pages.any((page) => page < 1 || page > document.pages.length)) {
        throw const AppFailure(
          FailureCode.invalidConfiguration,
          'Select one or more valid pages.',
        );
      }
      return pages.map((page) => document.pages[page - 1]).toList();
    },
  );

  Future<int> reorder({
    required String inputPath,
    required List<int> pageOrder,
    required String outputPath,
    required CancellationToken cancellationToken,
    required void Function(OperationProgress progress) onProgress,
  }) => _rebuild(
    inputPath: inputPath,
    outputPath: outputPath,
    cancellationToken: cancellationToken,
    onProgress: onProgress,
    pageBuilder: (document) {
      final expected = List.generate(
        document.pages.length,
        (index) => index + 1,
      ).toSet();
      final actual = pageOrder.toSet();
      if (pageOrder.length != expected.length ||
          actual.length != expected.length ||
          actual.difference(expected).isNotEmpty) {
        throw const AppFailure(
          FailureCode.invalidConfiguration,
          'Every PDF page must appear exactly once.',
        );
      }
      return pageOrder.map((page) => document.pages[page - 1]).toList();
    },
  );

  Future<int> rotate({
    required String inputPath,
    required Map<int, int> pageRotations,
    required String outputPath,
    required CancellationToken cancellationToken,
    required void Function(OperationProgress progress) onProgress,
  }) => _rebuild(
    inputPath: inputPath,
    outputPath: outputPath,
    cancellationToken: cancellationToken,
    onProgress: onProgress,
    pageBuilder: (document) {
      if (pageRotations.keys.any(
        (page) => page < 1 || page > document.pages.length,
      )) {
        throw const AppFailure(
          FailureCode.invalidConfiguration,
          'A selected page is outside this PDF.',
        );
      }
      return [
        for (var index = 0; index < document.pages.length; index++)
          _rotatePage(document.pages[index], pageRotations[index + 1] ?? 0),
      ];
    },
  );

  Future<List<PdfRenderResult>> renderPages({
    required String inputPath,
    required List<int> pages,
    required String outputDirectory,
    required PdfImageOutputFormat format,
    required double scale,
    required int jpegQuality,
    required CancellationToken cancellationToken,
    required void Function(OperationProgress progress) onProgress,
  }) async {
    if (scale <= 0 ||
        scale > _resourcePolicy.maxPdfRenderScale ||
        jpegQuality < 1 ||
        jpegQuality > 100) {
      throw const AppFailure(
        FailureCode.invalidConfiguration,
        'PDF rendering settings are outside the safe range.',
      );
    }
    PdfDocument? document;
    final outputs = <PdfRenderResult>[];
    try {
      document = await _openValidated(inputPath);
      final selected = pages.isEmpty
          ? List.generate(document.pages.length, (index) => index + 1)
          : pages;
      if (selected.any((page) => page < 1 || page > document!.pages.length)) {
        throw const AppFailure(
          FailureCode.invalidConfiguration,
          'A selected page is outside this PDF.',
        );
      }
      await Directory(outputDirectory).create(recursive: true);
      for (var index = 0; index < selected.length; index++) {
        cancellationToken.throwIfCancelled();
        final pageNumber = selected[index];
        final page = document.pages[pageNumber - 1];
        final renderToken = page.createCancellationToken();
        final removeCancellationListener = cancellationToken.addCancelListener(
          renderToken.cancel,
        );
        final PdfImage? rendered;
        try {
          rendered = await page.render(
            fullWidth: page.width * scale,
            fullHeight: page.height * scale,
            backgroundColor: 0xffffffff,
            cancellationToken: renderToken,
          );
        } finally {
          removeCancellationListener();
        }
        if (rendered == null) cancellationToken.throwIfCancelled();
        if (rendered == null) {
          throw const AppFailure(
            FailureCode.pdfEngineFailure,
            'A PDF page could not be rendered.',
          );
        }
        final extension = format == PdfImageOutputFormat.png ? 'png' : 'jpg';
        final path = p.join(
          outputDirectory,
          '${p.basenameWithoutExtension(inputPath)}_page_$pageNumber.$extension',
        );
        final transferable = TransferableTypedData.fromList([rendered.pixels]);
        final width = rendered.width;
        final height = rendered.height;
        rendered.dispose();
        await Isolate.run(
          _RenderedPageEncoder(
            transferable,
            width,
            height,
            path,
            format,
            jpegQuality,
          ).call,
        );
        cancellationToken.throwIfCancelled();
        outputs.add(
          PdfRenderResult(
            path: path,
            pageNumber: pageNumber,
            sizeBytes: await File(path).length(),
          ),
        );
        onProgress(
          OperationProgress(
            stage: 'renderPdf',
            message: 'Rendering PDF pages…',
            completedUnits: index + 1,
            totalUnits: selected.length,
          ),
        );
      }
      return outputs;
    } catch (error) {
      for (final output in outputs) {
        await _deletePartial(output.path);
      }
      throw _mapPdfError(error);
    } finally {
      await document?.dispose();
    }
  }

  Future<int> _rebuild({
    required String inputPath,
    required String outputPath,
    required CancellationToken cancellationToken,
    required void Function(OperationProgress progress) onProgress,
    required List<PdfPage> Function(PdfDocument document) pageBuilder,
  }) async {
    PdfDocument? source;
    PdfDocument? output;
    try {
      cancellationToken.throwIfCancelled();
      source = await _openValidated(inputPath);
      final pages = pageBuilder(source);
      if (pages.isEmpty) {
        throw const AppFailure(
          FailureCode.invalidConfiguration,
          'The output PDF cannot be empty.',
        );
      }
      output = await PdfDocument.createNew(sourceName: outputPath);
      output.pages = pages;
      onProgress(
        const OperationProgress(stage: 'encodePdf', message: 'Writing PDF…'),
      );
      final bytes = await output.encodePdf();
      cancellationToken.throwIfCancelled();
      final file = File(outputPath)..createSync(recursive: true);
      await file.writeAsBytes(bytes, flush: true);
      return file.length();
    } catch (error) {
      await _deletePartial(outputPath);
      throw _mapPdfError(error);
    } finally {
      await output?.dispose();
      await source?.dispose();
    }
  }

  Future<PdfDocument> _openValidated(String path) async {
    try {
      final document = await PdfDocument.openFile(path);
      if (document.isEncrypted) {
        await document.dispose();
        throw const AppFailure(
          FailureCode.encryptedPdfUnsupported,
          'Password-protected PDFs are not supported in Phase 1.',
        );
      }
      return document;
    } on PdfPasswordException catch (error) {
      throw AppFailure(
        FailureCode.encryptedPdfUnsupported,
        'Password-protected PDFs are not supported in Phase 1.',
        cause: error,
      );
    }
  }

  AppFailure _mapPdfError(Object error) {
    if (error is AppFailure) return error;
    if (error is PdfPasswordException) {
      return AppFailure(
        FailureCode.encryptedPdfUnsupported,
        'Password-protected PDFs are not supported in Phase 1.',
        cause: error,
      );
    }
    return AppFailure(
      FailureCode.pdfEngineFailure,
      'The PDF operation could not be completed.',
      cause: error,
    );
  }

  PdfPage _rotatePage(PdfPage page, int degrees) {
    final normalized = ((degrees % 360) + 360) % 360;
    return switch (normalized) {
      0 => page,
      90 => page.rotatedCW90(),
      180 => page.rotated180(),
      270 => page.rotatedCCW90(),
      _ => throw const AppFailure(
        FailureCode.invalidConfiguration,
        'PDF pages can rotate only in 90-degree increments.',
      ),
    };
  }

  Future<void> _deletePartial(String path) async {
    final file = File(path);
    if (await file.exists()) await file.delete();
  }
}

void _encodeRenderedPage(
  TransferableTypedData transferable,
  int width,
  int height,
  String path,
  PdfImageOutputFormat format,
  int quality,
) {
  final pixels = transferable.materialize().asUint8List();
  final image = img.Image.fromBytes(
    width: width,
    height: height,
    bytes: pixels.buffer,
    numChannels: 4,
    order: img.ChannelOrder.bgra,
  );
  final bytes = format == PdfImageOutputFormat.png
      ? img.encodePng(image)
      : img.encodeJpg(image, quality: quality);
  File(path)
    ..createSync(recursive: true)
    ..writeAsBytesSync(bytes, flush: true);
}

final class _RenderedPageEncoder {
  const _RenderedPageEncoder(
    this.transferable,
    this.width,
    this.height,
    this.path,
    this.format,
    this.quality,
  );

  final TransferableTypedData transferable;
  final int width;
  final int height;
  final String path;
  final PdfImageOutputFormat format;
  final int quality;

  void call() =>
      _encodeRenderedPage(transferable, width, height, path, format, quality);
}
