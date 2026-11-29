import 'package:flutter/material.dart';

import '../../core/utils/formatters.dart';
import '../../file_core/domain/file_models.dart';

IconData iconForFile(DetectedFileKind kind) => switch (kind) {
  DetectedFileKind.pdf => Icons.picture_as_pdf_outlined,
  DetectedFileKind.jpeg ||
  DetectedFileKind.png ||
  DetectedFileKind.webp => Icons.image_outlined,
  DetectedFileKind.plainText ||
  DetectedFileKind.markdownText => Icons.description_outlined,
  DetectedFileKind.unknown => Icons.insert_drive_file_outlined,
};

String labelForKind(DetectedFileKind kind) => switch (kind) {
  DetectedFileKind.pdf => 'PDF',
  DetectedFileKind.jpeg => 'JPEG image',
  DetectedFileKind.png => 'PNG image',
  DetectedFileKind.webp => 'WebP image',
  DetectedFileKind.plainText => 'Plain text',
  DetectedFileKind.markdownText => 'Markdown text',
  DetectedFileKind.unknown => 'Unsupported file',
};

final class FileListTile extends StatelessWidget {
  const FileListTile({
    required this.file,
    this.onTap,
    this.trailing,
    super.key,
  });

  final FileDescriptor file;
  final VoidCallback? onTap;
  final Widget? trailing;

  @override
  Widget build(BuildContext context) {
    final expired = file.accessExpired;
    return Semantics(
      button: onTap != null,
      label: '${file.reference.displayName}, ${labelForKind(file.format.kind)}',
      child: ListTile(
        minTileHeight: 64,
        leading: Icon(iconForFile(file.format.kind), size: 28),
        title: Text(
          file.reference.displayName,
          maxLines: 2,
          overflow: TextOverflow.ellipsis,
        ),
        subtitle: Text(
          expired
              ? 'Access expired — select the file again'
              : '${labelForKind(file.format.kind)} · ${formatBytes(file.reference.sizeBytes)}\n'
                    '${file.reference.sourceKind == FileSourceKind.generated ? 'Created result' : 'Opened'} ${formatLocalDate(file.lastOpenedAt)}',
        ),
        isThreeLine: !expired,
        trailing: trailing,
        onTap: expired ? null : onTap,
      ),
    );
  }
}

final class EmptyState extends StatelessWidget {
  const EmptyState({
    required this.icon,
    required this.title,
    required this.message,
    this.action,
    super.key,
  });

  final IconData icon;
  final String title;
  final String message;
  final Widget? action;

  @override
  Widget build(BuildContext context) => Center(
    child: ConstrainedBox(
      constraints: const BoxConstraints(maxWidth: 420),
      child: Padding(
        padding: const EdgeInsets.all(32),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(
              icon,
              size: 48,
              color: Theme.of(context).colorScheme.secondary,
            ),
            const SizedBox(height: 16),
            Text(
              title,
              style: Theme.of(context).textTheme.titleLarge,
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 8),
            Text(message, textAlign: TextAlign.center),
            if (action != null) ...[const SizedBox(height: 20), action!],
          ],
        ),
      ),
    ),
  );
}
