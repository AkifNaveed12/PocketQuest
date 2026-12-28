import 'package:drift/drift.dart';

import '../money.dart';

enum EntryType { expense, income }

enum BudgetScope { overall, category }

enum GoalDirection { contribution, withdrawal }

/// Only what the 15+ rule needs.
enum AgeBand { under15, from15 }

enum ThemeChoice { system, light, dark }

mixin _Stamps on Table {
  TextColumn get id => text()();
  IntColumn get createdAtUtc => integer()();
  IntColumn get updatedAtUtc => integer()();

  @override
  Set<Column> get primaryKey => {id};
}

// Must be a table constraint: Drift silently drops column constraints that are not plain literals.
String _amount(String column) => 'CHECK ($column BETWEEN 1 AND $maxMinor)';

/// Exactly one row (id 1).
class LedgerProfiles extends Table {
  IntColumn get id => integer().customConstraint('NOT NULL CHECK (id = 1)')();
  TextColumn get displayName => text().withLength(max: 40).nullable()();
  TextColumn get currencyCode => text()();
  IntColumn get openingMinor => integer().withDefault(const Constant(0))();

  @override
  Set<Column> get primaryKey => {id};
}

/// Exactly one row (id 1). Age and lock columns are never exported to backups.
class Settings extends Table {
  IntColumn get id => integer().customConstraint('NOT NULL CHECK (id = 1)')();
  TextColumn get theme =>
      textEnum<ThemeChoice>().withDefault(const Constant('system'))();
  BoolColumn get onboardingDone =>
      boolean().withDefault(const Constant(false))();
  BoolColumn get companionVisible =>
      boolean().withDefault(const Constant(true))();
  BoolColumn get appLockEnabled =>
      boolean().withDefault(const Constant(false))();
  IntColumn get lockTimeoutSeconds =>
      integer().withDefault(const Constant(0))();
  TextColumn get ageBand => textEnum<AgeBand>().nullable()();
  TextColumn get ageBandSetOn => text().nullable()();
  TextColumn get equippedOutfit => text().nullable()();

  @override
  Set<Column> get primaryKey => {id};
}

@DataClassName('Category')
class Categories extends Table with _Stamps {
  TextColumn get type => textEnum<EntryType>()();
  TextColumn get name => text().withLength(min: 1, max: 40)();
  TextColumn get normalizedName => text()();
  TextColumn get iconKey => text()();
  BoolColumn get isArchived => boolean().withDefault(const Constant(false))();

  @override
  List<Set<Column>> get uniqueKeys => [
    {type, normalizedName},
    {id, type}, // target of the transactions foreign key
  ];
}

/// The composite key makes an expense in an income category impossible, not just invalid.
@DataClassName('Entry')
@TableIndex(name: 'entries_by_day', columns: {#localDate, #occurredAtUtc, #id})
@TableIndex(name: 'entries_by_category', columns: {#categoryId, #localDate})
class Transactions extends Table with _Stamps {
  TextColumn get categoryId => text()();
  TextColumn get type => textEnum<EntryType>()();
  IntColumn get amountMinor => integer()();
  IntColumn get occurredAtUtc => integer()();
  TextColumn get localDate => text().withLength(min: 10, max: 10)();
  IntColumn get utcOffsetMin => integer()();
  TextColumn get title => text().withLength(max: 120)();
  TextColumn get note => text().withLength(max: 2000).nullable()();

  /// Title and note lowercased in Dart, because SQLite LIKE only folds ASCII.
  TextColumn get searchText => text()();

  @override
  List<String> get customConstraints => [
    'FOREIGN KEY (category_id, type) REFERENCES categories (id, type)',
    _amount('amount_minor'),
  ];
}

class Budgets extends Table with _Stamps {
  TextColumn get periodMonth => text().withLength(min: 7, max: 7)();
  TextColumn get scope => textEnum<BudgetScope>()();
  TextColumn get categoryId => text().nullable().references(Categories, #id)();
  IntColumn get limitMinor => integer()();
  BoolColumn get isArchived => boolean().withDefault(const Constant(false))();

  @override
  List<String> get customConstraints => [
    "CHECK ((scope = 'overall') = (category_id IS NULL))",
    _amount('limit_minor'),
  ];
}

class Goals extends Table with _Stamps {
  TextColumn get title => text().withLength(min: 1, max: 60)();
  IntColumn get targetMinor => integer()();
  TextColumn get targetDate => text().nullable()();
  TextColumn get iconKey => text()();
  BoolColumn get isArchived => boolean().withDefault(const Constant(false))();

  @override
  List<String> get customConstraints => [_amount('target_minor')];
}

@DataClassName('GoalEntry')
@TableIndex(name: 'goal_entries_by_goal', columns: {#goalId, #occurredAtUtc})
class GoalEntries extends Table with _Stamps {
  TextColumn get goalId => text().references(Goals, #id)();
  TextColumn get direction => textEnum<GoalDirection>()();
  IntColumn get amountMinor => integer()();
  TextColumn get localDate => text().withLength(min: 10, max: 10)();
  IntColumn get occurredAtUtc => integer()();
  TextColumn get memo => text().withLength(max: 200).nullable()();

  @override
  List<String> get customConstraints => [_amount('amount_minor')];
}

/// One row per award key, so a retry or re-added entry can never earn twice.
class XpEvents extends Table {
  TextColumn get awardKey => text()();
  IntColumn get points =>
      integer().customConstraint('NOT NULL CHECK (points > 0)')();
  IntColumn get createdAtUtc => integer()();

  @override
  Set<Column> get primaryKey => {awardKey};
}

class Achievements extends Table {
  TextColumn get achievementKey => text()();
  IntColumn get awardedAtUtc => integer()();

  @override
  Set<Column> get primaryKey => {achievementKey};
}
