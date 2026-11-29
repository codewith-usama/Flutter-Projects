enum SplitMode { equal, exact, percentage, shares }

final class GroupRecord {
  const GroupRecord({
    required this.id,
    required this.name,
    required this.currencyCode,
    required this.createdAt,
    this.archivedAt,
  });

  final String id;
  final String name;
  final String currencyCode;
  final DateTime createdAt;
  final DateTime? archivedAt;

  bool get isArchived => archivedAt != null;
}

final class MemberRecord {
  const MemberRecord({
    required this.id,
    required this.groupId,
    required this.displayName,
    required this.isActive,
    required this.sortOrder,
  });

  final String id;
  final String groupId;
  final String displayName;
  final bool isActive;
  final int sortOrder;
}

final class ExpenseRecord {
  const ExpenseRecord({
    required this.id,
    required this.groupId,
    required this.title,
    required this.amountMinor,
    required this.currencyCode,
    required this.occurredAt,
    required this.createdAt,
    required this.updatedAt,
    required this.splitMode,
    required this.paidBy,
    required this.owedBy,
    this.notes,
    this.category,
    this.sourceValues = const {},
  });

  final String id;
  final String groupId;
  final String title;
  final int amountMinor;
  final String currencyCode;
  final DateTime occurredAt;
  final String? notes;
  final String? category;
  final DateTime createdAt;
  final DateTime updatedAt;
  final SplitMode splitMode;
  final Map<String, int> paidBy;
  final Map<String, int> owedBy;
  final Map<String, int> sourceValues;
}

final class SettlementRecord {
  const SettlementRecord({
    required this.id,
    required this.groupId,
    required this.fromMemberId,
    required this.toMemberId,
    required this.amountMinor,
    required this.occurredAt,
    required this.createdAt,
    this.note,
  });

  final String id;
  final String groupId;
  final String fromMemberId;
  final String toMemberId;
  final int amountMinor;
  final DateTime occurredAt;
  final DateTime createdAt;
  final String? note;
}

final class GroupLedger {
  const GroupLedger({
    required this.group,
    required this.members,
    required this.expenses,
    required this.settlements,
  });

  final GroupRecord group;
  final List<MemberRecord> members;
  final List<ExpenseRecord> expenses;
  final List<SettlementRecord> settlements;
}

final class GroupSummary {
  const GroupSummary({
    required this.group,
    required this.memberCount,
    required this.expenseCount,
    required this.totalExpenseMinor,
    required this.outstandingMinor,
  });

  final GroupRecord group;
  final int memberCount;
  final int expenseCount;
  final int totalExpenseMinor;
  final int outstandingMinor;
}

final class SuggestedSettlement {
  const SuggestedSettlement({
    required this.fromMemberId,
    required this.toMemberId,
    required this.amountMinor,
  });

  final String fromMemberId;
  final String toMemberId;
  final int amountMinor;
}
