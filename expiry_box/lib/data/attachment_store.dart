import 'dart:io';

import 'package:file_picker/file_picker.dart';
import 'package:image_picker/image_picker.dart';
import 'package:open_filex/open_filex.dart';
import 'package:path/path.dart' as path;
import 'package:path_provider/path_provider.dart';

import '../core/app_exception.dart';
import '../core/file_name.dart';
import '../domain/contracts.dart';
import '../domain/models.dart';

const _maxAttachmentBytes = 25 * 1024 * 1024;

final class PrivateAttachmentStore implements AttachmentStore {
  PrivateAttachmentStore({ImagePicker? imagePicker})
    : _imagePicker = imagePicker ?? ImagePicker(),
      _rootOverride = null;

  PrivateAttachmentStore.forTesting(Directory root)
    : _imagePicker = ImagePicker(),
      _rootOverride = root;

  final ImagePicker _imagePicker;
  final Directory? _rootOverride;

  @override
  Future<Attachment?> pickImage(String itemId) async {
    final picked = await _imagePicker.pickImage(
      source: ImageSource.gallery,
      requestFullMetadata: false,
    );
    if (picked == null) return null;
    final size = await picked.length();
    if (size > _maxAttachmentBytes) {
      throw const AppException('Choose an image smaller than 25 MB.');
    }
    return _copyStream(
      itemId: itemId,
      sourceName: picked.name,
      bytes: picked.openRead(),
      size: size,
      mimeType: _mimeForName(picked.name, fallback: 'image/*'),
    );
  }

  @override
  Future<Attachment?> pickDocument(String itemId) async {
    final picked = await FilePicker.pickFile(
      type: FileType.custom,
      allowedExtensions: const [
        'pdf',
        'txt',
        'doc',
        'docx',
        'jpg',
        'jpeg',
        'png',
      ],
    );
    if (picked == null) return null;
    final size = await picked.length();
    if (size == null) {
      throw const AppException('The selected document size could not be read.');
    }
    if (size > _maxAttachmentBytes) {
      throw const AppException('Choose a document smaller than 25 MB.');
    }
    return _copyStream(
      itemId: itemId,
      sourceName: picked.name,
      bytes: picked.readAsByteStream(),
      size: size,
      mimeType: _mimeForName(picked.name),
    );
  }

  Future<Attachment> _copyStream({
    required String itemId,
    required String sourceName,
    required Stream<List<int>> bytes,
    required int size,
    required String mimeType,
  }) async {
    final root = await _rootDirectory();
    final directory = Directory(path.join(root.path, 'attachments'));
    await directory.create(recursive: true);
    final id = DateTime.now().microsecondsSinceEpoch.toRadixString(36);
    final safeName = sanitizeFileName(sourceName);
    final relativePath = path.join('attachments', '${id}_$safeName');
    final destination = File(path.join(root.path, relativePath));
    final sink = destination.openWrite();
    try {
      await sink.addStream(bytes);
      await sink.flush();
    } catch (_) {
      if (await destination.exists()) await destination.delete();
      throw const AppException('The attachment could not be copied.');
    } finally {
      await sink.close();
    }
    return Attachment(
      id: id,
      itemId: itemId,
      displayName: safeName,
      mimeType: mimeType,
      relativePath: relativePath,
      createdAt: DateTime.now().toUtc(),
      sizeBytes: size,
    );
  }

  @override
  Future<void> open(Attachment attachment) async {
    final file = await _resolve(attachment);
    if (!await file.exists()) {
      throw const AppException(
        'This attachment is missing. Remove it and add it again.',
      );
    }
    final result = await OpenFilex.open(file.path, type: attachment.mimeType);
    if (result.type != ResultType.done) {
      throw const AppException('No installed app could open this attachment.');
    }
  }

  @override
  Future<void> delete(Attachment attachment) async {
    final file = await _resolve(attachment);
    if (await file.exists()) await file.delete();
  }

  @override
  Future<void> cleanupOrphans(Set<String> retainedRelativePaths) async {
    final root = await _rootDirectory();
    final directory = Directory(path.join(root.path, 'attachments'));
    if (!await directory.exists()) return;
    await for (final entity in directory.list(followLinks: false)) {
      if (entity is! File) continue;
      final relative = path.relative(entity.path, from: root.path);
      if (!retainedRelativePaths.contains(relative)) await entity.delete();
    }
  }

  Future<File> _resolve(Attachment attachment) async {
    final root = await _rootDirectory();
    final resolved = path.normalize(
      path.join(root.path, attachment.relativePath),
    );
    if (!path.isWithin(root.path, resolved)) {
      throw const AppException('The attachment path is invalid.');
    }
    return File(resolved);
  }

  Future<Directory> _rootDirectory() async =>
      _rootOverride ?? await getApplicationSupportDirectory();
}

String _mimeForName(
  String name, {
  String fallback = 'application/octet-stream',
}) {
  return switch (path.extension(name).toLowerCase()) {
    '.pdf' => 'application/pdf',
    '.txt' => 'text/plain',
    '.doc' => 'application/msword',
    '.docx' =>
      'application/vnd.openxmlformats-officedocument.wordprocessingml.document',
    '.jpg' || '.jpeg' => 'image/jpeg',
    '.png' => 'image/png',
    _ => fallback,
  };
}
