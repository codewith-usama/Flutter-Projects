import 'dart:async';
import 'dart:io';
import 'dart:isolate';
import 'dart:math';
import 'dart:typed_data';

import 'package:image/image.dart' as img;
import 'package:pdf/pdf.dart';
import 'package:pdf/widgets.dart' as pw;

import '../../core/errors/app_failure.dart';
import '../../core/resource_policy/resource_policy.dart';
import '../../processing/application/cancellation.dart';
import '../../processing/domain/operation_models.dart';

enum ImageOutputFormat { jpeg, png, webp }

enum PdfImagePageSize { original, a4, letter }

enum PdfImageOrientation { auto, portrait, landscape }

enum PdfImageMargin { none, small, medium }

enum PdfImageFit { contain, cover }

final class ImageDimensions {
  const ImageDimensions({
    required this.width,
    required this.height,
    this.animated = false,
  });

  final int width;
  final int height;
  final bool animated;
}

final class ImageTransformConfig {
  const ImageTransformConfig({
    required this.outputFormat,
    this.width,
    this.height,
    this.scalePercent,
    this.lockAspectRatio = true,
    this.doNotUpscale = true,
    this.rotationDegrees = 0,
    this.flipHorizontal = false,
    this.quality = 85,
    this.webpLossless = false,
    this.pngLevel = 6,
  });

  final ImageOutputFormat outputFormat;
  final int? width;
  final int? height;
  final int? scalePercent;
  final bool lockAspectRatio;
  final bool doNotUpscale;
  final int rotationDegrees;
  final bool flipHorizontal;
  final int quality;
  final bool webpLossless;
  final int pngLevel;

  void validate() {
    if (width != null && width! <= 0 || height != null && height! <= 0) {
      throw const AppFailure(
        FailureCode.invalidConfiguration,
        'Image dimensions must be positive.',
      );
    }
    if (scalePercent != null && (scalePercent! < 1 || scalePercent! > 400)) {
      throw const AppFailure(
        FailureCode.invalidConfiguration,
        'Resize percentage must be between 1 and 400.',
      );
    }
    if (quality < 1 || quality > 100) {
      throw const AppFailure(
        FailureCode.invalidConfiguration,
        'Image quality must be between 1 and 100.',
      );
    }
    if (pngLevel < 0 || pngLevel > 9) {
      throw const AppFailure(
        FailureCode.invalidConfiguration,
        'PNG compression must be between 0 and 9.',
      );
    }
    if (rotationDegrees % 90 != 0) {
      throw const AppFailure(
        FailureCode.invalidConfiguration,
        'Rotation must use 90-degree increments.',
      );
    }
  }

  ({int width, int height}) targetSize(int sourceWidth, int sourceHeight) {
    var targetWidth = width;
    var targetHeight = height;
    if (targetWidth == null && targetHeight == null && scalePercent != null) {
      targetWidth = (sourceWidth * scalePercent! / 100).round();
      targetHeight = (sourceHeight * scalePercent! / 100).round();
    }
    if (targetWidth == null && targetHeight == null) {
      return (width: sourceWidth, height: sourceHeight);
    }
    if (lockAspectRatio) {
      if (targetWidth == null) {
        targetWidth = (sourceWidth * (targetHeight! / sourceHeight)).round();
      } else if (targetHeight == null) {
        targetHeight = (sourceHeight * (targetWidth / sourceWidth)).round();
      } else {
        final ratio = min(
          targetWidth / sourceWidth,
          targetHeight / sourceHeight,
        );
        targetWidth = (sourceWidth * ratio).round();
        targetHeight = (sourceHeight * ratio).round();
      }
    } else {
      targetWidth ??= sourceWidth;
      targetHeight ??= sourceHeight;
    }
    if (doNotUpscale &&
        (targetWidth > sourceWidth || targetHeight > sourceHeight)) {
      return (width: sourceWidth, height: sourceHeight);
    }
    return (width: max(1, targetWidth), height: max(1, targetHeight));
  }
}

final class ImagesToPdfConfig {
  const ImagesToPdfConfig({
    this.pageSize = PdfImagePageSize.a4,
    this.orientation = PdfImageOrientation.auto,
    this.margin = PdfImageMargin.small,
    this.fit = PdfImageFit.contain,
  });

  final PdfImagePageSize pageSize;
  final PdfImageOrientation orientation;
  final PdfImageMargin margin;
  final PdfImageFit fit;
}

final class ImageEngine {
  const ImageEngine(this._resourcePolicy);

  final ResourcePolicy _resourcePolicy;

  Future<ImageDimensions> inspect(String path) async {
    final file = File(path);
    final length = await file.length();
    if (length <= 0) {
      throw const AppFailure(FailureCode.malformedFile, 'The image is empty.');
    }
    final handle = await file.open();
    try {
      final bytes = await handle.read(min(length, 256 * 1024));
      final dimensions = ImageHeaderProbe.inspect(Uint8List.fromList(bytes));
      if (dimensions == null) {
        throw const AppFailure(
          FailureCode.malformedFile,
          'The image header is invalid or unsupported.',
        );
      }
      _resourcePolicy.requireImageWithinPolicy(
        dimensions.width,
        dimensions.height,
      );
      return dimensions;
    } finally {
      await handle.close();
    }
  }

  Future<int> transform({
    required String inputPath,
    required String outputPath,
    required ImageTransformConfig config,
    required CancellationToken cancellationToken,
    required void Function(OperationProgress progress) onProgress,
  }) async {
    config.validate();
    final dimensions = await inspect(inputPath);
    if (dimensions.animated) {
      throw const AppFailure(
        FailureCode.unsupportedFormat,
        'Animated images are not converted because animation would be lost.',
      );
    }
    cancellationToken.throwIfCancelled();
    onProgress(
      const OperationProgress(stage: 'decode', message: 'Decoding image…'),
    );
    try {
      final size = await _runImageWorker(
        _ImageWorkerRequest.transform(
          inputPath: inputPath,
          outputPath: outputPath,
          config: config,
        ),
        cancellationToken,
      );
      if (cancellationToken.isCancelled) {
        final output = File(outputPath);
        if (await output.exists()) await output.delete();
        cancellationToken.throwIfCancelled();
      }
      onProgress(
        const OperationProgress(stage: 'complete', message: 'Image ready'),
      );
      return size;
    } on AppFailure {
      final output = File(outputPath);
      if (await output.exists()) await output.delete();
      rethrow;
    } catch (error) {
      throw AppFailure(
        FailureCode.encodeFailure,
        'The image could not be processed.',
        cause: error,
      );
    }
  }

  Future<int> imagesToPdf({
    required List<String> inputPaths,
    required String outputPath,
    required ImagesToPdfConfig config,
    required CancellationToken cancellationToken,
    required void Function(OperationProgress progress) onProgress,
  }) async {
    if (inputPaths.isEmpty) {
      throw const AppFailure(
        FailureCode.invalidConfiguration,
        'Select at least one image.',
      );
    }
    for (final path in inputPaths) {
      final dimensions = await inspect(path);
      if (dimensions.animated) {
        throw const AppFailure(
          FailureCode.unsupportedFormat,
          'Animated images cannot be added to PDF without losing animation.',
        );
      }
    }
    cancellationToken.throwIfCancelled();
    onProgress(
      OperationProgress(
        stage: 'createPdf',
        message: 'Creating PDF…',
        completedUnits: 0,
        totalUnits: inputPaths.length,
      ),
    );
    try {
      final size = await _runImageWorker(
        _ImageWorkerRequest.imagesToPdf(
          inputPaths: inputPaths,
          outputPath: outputPath,
          config: config,
        ),
        cancellationToken,
      );
      if (cancellationToken.isCancelled) {
        final output = File(outputPath);
        if (await output.exists()) await output.delete();
        cancellationToken.throwIfCancelled();
      }
      onProgress(
        OperationProgress(
          stage: 'complete',
          message: 'PDF ready',
          completedUnits: inputPaths.length,
          totalUnits: inputPaths.length,
        ),
      );
      return size;
    } catch (error) {
      final output = File(outputPath);
      if (await output.exists()) await output.delete();
      if (error is AppFailure) rethrow;
      throw AppFailure(
        FailureCode.encodeFailure,
        'The PDF could not be created from these images.',
        cause: error,
      );
    }
  }
}

enum _ImageWorkerKind { transform, imagesToPdf }

final class _ImageWorkerRequest {
  const _ImageWorkerRequest.transform({
    required this.inputPath,
    required this.outputPath,
    required ImageTransformConfig config,
  }) : kind = _ImageWorkerKind.transform,
       inputPaths = null,
       transformConfig = config,
       pdfConfig = null,
       responsePort = null;

  const _ImageWorkerRequest.imagesToPdf({
    required this.inputPaths,
    required this.outputPath,
    required ImagesToPdfConfig config,
  }) : kind = _ImageWorkerKind.imagesToPdf,
       inputPath = null,
       transformConfig = null,
       pdfConfig = config,
       responsePort = null;

  _ImageWorkerRequest._withPort(_ImageWorkerRequest source, SendPort port)
    : kind = source.kind,
      inputPath = source.inputPath,
      inputPaths = source.inputPaths,
      outputPath = source.outputPath,
      transformConfig = source.transformConfig,
      pdfConfig = source.pdfConfig,
      responsePort = port;

  final _ImageWorkerKind kind;
  final String? inputPath;
  final List<String>? inputPaths;
  final String outputPath;
  final ImageTransformConfig? transformConfig;
  final ImagesToPdfConfig? pdfConfig;
  final SendPort? responsePort;
}

Future<int> _runImageWorker(
  _ImageWorkerRequest request,
  CancellationToken cancellationToken,
) async {
  cancellationToken.throwIfCancelled();
  final responsePort = ReceivePort();
  final errorPort = ReceivePort();
  final exitPort = ReceivePort();
  final completer = Completer<int>();
  Isolate? isolate;
  void Function() removeCancellationListener = () {};

  final responseSubscription = responsePort.listen((message) {
    if (completer.isCompleted) return;
    if (message is Map<Object?, Object?> && message['size'] is int) {
      completer.complete(message['size']! as int);
      return;
    }
    if (message is Map<Object?, Object?> && message['failureCode'] is int) {
      final index = message['failureCode']! as int;
      final code = index >= 0 && index < FailureCode.values.length
          ? FailureCode.values[index]
          : FailureCode.encodeFailure;
      completer.completeError(
        AppFailure(
          code,
          message['message'] is String
              ? message['message']! as String
              : 'The image operation could not be completed.',
        ),
      );
      return;
    }
    completer.completeError(
      const AppFailure(
        FailureCode.encodeFailure,
        'The image worker returned an invalid result.',
      ),
    );
  });
  final errorSubscription = errorPort.listen((_) {
    if (!completer.isCompleted) {
      completer.completeError(
        const AppFailure(
          FailureCode.encodeFailure,
          'The image worker stopped unexpectedly.',
        ),
      );
    }
  });
  final exitSubscription = exitPort.listen((_) {
    if (!completer.isCompleted) {
      completer.completeError(
        cancellationToken.isCancelled
            ? const AppFailure(
                FailureCode.operationCancelled,
                'The operation was cancelled.',
              )
            : const AppFailure(
                FailureCode.encodeFailure,
                'The image worker stopped before producing a result.',
              ),
      );
    }
  });

  try {
    isolate = await Isolate.spawn(
      _imageWorkerEntryPoint,
      _ImageWorkerRequest._withPort(request, responsePort.sendPort),
      onError: errorPort.sendPort,
      onExit: exitPort.sendPort,
      errorsAreFatal: true,
      debugName: 'fileworkbench-image-worker',
    );
    removeCancellationListener = cancellationToken.addCancelListener(() {
      isolate?.kill(priority: Isolate.immediate);
      if (!completer.isCompleted) {
        completer.completeError(
          const AppFailure(
            FailureCode.operationCancelled,
            'The operation was cancelled.',
          ),
        );
      }
    });
    return await completer.future;
  } finally {
    isolate?.kill(priority: Isolate.immediate);
    removeCancellationListener();
    await responseSubscription.cancel();
    await errorSubscription.cancel();
    await exitSubscription.cancel();
    responsePort.close();
    errorPort.close();
    exitPort.close();
  }
}

Future<void> _imageWorkerEntryPoint(_ImageWorkerRequest request) async {
  final responsePort = request.responsePort!;
  try {
    final size = switch (request.kind) {
      _ImageWorkerKind.transform => _transformInWorker(
        request.inputPath!,
        request.outputPath,
        request.transformConfig!,
      ),
      _ImageWorkerKind.imagesToPdf => await _imagesToPdfInWorker(
        request.inputPaths!,
        request.outputPath,
        request.pdfConfig!,
      ),
    };
    responsePort.send(<Object?, Object?>{'size': size});
  } on AppFailure catch (error) {
    responsePort.send(<Object?, Object?>{
      'failureCode': error.code.index,
      'message': error.message,
    });
  } on Object {
    responsePort.send(<Object?, Object?>{
      'failureCode': FailureCode.encodeFailure.index,
      'message': 'The image operation could not be completed.',
    });
  }
}

int _transformInWorker(
  String inputPath,
  String outputPath,
  ImageTransformConfig config,
) {
  final bytes = File(inputPath).readAsBytesSync();
  var image = img.decodeImage(bytes);
  if (image == null) {
    throw const AppFailure(
      FailureCode.decodeFailure,
      'The image is malformed.',
    );
  }
  if (image.numFrames > 1) {
    throw const AppFailure(
      FailureCode.unsupportedFormat,
      'Animated images are not converted because animation would be lost.',
    );
  }
  image = img.bakeOrientation(image);
  final target = config.targetSize(image.width, image.height);
  if (target.width != image.width || target.height != image.height) {
    image = img.copyResize(
      image,
      width: target.width,
      height: target.height,
      interpolation: img.Interpolation.cubic,
    );
  }
  final rotation = ((config.rotationDegrees % 360) + 360) % 360;
  if (rotation != 0) image = img.copyRotate(image, angle: rotation);
  if (config.flipHorizontal) {
    image = img.copyFlip(image, direction: img.FlipDirection.horizontal);
  }

  final Uint8List encoded;
  switch (config.outputFormat) {
    case ImageOutputFormat.jpeg:
      final white = img.Image(
        width: image.width,
        height: image.height,
        numChannels: 3,
      );
      img.fill(white, color: img.ColorRgb8(255, 255, 255));
      img.compositeImage(white, image);
      encoded = img.encodeJpg(white, quality: config.quality);
    case ImageOutputFormat.png:
      encoded = img.encodePng(image, level: config.pngLevel);
    case ImageOutputFormat.webp:
      encoded = img.WebPEncoder(
        lossless: config.webpLossless,
        quality: config.quality,
      ).encode(image, singleFrame: true);
  }
  final output = File(outputPath)..createSync(recursive: true);
  output.writeAsBytesSync(encoded, flush: true);
  return output.lengthSync();
}

Future<int> _imagesToPdfInWorker(
  List<String> inputPaths,
  String outputPath,
  ImagesToPdfConfig config,
) async {
  final document = pw.Document();
  for (final path in inputPaths) {
    final bytes = File(path).readAsBytesSync();
    final decoded = img.decodeImage(bytes);
    if (decoded == null || decoded.numFrames > 1) {
      throw const AppFailure(
        FailureCode.decodeFailure,
        'One of the selected images could not be decoded.',
      );
    }
    final oriented = img.bakeOrientation(decoded);
    final encoded = img.encodePng(oriented, singleFrame: true);
    final memoryImage = pw.MemoryImage(encoded);
    final pageFormat = _pageFormat(config, oriented.width, oriented.height);
    final margin = switch (config.margin) {
      PdfImageMargin.none => 0.0,
      PdfImageMargin.small => 18.0,
      PdfImageMargin.medium => 36.0,
    };
    document.addPage(
      pw.Page(
        pageFormat: pageFormat,
        margin: pw.EdgeInsets.all(margin),
        build: (_) => pw.Center(
          child: pw.Image(
            memoryImage,
            fit: config.fit == PdfImageFit.cover
                ? pw.BoxFit.cover
                : pw.BoxFit.contain,
          ),
        ),
      ),
    );
  }
  final output = File(outputPath)..createSync(recursive: true);
  output.writeAsBytesSync(await document.save(), flush: true);
  return output.lengthSync();
}

PdfPageFormat _pageFormat(ImagesToPdfConfig config, int width, int height) {
  PdfPageFormat format = switch (config.pageSize) {
    PdfImagePageSize.a4 => PdfPageFormat.a4,
    PdfImagePageSize.letter => PdfPageFormat.letter,
    PdfImagePageSize.original => PdfPageFormat(
      max(72, width.toDouble()),
      max(72, height.toDouble()),
    ),
  };
  final landscape = switch (config.orientation) {
    PdfImageOrientation.landscape => true,
    PdfImageOrientation.portrait => false,
    PdfImageOrientation.auto => width > height,
  };
  if (landscape != (format.width > format.height)) format = format.landscape;
  return format;
}

final class ImageHeaderProbe {
  const ImageHeaderProbe._();

  static ImageDimensions? inspect(Uint8List bytes) {
    if (bytes.length >= 24 &&
        bytes[0] == 0x89 &&
        bytes[1] == 0x50 &&
        bytes[2] == 0x4e &&
        bytes[3] == 0x47) {
      return ImageDimensions(width: _be32(bytes, 16), height: _be32(bytes, 20));
    }
    if (bytes.length >= 12 &&
        String.fromCharCodes(bytes.sublist(0, 4)) == 'RIFF' &&
        String.fromCharCodes(bytes.sublist(8, 12)) == 'WEBP') {
      return _webp(bytes);
    }
    if (bytes.length >= 4 && bytes[0] == 0xff && bytes[1] == 0xd8) {
      return _jpeg(bytes);
    }
    return null;
  }

  static ImageDimensions? _jpeg(Uint8List bytes) {
    var offset = 2;
    const sofMarkers = <int>{
      0xc0,
      0xc1,
      0xc2,
      0xc3,
      0xc5,
      0xc6,
      0xc7,
      0xc9,
      0xca,
      0xcb,
      0xcd,
      0xce,
      0xcf,
    };
    while (offset + 8 < bytes.length) {
      if (bytes[offset] != 0xff) {
        offset++;
        continue;
      }
      while (offset < bytes.length && bytes[offset] == 0xff) {
        offset++;
      }
      if (offset >= bytes.length) break;
      final marker = bytes[offset++];
      if (marker == 0xd8 || marker == 0xd9) continue;
      if (offset + 1 >= bytes.length) break;
      final length = (bytes[offset] << 8) | bytes[offset + 1];
      if (length < 2 || offset + length > bytes.length) break;
      if (sofMarkers.contains(marker) && length >= 7) {
        return ImageDimensions(
          height: (bytes[offset + 3] << 8) | bytes[offset + 4],
          width: (bytes[offset + 5] << 8) | bytes[offset + 6],
        );
      }
      offset += length;
    }
    return null;
  }

  static ImageDimensions? _webp(Uint8List bytes) {
    if (bytes.length < 30) return null;
    final chunk = String.fromCharCodes(bytes.sublist(12, 16));
    if (chunk == 'VP8X') {
      return ImageDimensions(
        width: 1 + bytes[24] + (bytes[25] << 8) + (bytes[26] << 16),
        height: 1 + bytes[27] + (bytes[28] << 8) + (bytes[29] << 16),
        animated: (bytes[20] & 0x02) != 0,
      );
    }
    if (chunk == 'VP8 ' && bytes.length >= 30) {
      return ImageDimensions(
        width: (bytes[26] | (bytes[27] << 8)) & 0x3fff,
        height: (bytes[28] | (bytes[29] << 8)) & 0x3fff,
      );
    }
    if (chunk == 'VP8L' && bytes.length >= 25) {
      final bits =
          bytes[21] | (bytes[22] << 8) | (bytes[23] << 16) | (bytes[24] << 24);
      return ImageDimensions(
        width: (bits & 0x3fff) + 1,
        height: ((bits >> 14) & 0x3fff) + 1,
      );
    }
    return null;
  }

  static int _be32(Uint8List bytes, int offset) =>
      (bytes[offset] << 24) |
      (bytes[offset + 1] << 16) |
      (bytes[offset + 2] << 8) |
      bytes[offset + 3];
}
