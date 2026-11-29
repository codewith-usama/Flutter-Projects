import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../app/dependencies.dart';
import '../../file_core/domain/file_models.dart';
import '../common/file_widgets.dart';
import '../image_tools/image_operation_screen.dart';
import '../image_tools/images_to_pdf_screen.dart';
import '../pdf_tools/pdf_operation_screen.dart';
import '../text_tools/merge_text_screen.dart';
import '../text_tools/text_editor_screen.dart';
import '../workspace/file_action_screen.dart';
import '../workspace/file_details_screen.dart';

final class HomeScreen extends ConsumerStatefulWidget {
  const HomeScreen({super.key});

  @override
  ConsumerState<HomeScreen> createState() => _HomeScreenState();
}

final class _HomeScreenState extends ConsumerState<HomeScreen> {
  bool _picking = false;

  @override
  Widget build(BuildContext context) {
    final recents = ref.watch(recentFilesProvider);
    return CustomScrollView(
      slivers: [
        const SliverAppBar.large(title: Text('FileWorkbench')),
        SliverPadding(
          padding: const EdgeInsets.fromLTRB(16, 0, 16, 24),
          sliver: SliverList.list(
            children: [
              Text(
                'Private file tools, on your device',
                style: Theme.of(context).textTheme.titleMedium,
              ),
              const SizedBox(height: 20),
              _primaryActions(),
              const SizedBox(height: 28),
              Text(
                'Quick workflows',
                style: Theme.of(context).textTheme.titleLarge,
              ),
              const SizedBox(height: 12),
              _quickWorkflows(),
              const SizedBox(height: 28),
              Text('Recent', style: Theme.of(context).textTheme.titleLarge),
              const SizedBox(height: 8),
              recents.when(
                loading: () => const Padding(
                  padding: EdgeInsets.all(24),
                  child: Center(child: CircularProgressIndicator()),
                ),
                error: (error, stackTrace) => const Card(
                  child: Padding(
                    padding: EdgeInsets.all(20),
                    child: Text(
                      'The local recent-file list could not be loaded.',
                    ),
                  ),
                ),
                data: (files) => _recentFiles(files.take(5).toList()),
              ),
            ],
          ),
        ),
      ],
    );
  }

  Widget _primaryActions() => LayoutBuilder(
    builder: (context, constraints) {
      final vertical = constraints.maxWidth < 430;
      final buttons = [
        FilledButton.icon(
          onPressed: _picking ? null : _openOne,
          icon: const Icon(Icons.file_open_outlined),
          label: const Text('Open file'),
        ),
        OutlinedButton.icon(
          onPressed: _picking ? null : _openMultiple,
          icon: const Icon(Icons.library_add_outlined),
          label: const Text('Select multiple'),
        ),
      ];
      if (vertical) {
        return Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [buttons.first, const SizedBox(height: 10), buttons.last],
        );
      }
      return Row(
        children: [
          Expanded(child: buttons.first),
          const SizedBox(width: 12),
          Expanded(child: buttons.last),
        ],
      );
    },
  );

  Widget _quickWorkflows() {
    const workflows = [
      (Icons.picture_as_pdf_outlined, 'Images → PDF', _Workflow.imagesToPdf),
      (Icons.merge_type, 'Merge PDFs', _Workflow.mergePdfs),
      (Icons.transform, 'Image Converter', _Workflow.imageConverter),
      (Icons.image_outlined, 'PDF → Images', _Workflow.pdfToImages),
      (Icons.text_snippet_outlined, 'Text → PDF', _Workflow.textToPdf),
    ];
    return GridView.builder(
      shrinkWrap: true,
      physics: const NeverScrollableScrollPhysics(),
      gridDelegate: const SliverGridDelegateWithMaxCrossAxisExtent(
        maxCrossAxisExtent: 230,
        mainAxisExtent: 88,
        crossAxisSpacing: 10,
        mainAxisSpacing: 10,
      ),
      itemCount: workflows.length,
      itemBuilder: (context, index) {
        final item = workflows[index];
        return OutlinedButton.icon(
          onPressed: _picking ? null : () => _startWorkflow(item.$3),
          icon: Icon(item.$1),
          label: Text(item.$2, textAlign: TextAlign.center),
        );
      },
    );
  }

  Widget _recentFiles(List<FileDescriptor> files) {
    if (files.isEmpty) {
      return const Card(
        child: Padding(
          padding: EdgeInsets.all(24),
          child: Column(
            children: [
              Icon(Icons.folder_open_outlined, size: 40),
              SizedBox(height: 12),
              Text('No recent files'),
              SizedBox(height: 4),
              Text('Open a file or start a workflow to begin.'),
            ],
          ),
        ),
      );
    }
    return Card(
      clipBehavior: Clip.antiAlias,
      child: Column(
        children: [
          for (final file in files)
            FileListTile(
              file: file,
              onTap: () => _push(FileActionScreen(file: file)),
              trailing: file.accessExpired
                  ? PopupMenuButton<_ExpiredAction>(
                      tooltip: 'Access options',
                      onSelected: (action) => _handleExpired(file, action),
                      itemBuilder: (context) => const [
                        PopupMenuItem(
                          value: _ExpiredAction.reselect,
                          child: Text('Re-select'),
                        ),
                        PopupMenuItem(
                          value: _ExpiredAction.remove,
                          child: Text('Remove'),
                        ),
                      ],
                    )
                  : PopupMenuButton<_RecentAction>(
                      tooltip: 'File options',
                      icon: Icon(
                        file.reference.sourceKind == FileSourceKind.generated
                            ? Icons.auto_awesome_outlined
                            : Icons.more_vert,
                      ),
                      onSelected: (action) => _handleRecent(file, action),
                      itemBuilder: (context) => const [
                        PopupMenuItem(
                          value: _RecentAction.open,
                          child: Text('Open actions'),
                        ),
                        PopupMenuItem(
                          value: _RecentAction.details,
                          child: Text('Details'),
                        ),
                        PopupMenuItem(
                          value: _RecentAction.remove,
                          child: Text('Remove from recents'),
                        ),
                      ],
                    ),
            ),
        ],
      ),
    );
  }

  Future<void> _openOne() async {
    final files = await _pick(multiple: false);
    if (files.isNotEmpty) await _push(FileActionScreen(file: files.single));
  }

  Future<void> _openMultiple() async {
    final files = await _pick(multiple: true);
    if (files.isEmpty || !mounted) return;
    final capabilities = ref
        .read(capabilityResolverProvider)
        .resolveSelection(files);
    if (capabilities.contains(FileCapability.imagesToPdf)) {
      await _push(ImagesToPdfScreen(inputs: files));
    } else if (capabilities.contains(FileCapability.mergePdf)) {
      await _push(
        PdfOperationScreen(kind: OperationKind.mergePdf, inputs: files),
      );
    } else if (capabilities.contains(FileCapability.mergeText)) {
      await _push(MergeTextScreen(inputs: files));
    } else {
      _message('Choose files of one supported type: images, PDFs, or text.');
    }
  }

  Future<void> _startWorkflow(_Workflow workflow) async {
    final (mimeTypes, multiple) = switch (workflow) {
      _Workflow.imagesToPdf ||
      _Workflow.imageConverter => (<String>['image/*'], true),
      _Workflow.mergePdfs => (<String>['application/pdf'], true),
      _Workflow.pdfToImages => (<String>['application/pdf'], false),
      _Workflow.textToPdf => (<String>['text/plain', 'text/markdown'], false),
    };
    final files = await _pick(multiple: multiple, mimeTypes: mimeTypes);
    if (files.isEmpty || !mounted) return;
    final valid = switch (workflow) {
      _Workflow.imagesToPdf || _Workflow.imageConverter =>
        files
            .where((file) => file.format.isImage && !file.format.isAnimated)
            .toList(),
      _Workflow.mergePdfs || _Workflow.pdfToImages =>
        files
            .where((file) => file.format.kind == DetectedFileKind.pdf)
            .toList(),
      _Workflow.textToPdf => files.where((file) => file.format.isText).toList(),
    };
    if (valid.length != files.length) {
      _message('One or more selected files did not match the required format.');
      return;
    }
    switch (workflow) {
      case _Workflow.imagesToPdf:
        await _push(ImagesToPdfScreen(inputs: valid));
      case _Workflow.mergePdfs:
        if (valid.length < 2) {
          _message('Select at least two PDFs to merge.');
        } else {
          await _push(
            PdfOperationScreen(kind: OperationKind.mergePdf, inputs: valid),
          );
        }
      case _Workflow.imageConverter:
        await _push(
          ImageOperationScreen(inputs: valid, kind: OperationKind.convertImage),
        );
      case _Workflow.pdfToImages:
        await _push(
          PdfOperationScreen(kind: OperationKind.pdfToImages, inputs: valid),
        );
      case _Workflow.textToPdf:
        await _push(TextEditorScreen(file: valid.single));
    }
  }

  Future<List<FileDescriptor>> _pick({
    required bool multiple,
    List<String> mimeTypes = const ['*/*'],
  }) async {
    setState(() => _picking = true);
    try {
      return await ref
          .read(workspaceServiceProvider)
          .pick(multiple: multiple, mimeTypes: mimeTypes);
    } catch (_) {
      if (mounted) {
        _message('The system file picker could not complete the request.');
      }
      return const [];
    } finally {
      if (mounted) setState(() => _picking = false);
    }
  }

  Future<void> _handleExpired(
    FileDescriptor file,
    _ExpiredAction action,
  ) async {
    switch (action) {
      case _ExpiredAction.reselect:
        final replacement = await _pick(
          multiple: false,
          mimeTypes: [file.format.mime],
        );
        if (replacement.isNotEmpty) {
          await ref.read(workspaceServiceProvider).remove(file);
        }
      case _ExpiredAction.remove:
        await ref.read(workspaceServiceProvider).remove(file);
    }
  }

  Future<void> _handleRecent(FileDescriptor file, _RecentAction action) async {
    switch (action) {
      case _RecentAction.open:
        await _push(FileActionScreen(file: file));
      case _RecentAction.details:
        await _push(FileDetailsScreen(file: file));
      case _RecentAction.remove:
        await ref.read(workspaceServiceProvider).remove(file);
    }
  }

  Future<void> _push(Widget screen) async {
    if (!mounted) return;
    await Navigator.of(
      context,
    ).push(MaterialPageRoute<void>(builder: (_) => screen));
  }

  void _message(String message) {
    if (mounted) {
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(SnackBar(content: Text(message)));
    }
  }
}

enum _Workflow {
  imagesToPdf,
  mergePdfs,
  imageConverter,
  pdfToImages,
  textToPdf,
}

enum _ExpiredAction { reselect, remove }

enum _RecentAction { open, details, remove }
