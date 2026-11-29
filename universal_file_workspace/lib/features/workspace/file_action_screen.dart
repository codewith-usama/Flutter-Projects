import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../app/dependencies.dart';
import '../../file_core/domain/file_models.dart';
import '../../processing/domain/operation_models.dart';
import '../common/file_widgets.dart';
import '../image_tools/image_operation_screen.dart';
import '../image_tools/images_to_pdf_screen.dart';
import '../pdf_tools/pdf_operation_screen.dart';
import '../text_tools/merge_text_screen.dart';
import '../text_tools/text_editor_screen.dart';
import '../viewer/file_viewer_screen.dart';
import 'file_details_screen.dart';

final class FileActionScreen extends ConsumerWidget {
  const FileActionScreen({required this.file, super.key});

  final FileDescriptor file;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final capabilities = ref.watch(capabilityResolverProvider).resolve(file);
    return Scaffold(
      appBar: AppBar(title: const Text('File actions')),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          Center(child: Icon(iconForFile(file.format.kind), size: 56)),
          const SizedBox(height: 12),
          Text(
            file.reference.displayName,
            textAlign: TextAlign.center,
            maxLines: 3,
            overflow: TextOverflow.ellipsis,
            style: Theme.of(context).textTheme.titleLarge,
          ),
          const SizedBox(height: 6),
          Text(
            labelForKind(file.format.kind),
            textAlign: TextAlign.center,
            style: Theme.of(context).textTheme.bodyMedium,
          ),
          if (file.format.isAnimated)
            const Padding(
              padding: EdgeInsets.only(top: 12),
              child: Card(
                child: Padding(
                  padding: EdgeInsets.all(16),
                  child: Text(
                    'This is an animated image. Conversion is disabled because Phase 1 will not silently flatten animation.',
                  ),
                ),
              ),
            ),
          const SizedBox(height: 24),
          Text(
            'Available actions',
            style: Theme.of(context).textTheme.titleMedium,
          ),
          const SizedBox(height: 8),
          GridView.builder(
            shrinkWrap: true,
            physics: const NeverScrollableScrollPhysics(),
            gridDelegate: const SliverGridDelegateWithMaxCrossAxisExtent(
              maxCrossAxisExtent: 260,
              mainAxisExtent: 76,
              crossAxisSpacing: 8,
              mainAxisSpacing: 8,
            ),
            itemCount: capabilities.length,
            itemBuilder: (context, index) {
              final capability = capabilities.elementAt(index);
              return OutlinedButton.icon(
                onPressed: () => _open(context, ref, capability),
                icon: Icon(_icon(capability)),
                label: Text(_label(capability), textAlign: TextAlign.center),
              );
            },
          ),
          if (capabilities.length <= 2)
            const Padding(
              padding: EdgeInsets.only(top: 24),
              child: Text(
                'This file type is not supported for transformation. Details and safe sharing remain available.',
                textAlign: TextAlign.center,
              ),
            ),
        ],
      ),
    );
  }

  Future<void> _open(
    BuildContext context,
    WidgetRef ref,
    FileCapability capability,
  ) async {
    Widget? destination;
    switch (capability) {
      case FileCapability.view:
        destination = file.format.isText
            ? TextEditorScreen(file: file)
            : FileViewerScreen(file: file);
      case FileCapability.details:
        destination = FileDetailsScreen(file: file);
      case FileCapability.convertImage:
        destination = ImageOperationScreen(
          inputs: [file],
          kind: OperationKind.convertImage,
        );
      case FileCapability.resizeImage:
        destination = ImageOperationScreen(
          inputs: [file],
          kind: OperationKind.resizeImage,
        );
      case FileCapability.compressImage:
        destination = ImageOperationScreen(
          inputs: [file],
          kind: OperationKind.compressImage,
        );
      case FileCapability.rotateImage:
        destination = ImageOperationScreen(
          inputs: [file],
          kind: OperationKind.rotateImage,
        );
      case FileCapability.imagesToPdf:
        destination = ImagesToPdfScreen(inputs: [file]);
      case FileCapability.extractPdfPages:
        destination = PdfOperationScreen(
          kind: OperationKind.extractPdfPages,
          inputs: [file],
        );
      case FileCapability.reorderPdfPages:
        destination = PdfOperationScreen(
          kind: OperationKind.reorderPdfPages,
          inputs: [file],
        );
      case FileCapability.rotatePdfPages:
        destination = PdfOperationScreen(
          kind: OperationKind.rotatePdfPages,
          inputs: [file],
        );
      case FileCapability.pdfToImages:
        destination = PdfOperationScreen(
          kind: OperationKind.pdfToImages,
          inputs: [file],
        );
      case FileCapability.editText:
      case FileCapability.textToPdf:
        destination = TextEditorScreen(file: file);
      case FileCapability.mergePdf:
        final picked = await ref
            .read(workspaceServiceProvider)
            .pick(multiple: true, mimeTypes: const ['application/pdf']);
        final inputs = _unique([
          file,
          ...picked,
        ]).where((item) => item.format.kind == DetectedFileKind.pdf).toList();
        if (inputs.length >= 2) {
          destination = PdfOperationScreen(
            kind: OperationKind.mergePdf,
            inputs: inputs,
          );
        } else if (context.mounted) {
          _message(context, 'Select at least one additional valid PDF.');
        }
      case FileCapability.mergeText:
        final picked = await ref
            .read(workspaceServiceProvider)
            .pick(
              multiple: true,
              mimeTypes: const ['text/plain', 'text/markdown'],
            );
        final inputs = _unique([
          file,
          ...picked,
        ]).where((item) => item.format.isText).toList();
        if (inputs.length >= 2) {
          destination = MergeTextScreen(inputs: inputs);
        } else if (context.mounted) {
          _message(context, 'Select at least one additional text file.');
        }
      case FileCapability.share:
        final local = await ref
            .read(workspaceServiceProvider)
            .materialize(file);
        await ref.read(artifactServiceProvider).share([
          OutputArtifact(
            id: file.reference.id,
            path: local.localPath!,
            displayName: file.reference.displayName,
            mimeType: file.format.mime,
            kind: file.format.kind,
            sizeBytes: file.reference.sizeBytes,
          ),
        ]);
    }
    if (destination != null && context.mounted) {
      await Navigator.of(
        context,
      ).push(MaterialPageRoute<void>(builder: (_) => destination!));
    }
  }

  List<FileDescriptor> _unique(List<FileDescriptor> files) {
    final uris = <String>{};
    return [
      for (final file in files)
        if (uris.add(file.reference.uri)) file,
    ];
  }

  void _message(BuildContext context, String message) {
    ScaffoldMessenger.of(
      context,
    ).showSnackBar(SnackBar(content: Text(message)));
  }

  String _label(FileCapability capability) => switch (capability) {
    FileCapability.view => 'View',
    FileCapability.details => 'Details',
    FileCapability.convertImage => 'Convert image',
    FileCapability.resizeImage => 'Resize',
    FileCapability.compressImage => 'Compress',
    FileCapability.rotateImage => 'Rotate image',
    FileCapability.imagesToPdf => 'Create PDF',
    FileCapability.pdfToImages => 'PDF to images',
    FileCapability.mergePdf => 'Merge with PDFs',
    FileCapability.extractPdfPages => 'Extract pages',
    FileCapability.reorderPdfPages => 'Reorder pages',
    FileCapability.rotatePdfPages => 'Rotate pages',
    FileCapability.editText => 'Edit text',
    FileCapability.textToPdf => 'Text to PDF',
    FileCapability.mergeText => 'Merge text',
    FileCapability.share => 'Share',
  };

  IconData _icon(FileCapability capability) => switch (capability) {
    FileCapability.view => Icons.visibility_outlined,
    FileCapability.details => Icons.info_outline,
    FileCapability.convertImage => Icons.transform,
    FileCapability.resizeImage => Icons.aspect_ratio,
    FileCapability.compressImage => Icons.compress,
    FileCapability.rotateImage ||
    FileCapability.rotatePdfPages => Icons.rotate_right,
    FileCapability.imagesToPdf ||
    FileCapability.textToPdf => Icons.picture_as_pdf_outlined,
    FileCapability.pdfToImages => Icons.image_outlined,
    FileCapability.mergePdf || FileCapability.mergeText => Icons.merge_type,
    FileCapability.extractPdfPages => Icons.content_cut,
    FileCapability.reorderPdfPages => Icons.reorder,
    FileCapability.editText => Icons.edit_outlined,
    FileCapability.share => Icons.share_outlined,
  };
}
