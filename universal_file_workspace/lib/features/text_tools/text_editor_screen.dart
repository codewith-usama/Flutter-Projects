import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../app/dependencies.dart';
import '../../core/resource_policy/resource_policy.dart';
import '../../engines/text/text_engine.dart';
import '../../file_core/domain/file_models.dart';
import '../../processing/domain/operation_models.dart';
import '../operations/run_operation.dart';

final class TextEditorScreen extends ConsumerStatefulWidget {
  const TextEditorScreen({required this.file, super.key});

  final FileDescriptor file;

  @override
  ConsumerState<TextEditorScreen> createState() => _TextEditorScreenState();
}

final class _TextEditorScreenState extends ConsumerState<TextEditorScreen> {
  final _controller = TextEditingController();
  final _search = TextEditingController();
  String _original = '';
  TextEncodingKind _encoding = TextEncodingKind.utf8;
  TextLoadMode _mode = TextLoadMode.editable;
  Object? _error;
  bool _loading = true;
  bool _running = false;
  bool _allowPop = false;

  bool get _dirty => _controller.text != _original;

  @override
  void initState() {
    super.initState();
    _controller.addListener(_onTextChanged);
    _search.addListener(_onTextChanged);
    _load();
  }

  Future<void> _load() async {
    final size = widget.file.reference.sizeBytes ?? 0;
    _mode = ref.read(resourcePolicyProvider).textModeFor(size);
    if (_mode == TextLoadMode.unsupported) {
      setState(() => _loading = false);
      return;
    }
    try {
      final local = widget.file.hasReadableLocalFile
          ? widget.file
          : await ref.read(workspaceServiceProvider).materialize(widget.file);
      final decoded = await ref
          .read(textFileLoaderProvider)
          .call(local.localPath!);
      _original = decoded.text;
      _encoding = decoded.encoding;
      _controller.text = decoded.text;
    } catch (error) {
      _error = error;
    } finally {
      if (mounted) setState(() => _loading = false);
    }
  }

  void _onTextChanged() {
    if (mounted) setState(() {});
  }

  @override
  void dispose() {
    _controller
      ..removeListener(_onTextChanged)
      ..dispose();
    _search
      ..removeListener(_onTextChanged)
      ..dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final counts = const TextAnalysis().count(_controller.text);
    final matches = const TextAnalysis()
        .find(_controller.text, _search.text)
        .length;
    return PopScope(
      canPop: _allowPop || !_dirty,
      onPopInvokedWithResult: (didPop, result) async {
        if (didPop || !_dirty) return;
        final discard = await showDialog<bool>(
          context: context,
          builder: (context) => AlertDialog(
            title: const Text('Discard unsaved changes?'),
            content: const Text('The original file has not been modified.'),
            actions: [
              TextButton(
                onPressed: () => Navigator.pop(context, false),
                child: const Text('Keep editing'),
              ),
              FilledButton(
                onPressed: () => Navigator.pop(context, true),
                child: const Text('Discard'),
              ),
            ],
          ),
        );
        if (discard == true && context.mounted) {
          setState(() => _allowPop = true);
          Navigator.of(context).pop();
        }
      },
      child: Scaffold(
        appBar: AppBar(
          title: Row(
            children: [
              Expanded(child: Text(widget.file.reference.displayName)),
              if (_dirty)
                const Tooltip(
                  message: 'Unsaved changes',
                  child: Icon(Icons.circle, size: 10),
                ),
            ],
          ),
          actions: [
            IconButton(
              tooltip: 'Save as',
              onPressed: _mode == TextLoadMode.editable && !_running
                  ? _saveAs
                  : null,
              icon: const Icon(Icons.save_as_outlined),
            ),
            IconButton(
              tooltip: 'Export as PDF',
              onPressed: _loading || _running ? null : _toPdf,
              icon: const Icon(Icons.picture_as_pdf_outlined),
            ),
          ],
        ),
        body: _body(counts, matches),
      ),
    );
  }

  Widget _body(TextCounts counts, int matches) {
    if (_loading) {
      return const Center(
        child: CircularProgressIndicator(semanticsLabel: 'Opening text'),
      );
    }
    if (_error != null) {
      return const Center(
        child: Padding(
          padding: EdgeInsets.all(24),
          child: Text(
            'This file uses an unsupported or malformed text encoding. The original bytes were preserved.',
          ),
        ),
      );
    }
    if (_mode == TextLoadMode.unsupported) {
      return const Center(
        child: Padding(
          padding: EdgeInsets.all(24),
          child: Text(
            'This text file is too large to open safely on this device.',
          ),
        ),
      );
    }
    return Column(
      children: [
        Padding(
          padding: const EdgeInsets.fromLTRB(12, 8, 12, 8),
          child: TextField(
            controller: _search,
            decoration: InputDecoration(
              labelText: 'Search',
              prefixIcon: const Icon(Icons.search),
              suffixText: _search.text.isEmpty ? null : '$matches matches',
            ),
          ),
        ),
        if (_mode == TextLoadMode.viewOnly)
          const MaterialBanner(
            content: Text(
              'Large file: view-only mode protects memory and prevents accidental corruption.',
            ),
            actions: [SizedBox.shrink()],
          ),
        Expanded(
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 12),
            child: TextField(
              controller: _controller,
              readOnly: _mode != TextLoadMode.editable,
              maxLines: null,
              expands: true,
              textAlignVertical: TextAlignVertical.top,
              decoration: const InputDecoration(
                border: OutlineInputBorder(),
                contentPadding: EdgeInsets.all(12),
              ),
            ),
          ),
        ),
        Padding(
          padding: const EdgeInsets.all(12),
          child: Row(
            children: [
              Expanded(
                child: Text(
                  '${counts.lines} lines · ${counts.words} words · ${counts.characters} characters',
                ),
              ),
              Text(_encoding.name),
            ],
          ),
        ),
      ],
    );
  }

  Future<void> _saveAs() async {
    setState(() => _running = true);
    final result = await runTrackedOperation(
      context: context,
      ref: ref,
      kind: OperationKind.saveText,
      start: (onProgress) => ref
          .read(processingCoordinatorProvider)
          .saveText(
            source: widget.file,
            text: _controller.text,
            encoding: _encoding,
            onProgress: onProgress,
          ),
    );
    if (result.status == OperationStatus.success) _original = _controller.text;
    if (mounted) setState(() => _running = false);
  }

  Future<void> _toPdf() async {
    setState(() => _running = true);
    await runTrackedOperation(
      context: context,
      ref: ref,
      kind: OperationKind.textToPdf,
      start: (onProgress) => ref
          .read(processingCoordinatorProvider)
          .textToPdf(
            source: widget.file,
            text: _controller.text,
            config: const TextToPdfConfig(),
            onProgress: onProgress,
          ),
    );
    if (mounted) setState(() => _running = false);
  }
}
