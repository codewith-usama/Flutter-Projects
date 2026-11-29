import 'package:expiry_box/domain/local_date.dart';
import 'package:expiry_box/domain/models.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  final timestamp = DateTime.utc(2026, 9, 19);

  ExpiryItem item(LocalDate expiry) => ExpiryItem(
    id: 'item',
    title: 'Passport',
    category: ItemCategory.document,
    expiryDate: expiry,
    createdAt: timestamp,
    updatedAt: timestamp,
  );

  test('status wording covers overdue, today, singular, and plural', () {
    const today = LocalDate(2026, 9, 19);
    expect(
      item(const LocalDate(2026, 9, 18)).statusLabel(today),
      '1 day overdue',
    );
    expect(item(today).statusLabel(today), 'Expires today');
    expect(item(const LocalDate(2026, 9, 20)).statusLabel(today), '1 day left');
    expect(
      item(const LocalDate(2026, 9, 21)).statusLabel(today),
      '2 days left',
    );
  });

  test('copyWith can archive and clear an optional start date', () {
    final original = item(
      const LocalDate(2027, 1, 1),
    ).copyWith(startDate: const LocalDate(2026, 1, 1));
    final changed = original.copyWith(
      isArchived: true,
      clearStartDate: true,
      title: 'Updated',
    );
    expect(changed.isArchived, isTrue);
    expect(changed.startDate, isNull);
    expect(changed.title, 'Updated');
    expect(changed.createdAt, original.createdAt);
  });

  test('unknown persisted categories migrate to Other', () {
    expect(ItemCategory.fromName('future-category'), ItemCategory.other);
    expect(ItemCategory.fromName('vehicle'), ItemCategory.vehicle);
  });
}
