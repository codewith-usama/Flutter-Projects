import 'models.dart';

abstract interface class ItemRepository {
  Future<List<ExpiryItem>> getItems();
  Future<ItemBundle?> getBundle(String itemId);
  Future<void> saveBundle(ItemBundle bundle);
  Future<List<Attachment>> deleteItem(String itemId);
  Future<void> archiveItem(String itemId, bool archived);
}

abstract interface class ReminderScheduler {
  Future<bool> requestPermission();
  Future<void> schedule(ExpiryItem item, Iterable<Reminder> reminders);
  Future<void> cancelForItem(String itemId, Iterable<Reminder> reminders);
}

abstract interface class AttachmentStore {
  Future<Attachment?> pickImage(String itemId);
  Future<Attachment?> pickDocument(String itemId);
  Future<void> open(Attachment attachment);
  Future<void> delete(Attachment attachment);
  Future<void> cleanupOrphans(Set<String> retainedRelativePaths);
}
