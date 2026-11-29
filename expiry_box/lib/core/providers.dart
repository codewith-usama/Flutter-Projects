import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../data/attachment_store.dart';
import '../data/database.dart';
import '../data/reminder_scheduler.dart';
import '../domain/contracts.dart';
import '../domain/models.dart';

final nowProvider = Provider<DateTime>((ref) => DateTime.now());

final databaseProvider = Provider<ExpiryDatabase>((ref) {
  final database = ExpiryDatabase();
  ref.onDispose(database.close);
  return database;
});

final itemRepositoryProvider = Provider<ItemRepository>(
  (ref) => ref.watch(databaseProvider),
);

final attachmentStoreProvider = Provider<AttachmentStore>(
  (ref) => PrivateAttachmentStore(),
);

final reminderSchedulerProvider = Provider<ReminderScheduler>(
  (ref) => LocalReminderScheduler(),
);

final itemsProvider = AsyncNotifierProvider<ItemsController, List<ExpiryItem>>(
  ItemsController.new,
);

final class ItemsController extends AsyncNotifier<List<ExpiryItem>> {
  ItemRepository get _repository => ref.read(itemRepositoryProvider);
  ReminderScheduler get _scheduler => ref.read(reminderSchedulerProvider);
  AttachmentStore get _attachments => ref.read(attachmentStoreProvider);

  @override
  Future<List<ExpiryItem>> build() async {
    final items = await _repository.getItems();
    final retainedPaths = <String>{};
    for (final item in items) {
      final bundle = await _repository.getBundle(item.id);
      retainedPaths.addAll(
        bundle?.attachments.map((attachment) => attachment.relativePath) ??
            const [],
      );
    }
    try {
      await _attachments.cleanupOrphans(retainedPaths);
    } catch (_) {
      // A later startup retries cleanup without blocking access to the records.
    }
    return items;
  }

  Future<void> reload() async {
    state = const AsyncLoading<List<ExpiryItem>>();
    state = await AsyncValue.guard(_repository.getItems);
  }

  Future<bool> save(ItemBundle bundle) async {
    final previous = await _repository.getBundle(bundle.item.id);
    try {
      if (previous != null) {
        await _scheduler.cancelForItem(bundle.item.id, previous.reminders);
      }
      await _repository.saveBundle(bundle);
      final removed =
          previous?.attachments.where(
            (old) => !bundle.attachments.any((current) => current.id == old.id),
          ) ??
          const <Attachment>[];
      for (final attachment in removed) {
        try {
          await _attachments.delete(attachment);
        } catch (_) {
          // Orphan cleanup retries on a later maintenance pass.
        }
      }
      var notificationsAllowed = true;
      if (bundle.reminders.any((reminder) => reminder.enabled)) {
        notificationsAllowed = await _scheduler.requestPermission();
        if (notificationsAllowed) {
          await _scheduler.schedule(bundle.item, bundle.reminders);
        }
      }
      state = AsyncData(await _repository.getItems());
      return notificationsAllowed;
    } catch (error, stackTrace) {
      state = AsyncError(error, stackTrace);
      rethrow;
    }
  }

  Future<void> archive(String itemId, bool archived) async {
    final bundle = await _repository.getBundle(itemId);
    if (bundle == null) return;
    await _repository.archiveItem(itemId, archived);
    if (archived) {
      await _scheduler.cancelForItem(itemId, bundle.reminders);
    } else {
      await _scheduler.schedule(
        bundle.item.copyWith(isArchived: false),
        bundle.reminders,
      );
    }
    state = AsyncData(await _repository.getItems());
  }

  Future<void> delete(String itemId) async {
    final bundle = await _repository.getBundle(itemId);
    if (bundle == null) return;
    await _scheduler.cancelForItem(itemId, bundle.reminders);
    final attachments = await _repository.deleteItem(itemId);
    for (final attachment in attachments) {
      try {
        await _attachments.delete(attachment);
      } catch (_) {
        // Database deletion is authoritative; cleanup remains best effort.
      }
    }
    state = AsyncData(await _repository.getItems());
  }
}
