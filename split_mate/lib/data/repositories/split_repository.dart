import 'package:drift/drift.dart';
import 'package:split_mate/core/domain/balance_calculator.dart';
import 'package:split_mate/core/domain/domain_failure.dart';
import 'package:split_mate/core/domain/expense_validator.dart';
import 'package:split_mate/core/domain/models.dart';
import 'package:split_mate/core/utils/id_generator.dart';
import 'package:split_mate/data/database/app_database.dart';

final class SplitRepository {
  SplitRepository(this._database, this._idGenerator);

  final AppDatabase _database;
  final IdGenerator _idGenerator;

  Stream<List<GroupSummary>> watchGroupSummaries() {
    return _database
        .customSelect(
          'SELECT 1 AS change_token',
          readsFrom: {
            _database.groups,
            _database.members,
            _database.expenses,
            _database.expensePayers,
            _database.expenseSplits,
            _database.settlements,
          },
        )
        .watch()
        .asyncMap((_) => loadGroupSummaries());
  }

  Stream<GroupLedger> watchGroupLedger(String groupId) {
    return _database
        .customSelect(
          'SELECT 1 AS change_token',
          readsFrom: {
            _database.groups,
            _database.members,
            _database.expenses,
            _database.expensePayers,
            _database.expenseSplits,
            _database.settlements,
          },
        )
        .watch()
        .asyncMap((_) => loadGroupLedger(groupId));
  }

  Future<List<GroupSummary>> loadGroupSummaries() async {
    final rows = await _database
        .customSelect(
          '''
      WITH balance_entries(group_id, member_id, delta) AS (
        SELECT e.group_id, p.member_id, p.amount_minor
        FROM expense_payers AS p
        JOIN expenses AS e ON e.id = p.expense_id
        UNION ALL
        SELECT e.group_id, s.member_id, -s.owed_minor
        FROM expense_splits AS s
        JOIN expenses AS e ON e.id = s.expense_id
        UNION ALL
        SELECT group_id, from_member_id, amount_minor FROM settlements
        UNION ALL
        SELECT group_id, to_member_id, -amount_minor FROM settlements
      ),
      member_balances AS (
        SELECT group_id, member_id, SUM(delta) AS balance
        FROM balance_entries
        GROUP BY group_id, member_id
      ),
      balance_totals AS (
        SELECT group_id,
          SUM(CASE WHEN balance > 0 THEN balance ELSE 0 END)
            AS outstanding_minor
        FROM member_balances
        GROUP BY group_id
      ),
      member_counts AS (
        SELECT group_id,
          SUM(CASE WHEN is_active THEN 1 ELSE 0 END) AS member_count
        FROM members
        GROUP BY group_id
      ),
      expense_totals AS (
        SELECT group_id, COUNT(*) AS expense_count,
          SUM(amount_minor) AS total_expense_minor
        FROM expenses
        GROUP BY group_id
      )
      SELECT g.id, g.name, g.currency_code, g.created_at, g.archived_at,
        COALESCE(mc.member_count, 0) AS member_count,
        COALESCE(et.expense_count, 0) AS expense_count,
        COALESCE(et.total_expense_minor, 0) AS total_expense_minor,
        COALESCE(bt.outstanding_minor, 0) AS outstanding_minor
      FROM groups AS g
      LEFT JOIN member_counts AS mc ON mc.group_id = g.id
      LEFT JOIN expense_totals AS et ON et.group_id = g.id
      LEFT JOIN balance_totals AS bt ON bt.group_id = g.id
      ORDER BY g.created_at DESC
      ''',
          readsFrom: {
            _database.groups,
            _database.members,
            _database.expenses,
            _database.expensePayers,
            _database.expenseSplits,
            _database.settlements,
          },
        )
        .get();
    return rows
        .map(
          (row) => GroupSummary(
            group: GroupRecord(
              id: row.read<String>('id'),
              name: row.read<String>('name'),
              currencyCode: row.read<String>('currency_code'),
              createdAt: row.read<DateTime>('created_at').toUtc(),
              archivedAt: row.readNullable<DateTime>('archived_at')?.toUtc(),
            ),
            memberCount: row.read<int>('member_count'),
            expenseCount: row.read<int>('expense_count'),
            totalExpenseMinor: row.read<int>('total_expense_minor'),
            outstandingMinor: row.read<int>('outstanding_minor'),
          ),
        )
        .toList(growable: false);
  }

  Future<GroupLedger> loadGroupLedger(String groupId) async {
    final groupQuery = _database.select(_database.groups)
      ..where((table) => table.id.equals(groupId));
    final groupRow = await groupQuery.getSingleOrNull();
    if (groupRow == null) {
      throw const NotFoundFailure('Group not found.');
    }
    final memberRows =
        await (_database.select(_database.members)
              ..where((table) => table.groupId.equals(groupId))
              ..orderBy([(table) => OrderingTerm.asc(table.sortOrder)]))
            .get();
    final expenseRows =
        await (_database.select(_database.expenses)
              ..where((table) => table.groupId.equals(groupId))
              ..orderBy([(table) => OrderingTerm.desc(table.occurredAt)]))
            .get();
    final settlementRows =
        await (_database.select(_database.settlements)
              ..where((table) => table.groupId.equals(groupId))
              ..orderBy([(table) => OrderingTerm.desc(table.occurredAt)]))
            .get();

    final expenseIds = expenseRows.map((row) => row.id).toList(growable: false);
    final payerRows = expenseIds.isEmpty
        ? <ExpensePayerRow>[]
        : await (_database.select(
            _database.expensePayers,
          )..where((table) => table.expenseId.isIn(expenseIds))).get();
    final splitRows = expenseIds.isEmpty
        ? <ExpenseSplitRow>[]
        : await (_database.select(
            _database.expenseSplits,
          )..where((table) => table.expenseId.isIn(expenseIds))).get();
    final payersByExpense = <String, List<ExpensePayerRow>>{};
    for (final payer in payerRows) {
      payersByExpense.putIfAbsent(payer.expenseId, () => []).add(payer);
    }
    final splitsByExpense = <String, List<ExpenseSplitRow>>{};
    for (final split in splitRows) {
      splitsByExpense.putIfAbsent(split.expenseId, () => []).add(split);
    }

    final expenses = <ExpenseRecord>[];
    for (final row in expenseRows) {
      final expensePayers = payersByExpense[row.id] ?? const [];
      final expenseSplits = splitsByExpense[row.id] ?? const [];
      expenses.add(
        ExpenseRecord(
          id: row.id,
          groupId: row.groupId,
          title: row.title,
          amountMinor: row.amountMinor,
          currencyCode: row.currencyCode,
          occurredAt: row.occurredAt.toUtc(),
          notes: row.notes,
          category: row.category,
          createdAt: row.createdAt.toUtc(),
          updatedAt: row.updatedAt.toUtc(),
          splitMode: SplitMode.values.byName(row.splitMode),
          paidBy: {
            for (final payer in expensePayers)
              payer.memberId: payer.amountMinor,
          },
          owedBy: {
            for (final split in expenseSplits) split.memberId: split.owedMinor,
          },
          sourceValues: {
            for (final split in expenseSplits)
              if (split.sourceValue != null) split.memberId: split.sourceValue!,
          },
        ),
      );
    }

    return GroupLedger(
      group: GroupRecord(
        id: groupRow.id,
        name: groupRow.name,
        currencyCode: groupRow.currencyCode,
        createdAt: groupRow.createdAt.toUtc(),
        archivedAt: groupRow.archivedAt?.toUtc(),
      ),
      members: memberRows
          .map(
            (row) => MemberRecord(
              id: row.id,
              groupId: row.groupId,
              displayName: row.displayName,
              isActive: row.isActive,
              sortOrder: row.sortOrder,
            ),
          )
          .toList(growable: false),
      expenses: expenses,
      settlements: settlementRows
          .map(
            (row) => SettlementRecord(
              id: row.id,
              groupId: row.groupId,
              fromMemberId: row.fromMemberId,
              toMemberId: row.toMemberId,
              amountMinor: row.amountMinor,
              occurredAt: row.occurredAt.toUtc(),
              note: row.note,
              createdAt: row.createdAt.toUtc(),
            ),
          )
          .toList(growable: false),
    );
  }

  Future<String> createGroup({
    required String name,
    required String currencyCode,
    required List<String> memberNames,
  }) async {
    final cleanedName = name.trim();
    final cleanedMembers = _validatedMemberNames(memberNames);
    if (cleanedName.isEmpty || cleanedName.length > 80) {
      throw const ValidationFailure(
        'Group name must be between 1 and 80 characters.',
      );
    }
    if (!RegExp(r'^[A-Z]{3}$').hasMatch(currencyCode)) {
      throw const ValidationFailure('Choose a valid currency.');
    }
    final id = _idGenerator.next();
    final now = DateTime.now().toUtc();
    await _database.transaction(() async {
      await _database
          .into(_database.groups)
          .insert(
            GroupsCompanion.insert(
              id: id,
              name: cleanedName,
              currencyCode: currencyCode,
              createdAt: now,
            ),
          );
      for (var i = 0; i < cleanedMembers.length; i++) {
        await _database
            .into(_database.members)
            .insert(
              MembersCompanion.insert(
                id: _idGenerator.next(),
                groupId: id,
                displayName: cleanedMembers[i],
                sortOrder: i,
              ),
            );
      }
    });
    return id;
  }

  Future<void> addMember(String groupId, String displayName) async {
    final name = displayName.trim();
    if (name.isEmpty || name.length > 60) {
      throw const ValidationFailure(
        'Member name must be between 1 and 60 characters.',
      );
    }
    final ledger = await loadGroupLedger(groupId);
    if (ledger.members.any(
      (member) => member.displayName.toLowerCase() == name.toLowerCase(),
    )) {
      throw const ValidationFailure('Member names must be unique in a group.');
    }
    await _database
        .into(_database.members)
        .insert(
          MembersCompanion.insert(
            id: _idGenerator.next(),
            groupId: groupId,
            displayName: name,
            sortOrder: ledger.members.length,
          ),
        );
  }

  Future<void> setMemberActive(
    String memberId, {
    required bool isActive,
  }) async {
    await (_database.update(_database.members)
          ..where((table) => table.id.equals(memberId)))
        .write(MembersCompanion(isActive: Value(isActive)));
  }

  Future<void> setGroupArchived(
    String groupId, {
    required bool archived,
  }) async {
    await (_database.update(
      _database.groups,
    )..where((table) => table.id.equals(groupId))).write(
      GroupsCompanion(
        archivedAt: Value(archived ? DateTime.now().toUtc() : null),
      ),
    );
  }

  Future<void> saveExpense(ExpenseRecord expense) async {
    await _database.transaction(() async {
      final ledger = await loadGroupLedger(expense.groupId);
      ExpenseValidator.validate(expense, ledger);
      await _database
          .into(_database.expenses)
          .insertOnConflictUpdate(
            ExpensesCompanion.insert(
              id: expense.id,
              groupId: expense.groupId,
              title: expense.title.trim(),
              amountMinor: expense.amountMinor,
              currencyCode: expense.currencyCode,
              occurredAt: expense.occurredAt.toUtc(),
              notes: Value(_nullIfBlank(expense.notes)),
              category: Value(_nullIfBlank(expense.category)),
              splitMode: expense.splitMode.name,
              createdAt: expense.createdAt.toUtc(),
              updatedAt: expense.updatedAt.toUtc(),
            ),
          );
      await (_database.delete(
        _database.expensePayers,
      )..where((table) => table.expenseId.equals(expense.id))).go();
      await (_database.delete(
        _database.expenseSplits,
      )..where((table) => table.expenseId.equals(expense.id))).go();
      for (final payer in expense.paidBy.entries) {
        await _database
            .into(_database.expensePayers)
            .insert(
              ExpensePayersCompanion.insert(
                expenseId: expense.id,
                memberId: payer.key,
                amountMinor: payer.value,
              ),
            );
      }
      for (final split in expense.owedBy.entries) {
        await _database
            .into(_database.expenseSplits)
            .insert(
              ExpenseSplitsCompanion.insert(
                expenseId: expense.id,
                memberId: split.key,
                owedMinor: split.value,
                sourceValue: Value(expense.sourceValues[split.key]),
              ),
            );
      }
    });
  }

  Future<void> deleteExpense(String expenseId) async {
    await (_database.delete(
      _database.expenses,
    )..where((table) => table.id.equals(expenseId))).go();
  }

  Future<void> recordSettlement({
    required String groupId,
    required String fromMemberId,
    required String toMemberId,
    required int amountMinor,
    String? note,
  }) async {
    if (fromMemberId == toMemberId || amountMinor <= 0) {
      throw const ValidationFailure(
        'Choose two members and a positive amount.',
      );
    }
    final ledger = await loadGroupLedger(groupId);
    final balances = BalanceCalculator.calculate(ledger);
    final available = [
      -(balances[fromMemberId] ?? 0),
      balances[toMemberId] ?? 0,
    ].reduce((a, b) => a < b ? a : b);
    if (available <= 0 || amountMinor > available) {
      throw const ValidationFailure(
        'Payment is larger than the current obligation between these balances.',
      );
    }
    final now = DateTime.now().toUtc();
    await _database
        .into(_database.settlements)
        .insert(
          SettlementsCompanion.insert(
            id: _idGenerator.next(),
            groupId: groupId,
            fromMemberId: fromMemberId,
            toMemberId: toMemberId,
            amountMinor: amountMinor,
            occurredAt: now,
            note: Value(_nullIfBlank(note)),
            createdAt: now,
          ),
        );
  }

  Future<void> deleteSettlement(String settlementId) async {
    await (_database.delete(
      _database.settlements,
    )..where((table) => table.id.equals(settlementId))).go();
  }

  List<String> _validatedMemberNames(List<String> source) {
    final names = source
        .map((name) => name.trim())
        .where((name) => name.isNotEmpty)
        .toList();
    if (names.isEmpty) {
      throw const ValidationFailure('Add at least one member.');
    }
    if (names.any((name) => name.length > 60)) {
      throw const ValidationFailure(
        'Member names cannot exceed 60 characters.',
      );
    }
    final normalized = names.map((name) => name.toLowerCase()).toSet();
    if (normalized.length != names.length) {
      throw const ValidationFailure('Member names must be unique in a group.');
    }
    return names;
  }

  String? _nullIfBlank(String? value) {
    final cleaned = value?.trim();
    return cleaned == null || cleaned.isEmpty ? null : cleaned;
  }
}
