import 'dart:io';

import 'package:drift/drift.dart';
import 'package:drift/native.dart';
import 'package:path/path.dart' as path;
import 'package:path_provider/path_provider.dart';

part 'app_database.g.dart';

@DataClassName('GroupRow')
@TableIndex(name: 'groups_archived_at', columns: {#archivedAt})
class Groups extends Table {
  TextColumn get id => text()();
  TextColumn get name => text().withLength(min: 1, max: 80)();
  TextColumn get currencyCode => text().withLength(min: 3, max: 3)();
  DateTimeColumn get createdAt => dateTime()();
  DateTimeColumn get archivedAt => dateTime().nullable()();

  @override
  Set<Column<Object>> get primaryKey => {id};
}

@DataClassName('MemberRow')
@TableIndex(name: 'members_group_id', columns: {#groupId})
class Members extends Table {
  TextColumn get id => text()();
  TextColumn get groupId =>
      text().references(Groups, #id, onDelete: KeyAction.cascade)();
  TextColumn get displayName => text().withLength(min: 1, max: 60)();
  BoolColumn get isActive => boolean().withDefault(const Constant(true))();
  IntColumn get sortOrder => integer()();

  @override
  Set<Column<Object>> get primaryKey => {id};
}

@DataClassName('ExpenseRow')
@TableIndex(name: 'expenses_group_date', columns: {#groupId, #occurredAt})
class Expenses extends Table {
  TextColumn get id => text()();
  TextColumn get groupId =>
      text().references(Groups, #id, onDelete: KeyAction.cascade)();
  TextColumn get title => text().withLength(min: 1, max: 80)();
  IntColumn get amountMinor => integer()();
  TextColumn get currencyCode => text().withLength(min: 3, max: 3)();
  DateTimeColumn get occurredAt => dateTime()();
  TextColumn get notes => text().withLength(max: 500).nullable()();
  TextColumn get category => text().withLength(max: 40).nullable()();
  TextColumn get splitMode => text()();
  DateTimeColumn get createdAt => dateTime()();
  DateTimeColumn get updatedAt => dateTime()();

  @override
  Set<Column<Object>> get primaryKey => {id};
}

@DataClassName('ExpensePayerRow')
@TableIndex(name: 'expense_payers_member_id', columns: {#memberId})
class ExpensePayers extends Table {
  TextColumn get expenseId =>
      text().references(Expenses, #id, onDelete: KeyAction.cascade)();
  TextColumn get memberId =>
      text().references(Members, #id, onDelete: KeyAction.restrict)();
  IntColumn get amountMinor => integer()();

  @override
  Set<Column<Object>> get primaryKey => {expenseId, memberId};
}

@DataClassName('ExpenseSplitRow')
@TableIndex(name: 'expense_splits_member_id', columns: {#memberId})
class ExpenseSplits extends Table {
  TextColumn get expenseId =>
      text().references(Expenses, #id, onDelete: KeyAction.cascade)();
  TextColumn get memberId =>
      text().references(Members, #id, onDelete: KeyAction.restrict)();
  IntColumn get owedMinor => integer()();
  IntColumn get sourceValue => integer().nullable()();

  @override
  Set<Column<Object>> get primaryKey => {expenseId, memberId};
}

@DataClassName('SettlementRow')
@TableIndex(name: 'settlements_group_date', columns: {#groupId, #occurredAt})
class Settlements extends Table {
  TextColumn get id => text()();
  TextColumn get groupId =>
      text().references(Groups, #id, onDelete: KeyAction.cascade)();
  @ReferenceName('sentSettlements')
  TextColumn get fromMemberId =>
      text().references(Members, #id, onDelete: KeyAction.restrict)();
  @ReferenceName('receivedSettlements')
  TextColumn get toMemberId =>
      text().references(Members, #id, onDelete: KeyAction.restrict)();
  IntColumn get amountMinor => integer()();
  DateTimeColumn get occurredAt => dateTime()();
  TextColumn get note => text().withLength(max: 200).nullable()();
  DateTimeColumn get createdAt => dateTime()();

  @override
  Set<Column<Object>> get primaryKey => {id};
}

@DriftDatabase(
  tables: [
    Groups,
    Members,
    Expenses,
    ExpensePayers,
    ExpenseSplits,
    Settlements,
  ],
)
class AppDatabase extends _$AppDatabase {
  AppDatabase([QueryExecutor? executor]) : super(executor ?? _openConnection());

  static QueryExecutor _openConnection() {
    return LazyDatabase(() async {
      final directory = await getApplicationSupportDirectory();
      final databaseFile = File(path.join(directory.path, 'split_mate.sqlite'));
      return NativeDatabase.createInBackground(databaseFile);
    });
  }

  @override
  int get schemaVersion => 1;

  @override
  MigrationStrategy get migration => MigrationStrategy(
    onCreate: (migrator) async {
      await migrator.createAll();
      await customStatement('PRAGMA foreign_keys = ON');
    },
    beforeOpen: (details) async {
      await customStatement('PRAGMA foreign_keys = ON');
    },
  );
}
