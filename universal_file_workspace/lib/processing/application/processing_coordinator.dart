import 'dart:io';

import '../../core/errors/app_failure.dart';
import '../../core/resource_policy/resource_policy.dart';
import '../../core/utils/id_generator.dart';
import '../../engines/image/image_engine.dart';
import '../../engines/pdf/pdf_engine.dart';
import '../../engines/text/text_engine.dart';
import '../../file_core/application/file_materializer.dart';
import '../../file_core/application/output_naming_service.dart';
import '../../file_core/domain/file_models.dart';
import '../../persistence/repositories/operation_history_repository.dart';
import '../domain/operation_models.dart';
import 'cancellation.dart';
import 'operation_engine.dart';
import 'operation_queue.dart';
import 'temp_file_manager.dart';

final class OperationHandle {
  const OperationHandle({
    required this.id,
    required this.cancellationToken,
    required this.result,
  });

  final String id;
  final CancellationToken cancellationToken;
  final Future<OperationResult> result;

  void cancel() => cancellationToken.cancel();
}

final class ProcessingCoordinator {
  ProcessingCoordinator(
    this._materializer,
    this._tempManager,
    this._operationEngine,
    this._queue,
    this._history,
    this._imageEngine,
    this._pdfEngine,
    this._textEngine, [
    this._resourcePolicy = const ResourcePolicy(),
    this._naming = const OutputNamingService(),
    IdGenerator? ids,
  ]) : _ids = ids ?? IdGenerator();

  final FileMaterializer _materializer;
  final TempFileManager _tempManager;
  final OperationEngine _operationEngine;
  final OperationQueue _queue;
  final OperationHistoryRepository _history;
  final ImageEngine _imageEngine;
  final PdfEngine _pdfEngine;
  final TextEngine _textEngine;
  final ResourcePolicy _resourcePolicy;
  final OutputNamingService _naming;
  final IdGenerator _ids;

  OperationHandle transformImages({
    required List<FileDescriptor> inputs,
    required ImageTransformConfig config,
    OperationKind kind = OperationKind.convertImage,
    required void Function(OperationProgress progress) onProgress,
  }) {
    final operationId = _ids.next('image');
    return _schedule(
      operationId: operationId,
      kind: kind,
      inputs: inputs,
      onProgress: onProgress,
      execute: (context) async {
        if (inputs.isEmpty) {
          throw const AppFailure(
            FailureCode.invalidConfiguration,
            'Select at least one image.',
          );
        }
        config.validate();
        final outputs = <OutputArtifact>[];
        final warnings = <String>[];
        for (var index = 0; index < inputs.length; index++) {
          context.cancellationToken.throwIfCancelled();
          final input = inputs[index];
          final extension = switch (config.outputFormat) {
            ImageOutputFormat.jpeg => 'jpg',
            ImageOutputFormat.png => 'png',
            ImageOutputFormat.webp => 'webp',
          };
          final name = _naming.forOperation(
            input.reference.displayName,
            suffix: switch (kind) {
              OperationKind.resizeImage => 'resized',
              OperationKind.compressImage => 'compressed',
              OperationKind.rotateImage => 'rotated',
              _ => 'converted',
            },
            extension: extension,
          );
          final outputPath = await _tempManager.allocateResultPath(
            operationId,
            name,
          );
          try {
            final materialized = await _materializer.materialize(
              input,
              operationId: operationId,
              cancellationToken: context.cancellationToken,
              onProgress: context.progressSink,
            );
            final size = await _imageEngine.transform(
              inputPath: materialized.path,
              outputPath: outputPath,
              config: config,
              cancellationToken: context.cancellationToken,
              onProgress: context.progressSink,
            );
            outputs.add(
              OutputArtifact(
                id: _ids.next('output'),
                path: outputPath,
                displayName: name,
                mimeType: 'image/$extension',
                kind: switch (config.outputFormat) {
                  ImageOutputFormat.jpeg => DetectedFileKind.jpeg,
                  ImageOutputFormat.png => DetectedFileKind.png,
                  ImageOutputFormat.webp => DetectedFileKind.webp,
                },
                sizeBytes: size,
              ),
            );
          } catch (error) {
            final partial = File(outputPath);
            if (await partial.exists()) await partial.delete();
            if (inputs.length == 1 ||
                error is AppFailure &&
                    error.code == FailureCode.operationCancelled) {
              rethrow;
            }
            warnings.add(
              '${input.reference.displayName}: could not be processed',
            );
          }
          context.progressSink(
            OperationProgress(
              stage: 'batch',
              message: 'Processing images…',
              completedUnits: index + 1,
              totalUnits: inputs.length,
            ),
          );
        }
        if (outputs.isEmpty) {
          throw const AppFailure(
            FailureCode.encodeFailure,
            'None of the selected images could be processed.',
          );
        }
        return OperationExecution(
          outputs: outputs,
          warnings: warnings,
          partial: warnings.isNotEmpty,
        );
      },
    );
  }

  OperationHandle imagesToPdf({
    required List<FileDescriptor> inputs,
    required ImagesToPdfConfig config,
    required void Function(OperationProgress progress) onProgress,
  }) {
    final operationId = _ids.next('images_pdf');
    return _schedule(
      operationId: operationId,
      kind: OperationKind.imagesToPdf,
      inputs: inputs,
      onProgress: onProgress,
      execute: (context) async {
        if (inputs.isEmpty) {
          throw const AppFailure(
            FailureCode.invalidConfiguration,
            'Select at least one image.',
          );
        }
        final paths = <String>[];
        for (final input in inputs) {
          paths.add(
            (await _materializer.materialize(
              input,
              operationId: operationId,
              cancellationToken: context.cancellationToken,
              onProgress: context.progressSink,
            )).path,
          );
        }
        final name = _naming.forOperation(
          inputs.first.reference.displayName,
          suffix: 'images',
          extension: 'pdf',
        );
        final outputPath = await _tempManager.allocateResultPath(
          operationId,
          name,
        );
        final size = await _imageEngine.imagesToPdf(
          inputPaths: paths,
          outputPath: outputPath,
          config: config,
          cancellationToken: context.cancellationToken,
          onProgress: context.progressSink,
        );
        return OperationExecution(
          outputs: [
            _artifact(
              outputPath,
              name,
              'application/pdf',
              DetectedFileKind.pdf,
              size,
            ),
          ],
        );
      },
    );
  }

  OperationHandle mergePdfs({
    required List<FileDescriptor> inputs,
    required void Function(OperationProgress progress) onProgress,
  }) {
    final operationId = _ids.next('merge_pdf');
    return _pdfOperation(
      operationId: operationId,
      kind: OperationKind.mergePdf,
      inputs: inputs,
      suffix: 'merged',
      onProgress: onProgress,
      execute: (paths, output, context) => _pdfEngine.merge(
        inputPaths: paths,
        outputPath: output,
        cancellationToken: context.cancellationToken,
        onProgress: context.progressSink,
      ),
    );
  }

  OperationHandle extractPdf({
    required FileDescriptor input,
    required List<int> pages,
    required void Function(OperationProgress progress) onProgress,
  }) {
    final operationId = _ids.next('extract_pdf');
    return _pdfOperation(
      operationId: operationId,
      kind: OperationKind.extractPdfPages,
      inputs: [input],
      suffix: 'pages_${pages.join('-')}',
      onProgress: onProgress,
      execute: (paths, output, context) => _pdfEngine.extract(
        inputPath: paths.single,
        pages: pages,
        outputPath: output,
        cancellationToken: context.cancellationToken,
        onProgress: context.progressSink,
      ),
    );
  }

  OperationHandle reorderPdf({
    required FileDescriptor input,
    required List<int> pageOrder,
    required void Function(OperationProgress progress) onProgress,
  }) {
    final operationId = _ids.next('reorder_pdf');
    return _pdfOperation(
      operationId: operationId,
      kind: OperationKind.reorderPdfPages,
      inputs: [input],
      suffix: 'reordered',
      onProgress: onProgress,
      execute: (paths, output, context) => _pdfEngine.reorder(
        inputPath: paths.single,
        pageOrder: pageOrder,
        outputPath: output,
        cancellationToken: context.cancellationToken,
        onProgress: context.progressSink,
      ),
    );
  }

  OperationHandle rotatePdf({
    required FileDescriptor input,
    required Map<int, int> rotations,
    required void Function(OperationProgress progress) onProgress,
  }) {
    final operationId = _ids.next('rotate_pdf');
    return _pdfOperation(
      operationId: operationId,
      kind: OperationKind.rotatePdfPages,
      inputs: [input],
      suffix: 'rotated',
      onProgress: onProgress,
      execute: (paths, output, context) => _pdfEngine.rotate(
        inputPath: paths.single,
        pageRotations: rotations,
        outputPath: output,
        cancellationToken: context.cancellationToken,
        onProgress: context.progressSink,
      ),
    );
  }

  OperationHandle pdfToImages({
    required FileDescriptor input,
    required List<int> pages,
    required PdfImageOutputFormat format,
    required double scale,
    required int jpegQuality,
    required void Function(OperationProgress progress) onProgress,
  }) {
    final operationId = _ids.next('pdf_images');
    return _schedule(
      operationId: operationId,
      kind: OperationKind.pdfToImages,
      inputs: [input],
      onProgress: onProgress,
      execute: (context) async {
        final path = (await _materializer.materialize(
          input,
          operationId: operationId,
          cancellationToken: context.cancellationToken,
          onProgress: context.progressSink,
        )).path;
        final outputDirectory = await _tempManager.createResultDirectory(
          operationId,
        );
        final rendered = await _pdfEngine.renderPages(
          inputPath: path,
          pages: pages,
          outputDirectory: outputDirectory,
          format: format,
          scale: scale,
          jpegQuality: jpegQuality,
          cancellationToken: context.cancellationToken,
          onProgress: context.progressSink,
        );
        return OperationExecution(
          outputs: [
            for (final page in rendered)
              _artifact(
                page.path,
                pBasename(page.path),
                format == PdfImageOutputFormat.png ? 'image/png' : 'image/jpeg',
                format == PdfImageOutputFormat.png
                    ? DetectedFileKind.png
                    : DetectedFileKind.jpeg,
                page.sizeBytes,
              ),
          ],
        );
      },
    );
  }

  OperationHandle saveText({
    required FileDescriptor source,
    required String text,
    required TextEncodingKind encoding,
    required void Function(OperationProgress progress) onProgress,
  }) {
    final operationId = _ids.next('save_text');
    return _schedule(
      operationId: operationId,
      kind: OperationKind.saveText,
      inputs: [source],
      onProgress: onProgress,
      execute: (context) async {
        context.cancellationToken.throwIfCancelled();
        final extension = source.format.kind == DetectedFileKind.markdownText
            ? 'md'
            : 'txt';
        final name = _naming.forOperation(
          source.reference.displayName,
          suffix: 'edited',
          extension: extension,
        );
        final outputPath = await _tempManager.allocateResultPath(
          operationId,
          name,
        );
        final size = await _textEngine.save(
          path: outputPath,
          text: text,
          encoding: encoding,
        );
        return OperationExecution(
          outputs: [
            _artifact(outputPath, name, 'text/plain', source.format.kind, size),
          ],
        );
      },
    );
  }

  OperationHandle textToPdf({
    required FileDescriptor source,
    required String text,
    required TextToPdfConfig config,
    required void Function(OperationProgress progress) onProgress,
  }) {
    final operationId = _ids.next('text_pdf');
    return _schedule(
      operationId: operationId,
      kind: OperationKind.textToPdf,
      inputs: [source],
      onProgress: onProgress,
      execute: (context) async {
        final name = _naming.forOperation(
          source.reference.displayName,
          suffix: 'text',
          extension: 'pdf',
        );
        final outputPath = await _tempManager.allocateResultPath(
          operationId,
          name,
        );
        final size = await _textEngine.toPdf(
          text: text,
          outputPath: outputPath,
          config: config,
          cancellationToken: context.cancellationToken,
          onProgress: context.progressSink,
        );
        return OperationExecution(
          outputs: [
            _artifact(
              outputPath,
              name,
              'application/pdf',
              DetectedFileKind.pdf,
              size,
            ),
          ],
        );
      },
    );
  }

  OperationHandle mergeText({
    required List<FileDescriptor> inputs,
    required String separator,
    required void Function(OperationProgress progress) onProgress,
  }) {
    final operationId = _ids.next('merge_text');
    return _schedule(
      operationId: operationId,
      kind: OperationKind.mergeText,
      inputs: inputs,
      onProgress: onProgress,
      execute: (context) async {
        if (inputs.length < 2) {
          throw const AppFailure(
            FailureCode.invalidConfiguration,
            'Select at least two text files.',
          );
        }
        final paths = <String>[];
        for (final input in inputs) {
          paths.add(
            (await _materializer.materialize(
              input,
              operationId: operationId,
              cancellationToken: context.cancellationToken,
              onProgress: context.progressSink,
            )).path,
          );
        }
        final name = _naming.forOperation(
          inputs.first.reference.displayName,
          suffix: 'merged',
          extension: 'txt',
        );
        final outputPath = await _tempManager.allocateResultPath(
          operationId,
          name,
        );
        final size = await _textEngine.merge(
          inputPaths: paths,
          outputPath: outputPath,
          separator: separator,
          cancellationToken: context.cancellationToken,
          onProgress: context.progressSink,
        );
        return OperationExecution(
          outputs: [
            _artifact(
              outputPath,
              name,
              'text/plain',
              DetectedFileKind.plainText,
              size,
            ),
          ],
        );
      },
    );
  }

  OperationHandle _pdfOperation({
    required String operationId,
    required OperationKind kind,
    required List<FileDescriptor> inputs,
    required String suffix,
    required void Function(OperationProgress progress) onProgress,
    required Future<int> Function(
      List<String> paths,
      String output,
      OperationContext context,
    )
    execute,
  }) => _schedule(
    operationId: operationId,
    kind: kind,
    inputs: inputs,
    onProgress: onProgress,
    execute: (context) async {
      final minimum = kind == OperationKind.mergePdf ? 2 : 1;
      if (inputs.length < minimum) {
        throw AppFailure(
          FailureCode.invalidConfiguration,
          minimum == 2
              ? 'Select at least two PDFs.'
              : 'Select a PDF to continue.',
        );
      }
      final paths = <String>[];
      for (final input in inputs) {
        paths.add(
          (await _materializer.materialize(
            input,
            operationId: operationId,
            cancellationToken: context.cancellationToken,
            onProgress: context.progressSink,
          )).path,
        );
      }
      final name = _naming.forOperation(
        inputs.first.reference.displayName,
        suffix: suffix,
        extension: 'pdf',
      );
      final outputPath = await _tempManager.allocateResultPath(
        operationId,
        name,
      );
      final size = await execute(paths, outputPath, context);
      return OperationExecution(
        outputs: [
          _artifact(
            outputPath,
            name,
            'application/pdf',
            DetectedFileKind.pdf,
            size,
          ),
        ],
      );
    },
  );

  OperationHandle _schedule({
    required String operationId,
    required OperationKind kind,
    required List<FileDescriptor> inputs,
    required void Function(OperationProgress progress) onProgress,
    required Future<OperationExecution> Function(OperationContext context)
    execute,
  }) {
    final cancellationToken = CancellationToken();
    final operation = _ClosureOperation(
      kind: kind,
      estimateValue: OperationEstimate(
        units: inputs.length,
        warning: inputs.length >= _resourcePolicy.batchWarningCount
            ? 'This large batch will run one item at a time.'
            : null,
      ),
      executeCallback: execute,
    );
    final future = _queue.schedule(() async {
      await _history.start(
        id: operationId,
        kind: kind,
        inputCount: inputs.length,
        formatSummary: inputs
            .map((file) => file.format.kind.name)
            .toSet()
            .join(','),
      );
      final result = await _operationEngine.run(
        operation,
        OperationContext(
          operationId: operationId,
          cancellationToken: cancellationToken,
          tempLifecycle: _tempManager,
          progressSink: onProgress,
          resourcePolicy: _resourcePolicy,
        ),
      );
      await _history.finish(operationId, result);
      return result;
    });
    return OperationHandle(
      id: operationId,
      cancellationToken: cancellationToken,
      result: future,
    );
  }

  OutputArtifact _artifact(
    String path,
    String displayName,
    String mimeType,
    DetectedFileKind kind,
    int size,
  ) => OutputArtifact(
    id: _ids.next('output'),
    path: path,
    displayName: displayName,
    mimeType: mimeType,
    kind: kind,
    sizeBytes: size,
  );
}

final class _ClosureOperation implements FileOperation {
  const _ClosureOperation({
    required this.kind,
    required this.estimateValue,
    required this.executeCallback,
  });

  @override
  final OperationKind kind;
  final OperationEstimate estimateValue;
  final Future<OperationExecution> Function(OperationContext context)
  executeCallback;

  @override
  Future<OperationEstimate> estimate() async => estimateValue;

  @override
  Future<OperationExecution> execute(OperationContext context) =>
      executeCallback(context);

  @override
  Future<void> validate() async {}
}

String pBasename(String path) => path.split(Platform.pathSeparator).last;
