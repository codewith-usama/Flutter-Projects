import 'package:flutter/material.dart';

import '../../core/utils/formatters.dart';
import '../../file_core/domain/file_models.dart';
import '../common/file_widgets.dart';

final class FileDetailsScreen extends StatelessWidget {
  const FileDetailsScreen({required this.file, super.key});

  final FileDescriptor file;

  @override
  Widget build(BuildContext context) => Scaffold(
    appBar: AppBar(title: const Text('File details')),
    body: ListView(
      padding: const EdgeInsets.all(16),
      children: [
        Icon(iconForFile(file.format.kind), size: 48),
        const SizedBox(height: 12),
        SelectableText(
          file.reference.displayName,
          textAlign: TextAlign.center,
          style: Theme.of(context).textTheme.titleLarge,
        ),
        const SizedBox(height: 24),
        _Detail('Detected format', labelForKind(file.format.kind)),
        _Detail(
          'Reported MIME',
          file.reference.reportedMimeType ?? 'Unavailable',
        ),
        _Detail('Detection confidence', file.format.confidence.name),
        _Detail(
          'Signature matched',
          file.format.signatureMatched ? 'Yes' : 'No',
        ),
        _Detail('Size', formatBytes(file.reference.sizeBytes)),
        if (file.reference.modifiedAt != null)
          _Detail('Modified', file.reference.modifiedAt!.toLocal().toString()),
        if (file.reference.providerLabel != null)
          _Detail('Provider', file.reference.providerLabel!),
        if (file.width != null && file.height != null)
          _Detail('Dimensions', '${file.width} × ${file.height} px'),
        if (file.pageCount != null) _Detail('Pages', '${file.pageCount}'),
        if (file.textEncoding != null) _Detail('Encoding', file.textEncoding!),
        _Detail(
          'Access',
          file.accessExpired
              ? 'Expired'
              : file.reference.persistableWriteGranted
              ? 'Read and write'
              : 'Read only',
        ),
        _Detail(
          'Persisted access',
          file.reference.persistableReadGranted ? 'Yes' : 'Session only',
        ),
        const SizedBox(height: 16),
        Text(
          'Android document URIs are intentionally kept opaque; no fake filesystem path is shown.',
          style: Theme.of(context).textTheme.bodySmall,
        ),
      ],
    ),
  );
}

final class _Detail extends StatelessWidget {
  const _Detail(this.label, this.value);

  final String label;
  final String value;

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.symmetric(vertical: 8),
    child: Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        SizedBox(
          width: 150,
          child: Text(label, style: Theme.of(context).textTheme.labelLarge),
        ),
        Expanded(child: SelectableText(value)),
      ],
    ),
  );
}
