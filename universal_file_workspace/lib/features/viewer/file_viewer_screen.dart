import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:pdfrx/pdfrx.dart';

import '../../app/dependencies.dart';
import '../../file_core/domain/file_models.dart';

final class FileViewerScreen extends ConsumerStatefulWidget {
  const FileViewerScreen({required this.file, super.key});

  final FileDescriptor file;

  @override
  ConsumerState<FileViewerScreen> createState() => _FileViewerScreenState();
}

final class _FileViewerScreenState extends ConsumerState<FileViewerScreen> {
  late final Future<FileDescriptor> _localFile;
  int? _pdfPage;
  int? _pdfPageCount;

  @override
  void initState() {
    super.initState();
    _localFile = ref.read(workspaceServiceProvider).materialize(widget.file);
  }

  @override
  Widget build(BuildContext context) => Scaffold(
    appBar: AppBar(title: Text(widget.file.reference.displayName)),
    body: FutureBuilder<FileDescriptor>(
      future: _localFile,
      builder: (context, snapshot) {
        if (snapshot.hasError) {
          return const Center(
            child: Padding(
              padding: EdgeInsets.all(24),
              child: Text(
                'This file could not be opened. Access may have expired or the file may be malformed.',
              ),
            ),
          );
        }
        final file = snapshot.data;
        if (file?.localPath == null) {
          return const Center(
            child: CircularProgressIndicator(semanticsLabel: 'Opening file'),
          );
        }
        return switch (file!.format.kind) {
          DetectedFileKind.pdf => Stack(
            children: [
              PdfViewer.file(
                file.localPath!,
                params: PdfViewerParams(
                  limitRenderingCache: true,
                  maxImageBytesCachedOnMemory: 64 * 1024 * 1024,
                  forceEnableTextSemantics: true,
                  onViewerReady: (document, controller) {
                    if (!mounted) return;
                    setState(() {
                      _pdfPageCount = document.pages.length;
                      _pdfPage = controller.pageNumber ?? 1;
                    });
                  },
                  onPageChanged: (pageNumber) {
                    if (!mounted || pageNumber == null) return;
                    setState(() => _pdfPage = pageNumber);
                  },
                ),
              ),
              if (_pdfPage != null && _pdfPageCount != null)
                Positioned(
                  left: 0,
                  right: 0,
                  bottom: 16,
                  child: Center(
                    child: Semantics(
                      liveRegion: true,
                      label: 'Page $_pdfPage of $_pdfPageCount',
                      child: Material(
                        color: Theme.of(context)
                            .colorScheme
                            .surfaceContainerHigh
                            .withValues(alpha: 0.94),
                        borderRadius: BorderRadius.circular(20),
                        child: Padding(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 14,
                            vertical: 8,
                          ),
                          child: Text('Page $_pdfPage / $_pdfPageCount'),
                        ),
                      ),
                    ),
                  ),
                ),
            ],
          ),
          DetectedFileKind.jpeg ||
          DetectedFileKind.png ||
          DetectedFileKind.webp => ColoredBox(
            color: Theme.of(context).colorScheme.surfaceContainerLowest,
            child: InteractiveViewer(
              minScale: 0.5,
              maxScale: 5,
              child: Center(
                child: Image.file(
                  File(file.localPath!),
                  fit: BoxFit.contain,
                  errorBuilder: (context, error, stackTrace) =>
                      const Text('The image is malformed or unsupported.'),
                ),
              ),
            ),
          ),
          _ => const Center(
            child: Text('Preview is not available for this file.'),
          ),
        };
      },
    ),
  );
}
