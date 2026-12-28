import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../core/database/app_database.dart';
import '../core/money.dart';
import '../features/ledger/ledger_repository.dart';
import '../features/settings/settings_repository.dart';

/// Supplied at startup, once the encrypted ledger is open.
final databaseProvider = Provider<AppDatabase>(
  (_) => throw StateError('Ledger is not open'),
);

final settingsRepositoryProvider = Provider(
  (ref) => SettingsRepository(ref.watch(databaseProvider)),
);
final ledgerRepositoryProvider = Provider(
  (ref) => LedgerRepository(ref.watch(databaseProvider)),
);

final settingsProvider = StreamProvider(
  (ref) => ref.watch(settingsRepositoryProvider).watchSettings(),
);
final profileProvider = StreamProvider(
  (ref) => ref.watch(settingsRepositoryProvider).watchProfile(),
);
final currencyProvider = Provider((ref) {
  final code = ref.watch(profileProvider).value?.currencyCode;
  return code == null ? Currency.pkr : Currency.fromCode(code);
});

final categoriesProvider = StreamProvider(
  (ref) => ref.watch(ledgerRepositoryProvider).watchCategories(),
);
final totalsProvider = StreamProvider.autoDispose.family<Totals, LedgerFilter>(
  (ref, filter) => ref.watch(ledgerRepositoryProvider).watchTotals(filter),
);
final entriesProvider = StreamProvider.autoDispose
    .family<List<LedgerRow>, (LedgerFilter, int)>((ref, key) {
      final (filter, limit) = key;
      return ref.watch(ledgerRepositoryProvider).watchEntries(filter, limit);
    });
final entryProvider = StreamProvider.autoDispose.family<LedgerRow?, String>(
  (ref, id) => ref.watch(ledgerRepositoryProvider).watchEntry(id),
);
