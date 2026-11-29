import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../data/database/app_database.dart';
import '../../data/providers.dart';

final diagnosticHistoryProvider =
    FutureProvider.autoDispose<List<SessionWithChecks>>((ref) {
      return ref.watch(databaseProvider).recentDiagnostics();
    });

final dnsHistoryProvider = FutureProvider.autoDispose<List<LookupWithAnswers>>((
  ref,
) {
  return ref.watch(databaseProvider).recentDnsLookups();
});

Future<void> clearDiagnosticHistory(WidgetRef ref) async {
  await ref.read(databaseProvider).clearAllHistory();
  ref.invalidate(diagnosticHistoryProvider);
  ref.invalidate(dnsHistoryProvider);
}
