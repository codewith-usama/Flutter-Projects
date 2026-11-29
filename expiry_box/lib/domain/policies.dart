import 'models.dart';
import 'local_date.dart';

String? validateTitle(String? value) {
  final title = value?.trim() ?? '';
  if (title.isEmpty) return 'Enter a title';
  if (title.length > 120) return 'Use 120 characters or fewer';
  return null;
}

int stableNotificationId(String reminderId) {
  // 32-bit FNV-1a, kept positive for Android notification APIs.
  var hash = 0x811c9dc5;
  for (final unit in reminderId.codeUnits) {
    hash ^= unit;
    hash = (hash * 0x01000193) & 0x7fffffff;
  }
  return hash == 0 ? 1 : hash;
}

List<ExpiryItem> applyItemFilter(
  Iterable<ExpiryItem> source, {
  required ItemFilter filter,
  required String query,
  required DateTime now,
  ItemCategory? category,
}) {
  final today = LocalDate.fromDateTime(now);
  final normalizedQuery = query.trim().toLowerCase();
  final result = source.where((item) {
    final days = item.daysRemaining(today);
    final matchesFilter = switch (filter) {
      ItemFilter.active => !item.isArchived,
      ItemFilter.overdue => !item.isArchived && days < 0,
      ItemFilter.upcoming => !item.isArchived && days >= 0,
      ItemFilter.archived => item.isArchived,
    };
    final matchesCategory = category == null || item.category == category;
    final haystack = '${item.title} ${item.category.label} ${item.notes}'
        .toLowerCase();
    return matchesFilter &&
        matchesCategory &&
        (normalizedQuery.isEmpty || haystack.contains(normalizedQuery));
  }).toList();
  result.sort((a, b) => a.expiryDate.compareTo(b.expiryDate));
  return result;
}
