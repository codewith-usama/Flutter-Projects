import 'local_date.dart';

enum ItemCategory {
  document('Document'),
  warranty('Warranty'),
  insurance('Insurance'),
  subscription('Subscription / Membership'),
  vehicle('Vehicle'),
  certification('Certification'),
  household('Household'),
  other('Other');

  const ItemCategory(this.label);
  final String label;

  static ItemCategory fromName(String value) => values.firstWhere(
    (category) => category.name == value,
    orElse: () => other,
  );
}

enum ItemFilter { active, overdue, upcoming, archived }

final class ExpiryItem {
  const ExpiryItem({
    required this.id,
    required this.title,
    required this.category,
    required this.expiryDate,
    required this.createdAt,
    required this.updatedAt,
    this.startDate,
    this.notes = '',
    this.isArchived = false,
  });

  final String id;
  final String title;
  final ItemCategory category;
  final LocalDate expiryDate;
  final LocalDate? startDate;
  final String notes;
  final bool isArchived;
  final DateTime createdAt;
  final DateTime updatedAt;

  int daysRemaining(LocalDate today) => expiryDate.daysFrom(today);

  String statusLabel(LocalDate today) {
    final days = daysRemaining(today);
    if (days < 0) return '${-days} ${-days == 1 ? 'day' : 'days'} overdue';
    if (days == 0) return 'Expires today';
    return '$days ${days == 1 ? 'day' : 'days'} left';
  }

  ExpiryItem copyWith({
    String? title,
    ItemCategory? category,
    LocalDate? expiryDate,
    LocalDate? startDate,
    bool clearStartDate = false,
    String? notes,
    bool? isArchived,
    DateTime? updatedAt,
  }) => ExpiryItem(
    id: id,
    title: title ?? this.title,
    category: category ?? this.category,
    expiryDate: expiryDate ?? this.expiryDate,
    startDate: clearStartDate ? null : startDate ?? this.startDate,
    notes: notes ?? this.notes,
    isArchived: isArchived ?? this.isArchived,
    createdAt: createdAt,
    updatedAt: updatedAt ?? this.updatedAt,
  );
}

final class Reminder {
  const Reminder({
    required this.id,
    required this.itemId,
    required this.offsetDays,
    required this.hour,
    required this.minute,
    required this.enabled,
    required this.notificationId,
  });

  final String id;
  final String itemId;
  final int offsetDays;
  final int hour;
  final int minute;
  final bool enabled;
  final int notificationId;
}

final class Attachment {
  const Attachment({
    required this.id,
    required this.itemId,
    required this.displayName,
    required this.mimeType,
    required this.relativePath,
    required this.createdAt,
    required this.sizeBytes,
  });

  final String id;
  final String itemId;
  final String displayName;
  final String mimeType;
  final String relativePath;
  final DateTime createdAt;
  final int sizeBytes;
}

final class ItemBundle {
  const ItemBundle({
    required this.item,
    this.reminders = const [],
    this.attachments = const [],
  });
  final ExpiryItem item;
  final List<Reminder> reminders;
  final List<Attachment> attachments;
}
