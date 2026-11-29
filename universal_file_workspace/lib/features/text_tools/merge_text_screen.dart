import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../app/dependencies.dart';
import '../../file_core/domain/file_models.dart';
import '../common/file_widgets.dart';
import '../operations/run_operation.dart';

enum _SeparatorKind { newline, blankLine, custom }

final class MergeTextScreen extends ConsumerStatefulWidget {
  const MergeTextScreen({required this.inputs, super.key});

  final List<FileDescriptor> inputs;

  @override
  ConsumerState<MergeTextScreen> createState() => _MergeTextScreenState();
}

final class _MergeTextScreenState extends ConsumerState<MergeTextScreen> {
  late List<FileDescriptor> _inputs;
  _SeparatorKind _separator = _SeparatorKind.blankLine;
  final _customSeparator = TextEditingController(text: '---');
  bool _running = false;

  @override
  void initState() {
    super.initState();
    _inputs = [...widget.inputs];
  }

  @override
  void dispose() {
    _customSeparator.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => Scaffold(
    appBar: AppBar(title: const Text('Merge text files')),
    body: ListView(
      padding: const EdgeInsets.all(16),
      children: [
        Text('File order', style: Theme.of(context).textTheme.titleMedium),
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
        const SizedBox(height: 16),
        DropdownButtonFormField<_SeparatorKind>(
          initialValue: _separator,
          decoration: const InputDecoration(labelText: 'Separator'),
          items: const [
            DropdownMenuItem(
              value: _SeparatorKind.newline,
              child: Text('New line'),
            ),
            DropdownMenuItem(
              value: _SeparatorKind.blankLine,
              child: Text('Blank line'),
            ),
            DropdownMenuItem(
              value: _SeparatorKind.custom,
              child: Text('Custom'),
            ),
          ],
          onChanged: (value) =>
              setState(() => _separator = value ?? _separator),
        ),
        if (_separator == _SeparatorKind.custom) ...[
          const SizedBox(height: 12),
          TextField(
            controller: _customSeparator,
            maxLength: 100,
            decoration: const InputDecoration(labelText: 'Custom separator'),
          ),
        ],
        const SizedBox(height: 24),
        FilledButton.icon(
          onPressed: _inputs.length < 2 || _running ? null : _run,
          icon: const Icon(Icons.merge_type),
          label: Text(_running ? 'Merging…' : 'Merge text'),
        ),
      ],
    ),
  );

  String get _separatorText => switch (_separator) {
    _SeparatorKind.newline => '\n',
    _SeparatorKind.blankLine => '\n\n',
    _SeparatorKind.custom => '\n${_customSeparator.text}\n',
  };

  Future<void> _run() async {
    setState(() => _running = true);
    await runTrackedOperation(
      context: context,
      ref: ref,
      kind: OperationKind.mergeText,
      start: (onProgress) => ref
          .read(processingCoordinatorProvider)
          .mergeText(
            inputs: _inputs,
            separator: _separatorText,
            onProgress: onProgress,
          ),
    );
    if (mounted) setState(() => _running = false);
  }
}
