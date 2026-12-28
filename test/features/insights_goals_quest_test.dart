import 'package:drift/drift.dart' show Value;
import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:pocketquest/core/calendar.dart';
import 'package:pocketquest/core/database/app_database.dart';
import 'package:pocketquest/core/database/tables.dart';
import 'package:pocketquest/core/widgets/common.dart';
import 'package:pocketquest/features/goals/goal_repository.dart';
import 'package:pocketquest/features/insights/budget_repository.dart';
import 'package:pocketquest/features/insights/insights_repository.dart';
import 'package:pocketquest/features/ledger/ledger_repository.dart';
import 'package:pocketquest/features/quest/quest_repository.dart';
import 'package:pocketquest/features/quest/quest_rules.dart';
import 'package:pocketquest/features/quest/quest_screen.dart';

void main() {
  late AppDatabase db;
  late LedgerRepository ledger;
  late BudgetRepository budgets;
  late GoalRepository goals;
  late QuestRepository quest;
  setUp(() {
    db = AppDatabase(NativeDatabase.memory());
    ledger = LedgerRepository(db);
    budgets = BudgetRepository(db);
    goals = GoalRepository(db);
    quest = QuestRepository(db);
  });
  tearDown(() => db.close());

  Future<bool> add(
    String id,
    int amount, {
    String category = 'expense-food',
    DateTime? at,
  }) => ledger.addEntry(
    EntryDraft(
      id: id,
      type: category.startsWith('income')
          ? EntryType.income
          : EntryType.expense,
      amountMinor: amount,
      categoryId: category,
      occurredAt: at ?? DateTime(2026, 12, 10, 9),
    ),
  );

  test('T-09, T-10: chart figures equal ledger totals', () async {
    final insights = InsightsRepository(db);
    final december = Period.containing(PeriodKind.month, DateTime(2026, 12));
    expect(
      await insights.watchByCategory(december, EntryType.expense).first,
      isEmpty,
    );
    await add('a', 275000);
    await add('b', 170000, category: 'expense-transport');
    await add('c', 1, at: DateTime(2026, 12, 31, 23, 59));
    await add('d', 999, at: DateTime(2027));
    await add('e', 1500000, category: 'income-salary');

    final totals = await ledger
        .watchTotals(LedgerFilter(period: december))
        .first;
    final shares = await insights
        .watchByCategory(december, EntryType.expense)
        .first;
    final trend = await insights.watchTrend(december, EntryType.expense).first;
    expect(shares.map((s) => (s.category.name, s.minor)), [
      ('Food & dining', 275001),
      ('Transport', 170000),
    ]);
    expect(trend, hasLength(31));
    expect(trend.last, (key: '2026-12-31', minor: 1));
    expect(trend.fold(0, (s, b) => s + b.minor), totals.expense);

    final year = Period.containing(PeriodKind.year, DateTime(2026));
    final months = await insights.watchTrend(year, EntryType.expense).first;
    expect(months, hasLength(12));
    expect(months.last, (key: '2026-12', minor: 445001));
  });

  test('percentages never round up to done', () {
    expect(percent(655, 1000), '65.5%');
    expect(percent(99999, 100000), '99.9%');
    expect(percent(0, 5), '0%');
    expect(percent(3, 2), '150%');
  });

  test('T-11: overall and category budgets do not add up twice', () async {
    await budgets.save(
      id: 'all',
      month: '2026-12',
      categoryId: null,
      limitMinor: 1000,
    );
    await budgets.save(
      id: 'food',
      month: '2026-12',
      categoryId: 'expense-food',
      limitMinor: 400,
    );
    await add('a', 500);
    await add('b', 200, category: 'expense-transport');
    await add('n', 9999, at: DateTime(2027));
    await add('i', 9999, category: 'income-gift');
    final [all, food] = await budgets.watchMonth('2026-12').first;
    expect((all.usedMinor, all.remainingMinor), (700, 300));
    expect((food.category!.name, food.remainingMinor), ('Food & dining', -100));
    await expectLater(
      budgets.save(
        id: 'other',
        month: '2026-12',
        categoryId: 'expense-food',
        limitMinor: 5,
      ),
      throwsA(isA<BudgetExists>()),
    );
    await budgets.archive('food');
    expect(await budgets.watchMonth('2026-12').first, hasLength(1));
  });

  group('T-33: copy last month', () {
    Future<Map<String?, int>> january() async => {
      for (final s in await budgets.watchMonth('2027-01').first)
        s.budget.categoryId: s.budget.limitMinor,
    };
    setUp(() async {
      for (final (id, category, limit) in [
        ('1', null, 1000),
        ('2', 'expense-food', 400),
        ('3', 'expense-bills', 300),
      ]) {
        await budgets.save(
          id: id,
          month: '2026-12',
          categoryId: category,
          limitMinor: limit,
        );
      }
      await add('spent', 123);
      await ledger.setArchived('expense-bills', archived: true);
    });

    test('into an empty month, across new year, twice', () async {
      final first = await budgets.copyLastMonth('2027-01', replace: false);
      expect(first.copied, 2);
      expect(first.skippedArchived, ['Bills']);
      expect(await january(), {null: 1000, 'expense-food': 400});
      final again = await budgets.copyLastMonth('2027-01', replace: false);
      expect(again.copied, 0);
      expect(await january(), hasLength(2));
      expect(await db.select(db.transactions).get(), hasLength(1));
    });

    test('keeps mine unless told to replace', () async {
      await budgets.save(
        id: 'mine',
        month: '2027-01',
        categoryId: 'expense-food',
        limitMinor: 77,
      );
      await budgets.copyLastMonth('2027-01', replace: false);
      expect(await january(), {null: 1000, 'expense-food': 77});
      await budgets.copyLastMonth('2027-01', replace: true);
      expect(await january(), {null: 1000, 'expense-food': 400});
    });
  });

  test('T-12: goals never go below zero or touch the ledger', () async {
    await goals.save(
      id: 'g',
      title: ' Bike ',
      targetMinor: 1000,
      iconKey: 'gift',
    );
    Future<void> log(String id, GoalDirection d, int amount) => goals.log(
      id: id,
      goalId: 'g',
      direction: d,
      amountMinor: amount,
      day: DateTime(2026, 12, 1),
    );
    await log('1', GoalDirection.contribution, 1500);
    await log('1', GoalDirection.contribution, 1500); // a repeated save
    await log('2', GoalDirection.withdrawal, 500);
    await expectLater(
      log('3', GoalDirection.withdrawal, 1001),
      throwsA(isA<NotEnoughSaved>()),
    );
    final status = await goals.watchGoal('g').first;
    expect((status!.goal.title, status.savedMinor), ('Bike', 1000));
    expect((await ledger.watchTotals(const LedgerFilter()).first).net, 0);
    await goals.delete('g');
    expect(await goals.watchGoals().first, isEmpty);
    expect(await db.select(db.goalEntries).get(), isEmpty);
  });

  test('T-13: one award a day, whatever the amount or date', () async {
    expect(await add('a', 1), isTrue);
    expect(await add('b', 9999999, at: DateTime(2020)), isFalse);
    await ledger.deleteEntry('a');
    expect(await add('a', 1), isFalse);
    expect(await quest.watchXp().first, dailyRecordPoints);
  });

  test('a review needs a record in the same week and counts once', () async {
    final now = DateTime(2026, 12, 28);
    expect(await quest.reviewWeek(now), isFalse);
    await add('a', 5, at: now);
    expect(await quest.reviewWeek(now), isTrue);
    expect(await quest.reviewWeek(now), isFalse);
    expect(await quest.reviewWeek(DateTime(2027, 1, 4)), isFalse);
  });

  test('milestones are kept once earned', () async {
    Future<Set<Milestone>> earned() async => {
      for (final e in (await quest.watchMilestones().first).entries)
        if (e.value.earnedAt != null) e.key,
    };
    expect(await earned(), isEmpty);
    await add('a', 5);
    await ledger.saveCategory(
      id: 'c0ffee',
      type: EntryType.expense,
      name: 'Books',
      iconKey: 'other',
    );
    await ledger.deleteEntry('a');
    expect(await earned(), {
      Milestone.firstEntry,
      Milestone.firstExpense,
      Milestone.customCategory,
    });
  });

  test('levels and outfits follow XP', () async {
    expect([0, 99, 100, 320, 2600, 9999].map(levelFor), [1, 1, 2, 3, 8, 8]);
    expect(levelProgress(320), (done: 70, needed: 250));
    expect(levelProgress(2600), isNull);
    await expectLater(quest.wear(Outfit.scarf), throwsStateError);
    await db
        .into(db.xpEvents)
        .insert(
          XpEventsCompanion.insert(awardKey: 'x', points: 100, createdAtUtc: 0),
        );
    await quest.wear(Outfit.scarf);
    expect(
      (await db.select(db.settings).getSingle())
          .toCompanion(false)
          .equippedOutfit,
      const Value('scarf'),
    );
  });
}
