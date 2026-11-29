import 'package:drift/drift.dart';
import 'package:drift_flutter/drift_flutter.dart';

class AppDatabase extends GeneratedDatabase {
  AppDatabase([QueryExecutor? executor])
    : super(executor ?? driftDatabase(name: 'http_pocket'));

  @override
  Iterable<TableInfo> get allTables => const [];

  @override
  int get schemaVersion => 1;

  @override
  MigrationStrategy get migration => MigrationStrategy(
    onCreate: (_) async {
      await customStatement('''
        CREATE TABLE request_history (
          id TEXT PRIMARY KEY NOT NULL,
          request_json TEXT NOT NULL,
          status_code INTEGER,
          elapsed_ms INTEGER,
          response_bytes INTEGER,
          failure_kind TEXT,
          created_at INTEGER NOT NULL
        )
      ''');
      await customStatement('''
        CREATE INDEX request_history_created_at
        ON request_history(created_at DESC)
      ''');
      await customStatement('''
        CREATE TABLE saved_requests (
          id TEXT PRIMARY KEY NOT NULL,
          name TEXT NOT NULL,
          folder TEXT NOT NULL DEFAULT '',
          request_json TEXT NOT NULL,
          sort_order INTEGER NOT NULL,
          created_at INTEGER NOT NULL
        )
      ''');
      await customStatement('''
        CREATE TABLE environments (
          id TEXT PRIMARY KEY NOT NULL,
          name TEXT NOT NULL,
          is_active INTEGER NOT NULL DEFAULT 0,
          sort_order INTEGER NOT NULL,
          created_at INTEGER NOT NULL
        )
      ''');
      await customStatement('''
        CREATE TABLE environment_values (
          id TEXT PRIMARY KEY NOT NULL,
          environment_id TEXT NOT NULL REFERENCES environments(id) ON DELETE CASCADE,
          key_name TEXT NOT NULL,
          plain_value TEXT,
          is_secret INTEGER NOT NULL DEFAULT 0,
          secure_ref TEXT,
          sort_order INTEGER NOT NULL
        )
      ''');
      await customStatement('''
        CREATE TABLE app_settings (
          key_name TEXT PRIMARY KEY NOT NULL,
          value_json TEXT NOT NULL
        )
      ''');
    },
    beforeOpen: (_) async {
      await customStatement('PRAGMA foreign_keys = ON');
    },
  );

  Future<void> ensureReady() => customSelect('SELECT 1').get().then((_) {});
}
