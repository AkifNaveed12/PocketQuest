import 'package:drift/drift.dart';

import '../../core/calendar.dart';
import '../../core/database/app_database.dart';
import 'quest_rules.dart';

typedef MilestoneProgress = ({int count, DateTime? earnedAt});

/// Adds XP once per key. Returns whether it was new.
Future<bool> awardXp(
  AppDatabase db,
  String key,
  int points,
  DateTime now,
) async {
  final added = await db
      .into(db.xpEvents)
      .insertReturningOrNull(
        XpEventsCompanion.insert(
          awardKey: key,
          points: points,
          createdAtUtc: now.toUtc().millisecondsSinceEpoch,
        ),
        mode: InsertMode.insertOrIgnore,
      );
  return added != null;
}

/// Stores every milestone reached so far. Earned ones stay earned when records are deleted.
/// Call inside the transaction that made the change.
Future<void> awardMilestones(AppDatabase db, DateTime now) async {
  final counts = await _milestoneCounts(db).getSingle();
  await db.batch((b) {
    for (final m in Milestone.values) {
      if (counts.read<int>(m.name) < m.target) continue;
      b.insert(
        db.achievements,
        AchievementsCompanion.insert(
          achievementKey: m.name,
          awardedAtUtc: now.toUtc().millisecondsSinceEpoch,
        ),
        mode: InsertMode.insertOrIgnore,
      );
    }
  });
}

/// Recording days come from the XP history, so re-adding or backdating entries adds none.
Selectable<QueryRow> _milestoneCounts(AppDatabase db) {
  String xp(String prefix) =>
      "(SELECT COUNT(*) FROM xp_events WHERE award_key LIKE '$prefix%')";
  String of(Milestone m) => switch (m) {
    Milestone.firstEntry => '(SELECT COUNT(*) FROM transactions)',
    Milestone.recordingDays3 ||
    Milestone.recordingDays7 ||
    Milestone.recordingDays30 => xp('daily-record:'),
    Milestone.firstIncome =>
      "(SELECT COUNT(*) FROM transactions WHERE type = 'income')",
    Milestone.firstExpense =>
      "(SELECT COUNT(*) FROM transactions WHERE type = 'expense')",
    // Built-in categories have IDs like "expense-food"; new ones have UUIDs.
    Milestone.customCategory =>
      "(SELECT COUNT(*) FROM categories WHERE id NOT LIKE type || '-%')",
    Milestone.firstReview || Milestone.threeReviews => xp('weekly-review:'),
    Milestone.firstBudget => '(SELECT COUNT(*) FROM budgets)',
    Milestone.firstGoal => '(SELECT COUNT(*) FROM goals)',
    Milestone.goalLogs4 =>
      '(SELECT COALESCE(MAX(n), 0) FROM (SELECT COUNT(*) AS n '
          "FROM goal_entries WHERE direction = 'contribution' GROUP BY goal_id))",
  };
  return db.customSelect(
    'SELECT ${[for (final m in Milestone.values) '${of(m)} AS ${m.name}'].join(', ')}',
    readsFrom: {
      db.transactions,
      db.categories,
      db.budgets,
      db.goals,
      db.goalEntries,
      db.xpEvents,
    },
  );
}

class QuestRepository {
  QuestRepository(this._db);

  final AppDatabase _db;

  Stream<int> watchXp() {
    final sum = _db.xpEvents.points.sum();
    return (_db.selectOnly(
      _db.xpEvents,
    )..addColumns([sum])).watchSingle().map((r) => r.read(sum) ?? 0);
  }

  /// Whether today's record and this week's review have already earned XP.
  Stream<({bool recordedToday, bool reviewedThisWeek})> watchHabits(
    DateTime now,
  ) {
    final day = 'daily-record:${dayKey(now)}';
    final week = 'weekly-review:${isoWeekKey(now)}';
    return (_db.select(
      _db.xpEvents,
    )..where((x) => x.awardKey.isIn([day, week]))).watch().map((rows) {
      final keys = {for (final r in rows) r.awardKey};
      return (
        recordedToday: keys.contains(day),
        reviewedThisWeek: keys.contains(week),
      );
    });
  }

  /// Opening Insights counts as a review only in a week that has a record.
  Future<bool> reviewWeek(DateTime now) => _db.transaction(() async {
    final week = Period.containing(PeriodKind.week, now);
    final any =
        await (_db.select(_db.transactions)
              ..where(
                (t) =>
                    t.localDate.isBiggerOrEqualValue(week.startKey) &
                    t.localDate.isSmallerThanValue(week.endKey),
              )
              ..limit(1))
            .getSingleOrNull();
    if (any == null) return false;
    final earned = await awardXp(
      _db,
      'weekly-review:${isoWeekKey(now)}',
      weeklyReviewPoints,
      now,
    );
    if (earned) await awardMilestones(_db, now);
    return earned;
  });

  Stream<Map<Milestone, MilestoneProgress>> watchMilestones() {
    // Reads the earned rows whenever any table that feeds a milestone changes.
    return _db
        .customSelect(
          'SELECT 1',
          readsFrom: {
            _db.achievements,
            _db.transactions,
            _db.categories,
            _db.budgets,
            _db.goals,
            _db.goalEntries,
            _db.xpEvents,
          },
        )
        .watch()
        .asyncMap((_) async {
          final counts = await _milestoneCounts(_db).getSingle();
          final earned = {
            for (final a in await _db.select(_db.achievements).get())
              a.achievementKey: DateTime.fromMillisecondsSinceEpoch(
                a.awardedAtUtc,
              ),
          };
          return {
            for (final m in Milestone.values)
              m: (
                count: earned.containsKey(m.name)
                    ? m.target
                    : counts.read<int>(m.name),
                earnedAt: earned[m.name],
              ),
          };
        });
  }

  /// Wears an unlocked outfit, or none.
  Future<void> wear(Outfit? outfit) async {
    if (outfit != null && levelFor(await watchXp().first) < outfit.level) {
      throw StateError('Outfit is locked');
    }
    await _db
        .update(_db.settings)
        .write(SettingsCompanion(equippedOutfit: Value(outfit?.name)));
  }
}
