import 'package:drift/drift.dart';

import 'tables.dart';

part 'app_database.g.dart';

@DriftDatabase(
  tables: [
    LedgerProfiles,
    Settings,
    Categories,
    Transactions,
    Budgets,
    Goals,
    GoalEntries,
    XpEvents,
    Achievements,
  ],
)
class AppDatabase extends _$AppDatabase {
  AppDatabase(super.executor);

  @override
  int get schemaVersion => 1;

  @override
  MigrationStrategy get migration => MigrationStrategy(
    onCreate: (m) async {
      await m.createAll();
      // One active budget per month and scope. Archived ones do not count.
      await customStatement(
        'CREATE UNIQUE INDEX one_overall_budget ON budgets (period_month) '
        "WHERE is_archived = 0 AND scope = 'overall'",
      );
      await customStatement(
        'CREATE UNIQUE INDEX one_category_budget ON budgets (period_month, category_id) '
        "WHERE is_archived = 0 AND scope = 'category'",
      );
      await into(settings).insert(SettingsCompanion.insert(id: const Value(1)));
      await _seedCategories();
    },
    beforeOpen: (_) => customStatement('PRAGMA foreign_keys = ON'),
  );

  Future<void> _seedCategories() async {
    final now = DateTime.now().toUtc().millisecondsSinceEpoch;
    await batch((b) {
      for (final (type, name, icon) in _defaultCategories) {
        b.insert(
          categories,
          CategoriesCompanion.insert(
            id: '${type.name}-$icon',
            type: type,
            name: name,
            normalizedName: normalizeName(name),
            iconKey: icon,
            createdAtUtc: now,
            updatedAtUtc: now,
          ),
        );
      }
    });
  }
}

/// Trimmed, single-spaced and lowercase, so " food " and "Food" are the same category.
String normalizeName(String name) =>
    name.trim().replaceAll(RegExp(r'\s+'), ' ').toLowerCase();

const _defaultCategories = [
  (EntryType.expense, 'Food & dining', 'food'),
  (EntryType.expense, 'Transport', 'transport'),
  (EntryType.expense, 'Education', 'education'),
  (EntryType.expense, 'Shopping', 'shopping'),
  (EntryType.expense, 'Bills', 'bills'),
  (EntryType.expense, 'Entertainment', 'entertainment'),
  (EntryType.expense, 'Health', 'health'),
  (EntryType.expense, 'Other', 'other'),
  (EntryType.income, 'Pocket money', 'pocket'),
  (EntryType.income, 'Salary', 'salary'),
  (EntryType.income, 'Freelance', 'freelance'),
  (EntryType.income, 'Gift', 'gift'),
  (EntryType.income, 'Refund', 'refund'),
  (EntryType.income, 'Other', 'other'),
];
