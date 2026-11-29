import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../app/dependencies.dart';
import '../../engines/image/image_engine.dart';
import '../../file_core/domain/file_models.dart';
import '../settings/settings_controller.dart';
import '../common/file_widgets.dart';
import '../operations/run_operation.dart';

final class ImagesToPdfScreen extends ConsumerStatefulWidget {
  const ImagesToPdfScreen({required this.inputs, super.key});

  final List<FileDescriptor> inputs;

  @override
  ConsumerState<ImagesToPdfScreen> createState() => _ImagesToPdfScreenState();
}

final class _ImagesToPdfScreenState extends ConsumerState<ImagesToPdfScreen> {
  late List<FileDescriptor> _inputs;
  PdfImagePageSize _pageSize = PdfImagePageSize.a4;
  PdfImageOrientation _orientation = PdfImageOrientation.auto;
  PdfImageMargin _margin = PdfImageMargin.small;
  PdfImageFit _fit = PdfImageFit.contain;
  bool _running = false;

  @override
  void initState() {
    super.initState();
    _inputs = [...widget.inputs];
    final setting = ref
        .read(settingsControllerProvider)
        .value
        ?.defaultPdfPageSize;
    _pageSize = PdfImagePageSize.values.firstWhere(
      (value) => value.name == setting,
      orElse: () => PdfImagePageSize.a4,
    );
  }

  @override
  Widget build(BuildContext context) => Scaffold(
    appBar: AppBar(title: const Text('Images to PDF')),
    body: ListView(
      padding: const EdgeInsets.all(16),
      children: [
        Text('Page order', style: Theme.of(context).textTheme.titleMedium),
        const SizedBox(height: 8),
        SizedBox(
          height: (_inputs.length * 68).clamp(90, 340).toDouble(),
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
        const SizedBox(height: 16),
        _EnumField<PdfImagePageSize>(
          label: 'Page size',
          value: _pageSize,
          values: PdfImagePageSize.values,
          onChanged: (value) => setState(() => _pageSize = value),
        ),
        const SizedBox(height: 12),
        _EnumField<PdfImageOrientation>(
          label: 'Orientation',
          value: _orientation,
          values: PdfImageOrientation.values,
          onChanged: (value) => setState(() => _orientation = value),
        ),
        const SizedBox(height: 12),
        _EnumField<PdfImageMargin>(
          label: 'Margins',
          value: _margin,
          values: PdfImageMargin.values,
          onChanged: (value) => setState(() => _margin = value),
        ),
        const SizedBox(height: 12),
        _EnumField<PdfImageFit>(
          label: 'Image fitting',
          value: _fit,
          values: PdfImageFit.values,
          onChanged: (value) => setState(() => _fit = value),
        ),
        if (_fit == PdfImageFit.cover)
          const Padding(
            padding: EdgeInsets.only(top: 12),
            child: Text('Cover fills the page and may crop image edges.'),
          ),
        const SizedBox(height: 24),
        FilledButton.icon(
          onPressed: _running || _inputs.isEmpty ? null : _run,
          icon: const Icon(Icons.picture_as_pdf_outlined),
          label: Text(_running ? 'Creating…' : 'Create PDF'),
        ),
      ],
    ),
  );

  Future<void> _run() async {
    setState(() => _running = true);
    await runTrackedOperation(
      context: context,
      ref: ref,
      kind: OperationKind.imagesToPdf,
      start: (onProgress) => ref
          .read(processingCoordinatorProvider)
          .imagesToPdf(
            inputs: _inputs,
            config: ImagesToPdfConfig(
              pageSize: _pageSize,
              orientation: _orientation,
              margin: _margin,
              fit: _fit,
            ),
            onProgress: onProgress,
          ),
    );
    if (mounted) setState(() => _running = false);
  }
}

final class _EnumField<T extends Enum> extends StatelessWidget {
  const _EnumField({
    required this.label,
    required this.value,
    required this.values,
    required this.onChanged,
  });

  final String label;
  final T value;
  final List<T> values;
  final ValueChanged<T> onChanged;

  @override
  Widget build(BuildContext context) => DropdownButtonFormField<T>(
    initialValue: value,
    decoration: InputDecoration(labelText: label),
    items: [
      for (final item in values)
        DropdownMenuItem(value: item, child: Text(item.name)),
    ],
    onChanged: (item) {
      if (item != null) onChanged(item);
    },
  );
}
