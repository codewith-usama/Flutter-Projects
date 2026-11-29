import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:split_mate/core/domain/models.dart';
import 'package:split_mate/core/services/share_service.dart';
import 'package:split_mate/core/utils/id_generator.dart';
import 'package:split_mate/data/database/app_database.dart';
import 'package:split_mate/data/repositories/split_repository.dart';

final databaseProvider = Provider<AppDatabase>((ref) {
  final database = AppDatabase();
  ref.onDispose(database.close);
  return database;
});

final idGeneratorProvider = Provider<IdGenerator>(
  (ref) => const UuidIdGenerator(),
);

final repositoryProvider = Provider<SplitRepository>((ref) {
  return SplitRepository(
    ref.watch(databaseProvider),
    ref.watch(idGeneratorProvider),
  );
});

final groupSummariesProvider = StreamProvider<List<GroupSummary>>((ref) {
  return ref.watch(repositoryProvider).watchGroupSummaries();
});

final groupLedgerProvider = StreamProvider.family<GroupLedger, String>((
  ref,
  id,
) {
  return ref.watch(repositoryProvider).watchGroupLedger(id);
});

final shareServiceProvider = Provider<ShareService>(
  (ref) => const PlatformShareService(),
);
