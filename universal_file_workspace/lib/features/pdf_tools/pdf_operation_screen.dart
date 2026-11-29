import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../app/dependencies.dart';
import '../../core/errors/app_failure.dart';
import '../../core/utils/page_range_parser.dart';
import '../../engines/pdf/pdf_engine.dart';
import '../../file_core/domain/file_models.dart';
import '../common/file_widgets.dart';
import '../operations/run_operation.dart';

final class PdfOperationScreen extends ConsumerStatefulWidget {
  const PdfOperationScreen({
    required this.kind,
    required this.inputs,
    super.key,
  });

  final OperationKind kind;
  final List<FileDescriptor> inputs;

  @override
  ConsumerState<PdfOperationScreen> createState() => _PdfOperationScreenState();
}

final class _PdfOperationScreenState extends ConsumerState<PdfOperationScreen> {
  late List<FileDescriptor> _inputs;
  final _range = TextEditingController();
  int? _pageCount;
  List<int> _pageOrder = [];
  int _rotation = 90;
  PdfImageOutputFormat _imageFormat = PdfImageOutputFormat.png;
  double _scale = 2;
  int _quality = 85;
  bool _loading = false;
  bool _running = false;

  @override
  void initState() {
    super.initState();
    _inputs = [...widget.inputs];
    if (widget.kind != OperationKind.mergePdf) _loadDocument();
  }

  Future<void> _loadDocument() async {
    setState(() => _loading = true);
    try {
      final local = await ref
          .read(workspaceServiceProvider)
          .materialize(_inputs.single);
      final info = await ref.read(pdfEngineProvider).inspect(local.localPath!);
      if (!mounted) return;
      setState(() {
        _pageCount = info.pageCount;
        _pageOrder = List.generate(info.pageCount, (index) => index + 1);
      });
    } on AppFailure catch (failure) {
      if (mounted) {
        ScaffoldMessenger.of(
          context,
        ).showSnackBar(SnackBar(content: Text(failure.message)));
      }
    } finally {
      if (mounted) setState(() => _loading = false);
    }
  }

  @override
  void dispose() {
    _range.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => Scaffold(
    appBar: AppBar(title: Text(_title)),
    body: _loading
        ? const Center(
            child: CircularProgressIndicator(semanticsLabel: 'Reading PDF'),
          )
        : ListView(
            padding: const EdgeInsets.all(16),
            children: [
              if (widget.kind == OperationKind.mergePdf) _mergeOrder(),
              if (widget.kind == OperationKind.extractPdfPages ||
                  widget.kind == OperationKind.rotatePdfPages ||
                  widget.kind == OperationKind.pdfToImages) ...[
                TextField(
                  controller: _range,
                  decoration: InputDecoration(
                    labelText: widget.kind == OperationKind.pdfToImages
                        ? 'Pages (blank means all)'
                        : 'Pages',
                    helperText: _pageCount == null
                        ? 'Use 1-3, 5, 8-10'
                        : '1–$_pageCount · use 1-3, 5, 8-10',
                  ),
                  keyboardType: TextInputType.text,
                ),
                const SizedBox(height: 16),
              ],
              if (widget.kind == OperationKind.reorderPdfPages) _reorderPages(),
              if (widget.kind == OperationKind.rotatePdfPages)
                DropdownButtonFormField<int>(
                  initialValue: _rotation,
                  decoration: const InputDecoration(
                    labelText: 'Rotate clockwise',
                  ),
                  items: const [
                    DropdownMenuItem(value: 90, child: Text('90°')),
                    DropdownMenuItem(value: 180, child: Text('180°')),
                    DropdownMenuItem(value: 270, child: Text('270°')),
                  ],
                  onChanged: (value) => setState(() => _rotation = value ?? 90),
                ),
              if (widget.kind == OperationKind.pdfToImages) ...[
                DropdownButtonFormField<PdfImageOutputFormat>(
                  initialValue: _imageFormat,
                  decoration: const InputDecoration(labelText: 'Output format'),
                  items: [
                    for (final value in PdfImageOutputFormat.values)
                      DropdownMenuItem(
                        value: value,
                        child: Text(value.name.toUpperCase()),
                      ),
                  ],
                  onChanged: (value) =>
                      setState(() => _imageFormat = value ?? _imageFormat),
                ),
                const SizedBox(height: 16),
                Text('Render scale: ${_scale.toStringAsFixed(1)}×'),
                Slider(
                  value: _scale,
                  min: 1,
                  max: 3,
                  divisions: 4,
                  label: '${_scale.toStringAsFixed(1)}×',
                  onChanged: (value) => setState(() => _scale = value),
                ),
                if (_imageFormat == PdfImageOutputFormat.jpeg) ...[
                  Text('JPEG quality: $_quality'),
                  Slider(
                    value: _quality.toDouble(),
                    min: 25,
                    max: 100,
                    divisions: 15,
                    onChanged: (value) =>
                        setState(() => _quality = value.round()),
                  ),
                ],
                const Text(
                  'Each page is generated sequentially to keep memory bounded. Results can be saved or shared individually.',
                ),
              ],
              const SizedBox(height: 24),
              FilledButton.icon(
                onPressed: _running || !_canRun ? null : _run,
                icon: const Icon(Icons.play_arrow),
                label: Text(_running ? 'Working…' : 'Start'),
              ),
            ],
          ),
  );

  String get _title => switch (widget.kind) {
    OperationKind.mergePdf => 'Merge PDFs',
    OperationKind.extractPdfPages => 'Extract PDF pages',
    OperationKind.reorderPdfPages => 'Reorder PDF pages',
    OperationKind.rotatePdfPages => 'Rotate PDF pages',
    OperationKind.pdfToImages => 'PDF to images',
    _ => 'PDF tool',
  };

  bool get _canRun {
    if (widget.kind == OperationKind.mergePdf) return _inputs.length >= 2;
    return _pageCount != null && _pageCount! > 0;
  }

  Widget _mergeOrder() => Column(
    crossAxisAlignment: CrossAxisAlignment.start,
    children: [
      Text('Document order', style: Theme.of(context).textTheme.titleMedium),
      const SizedBox(height: 8),
      SizedBox(
        height: (_inputs.length * 68).clamp(120, 420).toDouble(),
        child: ReorderableListView.builder(
          itemCount: _inputs.length,
          onReorderItem: (oldIndex, newIndex) {
            setState(() {
              _inputs.insert(newIndex, _inputs.removeAt(oldIndex));
            });
          },
          itemBuilder: (context, index) => FileListTile(
            key: ValueKey(_inputs[index].reference.id),
            file: _inputs[index],
            trailing: const Icon(Icons.drag_handle),
          ),
        ),
      ),
      const Text('Original PDFs are never modified.'),
    ],
  );

  Widget _reorderPages() => Column(
    crossAxisAlignment: CrossAxisAlignment.start,
    children: [
      const Text(
        'Drag pages into the desired order. Every page appears exactly once.',
      ),
      const SizedBox(height: 8),
      SizedBox(
        height: 420,
        child: ReorderableListView.builder(
          itemCount: _pageOrder.length,
          onReorderItem: (oldIndex, newIndex) {
            setState(() {
              _pageOrder.insert(newIndex, _pageOrder.removeAt(oldIndex));
            });
          },
          itemBuilder: (context, index) => ListTile(
            key: ValueKey(_pageOrder[index]),
            leading: const Icon(Icons.description_outlined),
            title: Text('Page ${_pageOrder[index]}'),
            trailing: const Icon(Icons.drag_handle),
          ),
        ),
      ),
    ],
  );

  List<int>? _selectedPages() {
    final pageCount = _pageCount;
    if (pageCount == null) return null;
    final raw = _range.text.trim();
    if (raw.isEmpty && widget.kind == OperationKind.pdfToImages) {
      return const [];
    }
    try {
      return const PageRangeParser().parse(raw, pageCount: pageCount);
    } on AppFailure catch (failure) {
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(SnackBar(content: Text(failure.message)));
      return null;
    }
  }

  Future<void> _run() async {
    final coordinator = ref.read(processingCoordinatorProvider);
    final pages =
        widget.kind == OperationKind.mergePdf ||
            widget.kind == OperationKind.reorderPdfPages
        ? const <int>[]
        : _selectedPages();
    if (pages == null) return;
    setState(() => _running = true);
    await runTrackedOperation(
      context: context,
      ref: ref,
      kind: widget.kind,
      start: (onProgress) => switch (widget.kind) {
        OperationKind.mergePdf => coordinator.mergePdfs(
          inputs: _inputs,
          onProgress: onProgress,
        ),
        OperationKind.extractPdfPages => coordinator.extractPdf(
          input: _inputs.single,
          pages: pages,
          onProgress: onProgress,
        ),
        OperationKind.reorderPdfPages => coordinator.reorderPdf(
          input: _inputs.single,
          pageOrder: _pageOrder,
          onProgress: onProgress,
        ),
        OperationKind.rotatePdfPages => coordinator.rotatePdf(
          input: _inputs.single,
          rotations: {for (final page in pages) page: _rotation},
          onProgress: onProgress,
        ),
        OperationKind.pdfToImages => coordinator.pdfToImages(
          input: _inputs.single,
          pages: pages,
          format: _imageFormat,
          scale: _scale,
          jpegQuality: _quality,
          onProgress: onProgress,
        ),
        _ => throw StateError('Unsupported PDF operation'),
      },
    );
    if (mounted) setState(() => _running = false);
  }
}
