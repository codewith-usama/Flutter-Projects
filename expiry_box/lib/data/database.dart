import 'package:drift/drift.dart';
import 'package:drift_flutter/drift_flutter.dart';

import '../domain/contracts.dart';
import '../domain/local_date.dart';
import '../domain/models.dart';

final class ExpiryDatabase extends GeneratedDatabase implements ItemRepository {
  ExpiryDatabase() : super(driftDatabase(name: 'expiry_box'));
  ExpiryDatabase.forTesting(super.executor);

  @override
  int get schemaVersion => 1;

  @override
  Iterable<TableInfo<Table, dynamic>> get allTables => const [];

  @override
  MigrationStrategy get migration => MigrationStrategy(
    onCreate: (_) async => _createSchema(),
    beforeOpen: (_) async {
      await customStatement('PRAGMA foreign_keys = ON');
      await _createSchema();
    },
  );

  Future<void> _createSchema() async {
    await customStatement('''
      CREATE TABLE IF NOT EXISTS expiry_items (
        id TEXT PRIMARY KEY NOT NULL,
        title TEXT NOT NULL,
        category TEXT NOT NULL,
        expiry_date TEXT NOT NULL,
        start_date TEXT,
        notes TEXT NOT NULL DEFAULT '',
        is_archived INTEGER NOT NULL DEFAULT 0,
        created_at TEXT NOT NULL,
        updated_at TEXT NOT NULL
      )
    ''');
    await customStatement('''
      CREATE TABLE IF NOT EXISTS reminders (
        id TEXT PRIMARY KEY NOT NULL,
        item_id TEXT NOT NULL REFERENCES expiry_items(id) ON DELETE CASCADE,
        offset_days INTEGER NOT NULL,
        hour INTEGER NOT NULL,
        minute INTEGER NOT NULL,
        enabled INTEGER NOT NULL DEFAULT 1,
        notification_id INTEGER NOT NULL UNIQUE
      )
    ''');
    await customStatement('''
      CREATE TABLE IF NOT EXISTS attachments (
        id TEXT PRIMARY KEY NOT NULL,
        item_id TEXT NOT NULL REFERENCES expiry_items(id) ON DELETE CASCADE,
        display_name TEXT NOT NULL,
        mime_type TEXT NOT NULL,
        relative_path TEXT NOT NULL UNIQUE,
        created_at TEXT NOT NULL,
        size_bytes INTEGER NOT NULL
      )
    ''');
    await customStatement(
      'CREATE INDEX IF NOT EXISTS idx_items_expiry ON expiry_items(is_archived, expiry_date)',
    );
    await customStatement(
      'CREATE INDEX IF NOT EXISTS idx_items_category ON expiry_items(category)',
    );
    await customStatement(
      'CREATE INDEX IF NOT EXISTS idx_reminders_item ON reminders(item_id)',
    );
    await customStatement(
      'CREATE INDEX IF NOT EXISTS idx_attachments_item ON attachments(item_id)',
    );
  }

  @override
  Future<List<ExpiryItem>> getItems() async {
    final rows = await customSelect(
      'SELECT * FROM expiry_items ORDER BY expiry_date ASC, title COLLATE NOCASE ASC',
    ).get();
    return rows.map(_itemFromRow).toList(growable: false);
  }

  @override
  Future<ItemBundle?> getBundle(String itemId) async {
    final itemRows = await customSelect(
      'SELECT * FROM expiry_items WHERE id = ?',
      variables: [Variable<String>(itemId)],
    ).get();
    if (itemRows.isEmpty) return null;
    final reminderRows = await customSelect(
      'SELECT * FROM reminders WHERE item_id = ? ORDER BY offset_days DESC',
      variables: [Variable<String>(itemId)],
    ).get();
    final attachmentRows = await customSelect(
      'SELECT * FROM attachments WHERE item_id = ? ORDER BY created_at ASC',
      variables: [Variable<String>(itemId)],
    ).get();
    return ItemBundle(
      item: _itemFromRow(itemRows.single),
      reminders: reminderRows.map(_reminderFromRow).toList(growable: false),
      attachments: attachmentRows
          .map(_attachmentFromRow)
          .toList(growable: false),
    );
  }

  @override
  Future<void> saveBundle(ItemBundle bundle) => transaction(() async {
    final item = bundle.item;
    await customStatement(
      '''
          INSERT INTO expiry_items (
            id, title, category, expiry_date, start_date, notes,
            is_archived, created_at, updated_at
          ) VALUES (?, ?, ?, ?, ?, ?, ?, ?, ?)
          ON CONFLICT(id) DO UPDATE SET
            title = excluded.title,
            category = excluded.category,
            expiry_date = excluded.expiry_date,
            start_date = excluded.start_date,
            notes = excluded.notes,
            is_archived = excluded.is_archived,
            updated_at = excluded.updated_at
        ''',
      [
        item.id,
        item.title,
        item.category.name,
        item.expiryDate.toString(),
        item.startDate?.toString(),
        item.notes,
        item.isArchived ? 1 : 0,
        item.createdAt.toUtc().toIso8601String(),
        item.updatedAt.toUtc().toIso8601String(),
      ],
    );
    await customStatement('DELETE FROM reminders WHERE item_id = ?', [item.id]);
    for (final reminder in bundle.reminders) {
      await customStatement(
        '''
            INSERT INTO reminders (
              id, item_id, offset_days, hour, minute, enabled, notification_id
            ) VALUES (?, ?, ?, ?, ?, ?, ?)
          ''',
        [
          reminder.id,
          reminder.itemId,
          reminder.offsetDays,
          reminder.hour,
          reminder.minute,
          reminder.enabled ? 1 : 0,
          reminder.notificationId,
        ],
      );
    }
    final retained = bundle.attachments.map((value) => value.id).toSet();
    if (retained.isEmpty) {
      await customStatement('DELETE FROM attachments WHERE item_id = ?', [
        item.id,
      ]);
    } else {
      final placeholders = List.filled(retained.length, '?').join(',');
      await customStatement(
        'DELETE FROM attachments WHERE item_id = ? AND id NOT IN ($placeholders)',
        [item.id, ...retained],
      );
    }
    for (final attachment in bundle.attachments) {
      await customStatement(
        '''
            INSERT INTO attachments (
              id, item_id, display_name, mime_type, relative_path, created_at, size_bytes
            ) VALUES (?, ?, ?, ?, ?, ?, ?)
            ON CONFLICT(id) DO UPDATE SET
              display_name = excluded.display_name,
              mime_type = excluded.mime_type,
              relative_path = excluded.relative_path,
              size_bytes = excluded.size_bytes
          ''',
        [
          attachment.id,
          attachment.itemId,
          attachment.displayName,
          attachment.mimeType,
          attachment.relativePath,
          attachment.createdAt.toUtc().toIso8601String(),
          attachment.sizeBytes,
        ],
      );
    }
  });

  @override
  Future<List<Attachment>> deleteItem(String itemId) async {
    final bundle = await getBundle(itemId);
    await customStatement('DELETE FROM expiry_items WHERE id = ?', [itemId]);
    return bundle?.attachments ?? const [];
  }

  @override
  Future<void> archiveItem(String itemId, bool archived) => customStatement(
    'UPDATE expiry_items SET is_archived = ?, updated_at = ? WHERE id = ?',
    [archived ? 1 : 0, DateTime.now().toUtc().toIso8601String(), itemId],
  );

  ExpiryItem _itemFromRow(QueryRow row) => ExpiryItem(
    id: row.read<String>('id'),
    title: row.read<String>('title'),
    category: ItemCategory.fromName(row.read<String>('category')),
    expiryDate: LocalDate.parse(row.read<String>('expiry_date')),
    startDate: switch (row.readNullable<String>('start_date')) {
      final value? => LocalDate.parse(value),
      null => null,
    },
    notes: row.read<String>('notes'),
    isArchived: row.read<int>('is_archived') == 1,
    createdAt: DateTime.parse(row.read<String>('created_at')).toUtc(),
    updatedAt: DateTime.parse(row.read<String>('updated_at')).toUtc(),
  );

  Reminder _reminderFromRow(QueryRow row) => Reminder(
    id: row.read<String>('id'),
    itemId: row.read<String>('item_id'),
    offsetDays: row.read<int>('offset_days'),
    hour: row.read<int>('hour'),
    minute: row.read<int>('minute'),
    enabled: row.read<int>('enabled') == 1,
    notificationId: row.read<int>('notification_id'),
  );

  Attachment _attachmentFromRow(QueryRow row) => Attachment(
    id: row.read<String>('id'),
    itemId: row.read<String>('item_id'),
    displayName: row.read<String>('display_name'),
    mimeType: row.read<String>('mime_type'),
    relativePath: row.read<String>('relative_path'),
    createdAt: DateTime.parse(row.read<String>('created_at')).toUtc(),
    sizeBytes: row.read<int>('size_bytes'),
  );
}
