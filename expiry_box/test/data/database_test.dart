import 'package:drift/native.dart';
import 'package:expiry_box/data/database.dart';
import 'package:expiry_box/domain/local_date.dart';
import 'package:expiry_box/domain/models.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  late ExpiryDatabase database;

  setUp(() => database = ExpiryDatabase.forTesting(NativeDatabase.memory()));
  tearDown(() => database.close());

  test('saves, reads, updates, and deletes a complete item bundle', () async {
    final now = DateTime.utc(2026, 9, 19);
    final item = ExpiryItem(
      id: 'item-1',
      title: 'Passport',
      category: ItemCategory.document,
      expiryDate: const LocalDate(2027, 2, 3),
      notes: 'Renew early',
      createdAt: now,
      updatedAt: now,
    );
    final reminder = Reminder(
      id: 'item-1_30',
      itemId: item.id,
      offsetDays: 30,
      hour: 9,
      minute: 0,
      enabled: true,
      notificationId: 42,
    );
    await database.saveBundle(ItemBundle(item: item, reminders: [reminder]));

    final loaded = await database.getBundle(item.id);
    expect(loaded?.item.title, 'Passport');
    expect(loaded?.reminders.single.offsetDays, 30);

    await database.archiveItem(item.id, true);
    expect((await database.getBundle(item.id))?.item.isArchived, isTrue);

    expect(await database.deleteItem(item.id), isEmpty);
    expect(await database.getBundle(item.id), isNull);
  });
}
