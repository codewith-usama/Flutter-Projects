import 'package:expiry_box/domain/local_date.dart';
import 'package:expiry_box/domain/models.dart';
import 'package:expiry_box/domain/policies.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  test('stable notification IDs are deterministic and positive', () {
    final first = stableNotificationId('item-1_30');
    expect(first, stableNotificationId('item-1_30'));
    expect(first, greaterThan(0));
    expect(first, isNot(stableNotificationId('item-1_7')));
  });

  test('title validation rejects blank and excessively long values', () {
    expect(validateTitle('  '), isNotNull);
    expect(validateTitle(List.filled(121, 'x').join()), isNotNull);
    expect(validateTitle('Passport'), isNull);
  });

  test('search includes title, category, and notes and respects archive', () {
    final now = DateTime(2026, 9, 19);
    final item = ExpiryItem(
      id: '1',
      title: 'Laptop',
      category: ItemCategory.warranty,
      expiryDate: const LocalDate(2027, 1, 1),
      notes: 'Store receipt',
      createdAt: now,
      updatedAt: now,
    );
    expect(
      applyItemFilter(
        [item],
        filter: ItemFilter.active,
        query: 'receipt',
        now: now,
      ),
      [item],
    );
    expect(
      applyItemFilter([item], filter: ItemFilter.archived, query: '', now: now),
      isEmpty,
    );
  });
}
