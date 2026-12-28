import 'dart:async';

import 'package:clock/clock.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../core/calendar.dart';
import '../core/database/app_database.dart';
import '../core/database/tables.dart';
import '../core/money.dart';
import '../features/data/data_repository.dart';
import '../features/goals/goal_repository.dart';
import '../features/insights/budget_repository.dart';
import '../features/insights/insights_repository.dart';
import '../features/ledger/ledger_repository.dart';
import '../features/quest/quest_repository.dart';
import '../features/settings/settings_repository.dart';

/// Supplied at startup, once the encrypted ledger is open.
final databaseProvider = Provider<AppDatabase>(
  (_) => throw StateError('Ledger is not open'),
);

/// Deletes the ledger and starts over. Supplied at startup.
final eraseProvider = Provider<Future<void> Function()>(
  (_) => throw StateError('Ledger is not open'),
);

/// The phone's current day. Moves on at midnight, and on return to an app left open overnight.
final todayProvider = Provider<DateTime>((ref) {
  final now = clock.now(); // tests can move this one
  final midnight = DateTime(now.year, now.month, now.day + 1);
  final timer = Timer(midnight.difference(now), ref.invalidateSelf);
  final lifecycle = AppLifecycleListener(onResume: ref.invalidateSelf);
  ref.onDispose(() {
    timer.cancel();
    lifecycle.dispose();
  });
  return DateTime(now.year, now.month, now.day);
});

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

final insightsRepositoryProvider = Provider(
  (ref) => InsightsRepository(ref.watch(databaseProvider)),
);
final budgetRepositoryProvider = Provider(
  (ref) => BudgetRepository(ref.watch(databaseProvider)),
);
final goalRepositoryProvider = Provider(
  (ref) => GoalRepository(ref.watch(databaseProvider)),
);
final questRepositoryProvider = Provider(
  (ref) => QuestRepository(ref.watch(databaseProvider)),
);
final dataRepositoryProvider = Provider(
  (ref) => DataRepository(ref.watch(databaseProvider)),
);

final trendProvider = StreamProvider.autoDispose
    .family<List<Bucket>, (Period, EntryType)>(
      (ref, key) =>
          ref.watch(insightsRepositoryProvider).watchTrend(key.$1, key.$2),
    );
final byCategoryProvider = StreamProvider.autoDispose
    .family<List<CategoryTotal>, (Period, EntryType)>(
      (ref, key) =>
          ref.watch(insightsRepositoryProvider).watchByCategory(key.$1, key.$2),
    );

final budgetsProvider = StreamProvider.autoDispose
    .family<List<BudgetStatus>, String>(
      (ref, month) => ref.watch(budgetRepositoryProvider).watchMonth(month),
    );
final budgetProvider = StreamProvider.autoDispose.family<BudgetStatus?, String>(
  (ref, id) => ref.watch(budgetRepositoryProvider).watchBudget(id),
);

final goalsProvider = StreamProvider.autoDispose(
  (ref) => ref.watch(goalRepositoryProvider).watchGoals(),
);
final goalProvider = StreamProvider.autoDispose.family<GoalStatus?, String>(
  (ref, id) => ref.watch(goalRepositoryProvider).watchGoal(id),
);
final goalEntriesProvider = StreamProvider.autoDispose
    .family<List<GoalEntry>, String>(
      (ref, id) => ref.watch(goalRepositoryProvider).watchEntries(id),
    );

final xpProvider = StreamProvider(
  (ref) => ref.watch(questRepositoryProvider).watchXp(),
);
final habitsProvider = StreamProvider.autoDispose(
  (ref) =>
      ref.watch(questRepositoryProvider).watchHabits(ref.watch(todayProvider)),
);
final milestonesProvider = StreamProvider.autoDispose(
  (ref) => ref.watch(questRepositoryProvider).watchMilestones(),
);
