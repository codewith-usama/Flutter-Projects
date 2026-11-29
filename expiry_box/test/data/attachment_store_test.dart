import 'dart:io';

import 'package:expiry_box/core/file_name.dart';
import 'package:expiry_box/data/attachment_store.dart';
import 'package:expiry_box/domain/models.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  test('sanitizes traversal and unsafe filename characters', () {
    expect(sanitizeFileName('../../my:id?.pdf'), 'my_id_.pdf');
    expect(sanitizeFileName('   '), 'attachment');
  });

  test('orphan cleanup retains referenced files and removes others', () async {
    final root = await Directory.systemTemp.createTemp('expirybox-attachments');
    addTearDown(() => root.delete(recursive: true));
    final directory = Directory('${root.path}/attachments')..createSync();
    final retained = File('${directory.path}/retained.pdf')
      ..writeAsStringSync('keep');
    final orphan = File('${directory.path}/orphan.pdf')
      ..writeAsStringSync('remove');
    final store = PrivateAttachmentStore.forTesting(root);

    await store.cleanupOrphans({'attachments/retained.pdf'});

    expect(await retained.exists(), isTrue);
    expect(await orphan.exists(), isFalse);
  });

  test('delete is safe when an app-owned file is already missing', () async {
    final root = await Directory.systemTemp.createTemp('expirybox-delete');
    addTearDown(() => root.delete(recursive: true));
    final store = PrivateAttachmentStore.forTesting(root);
    await store.delete(
      Attachment(
        id: '1',
        itemId: 'item',
        displayName: 'missing.pdf',
        mimeType: 'application/pdf',
        relativePath: 'attachments/missing.pdf',
        createdAt: DateTime.utc(2026),
        sizeBytes: 10,
      ),
    );
  });
}
