import 'package:drift/drift.dart';

import '../../core/calendar.dart';
import '../../core/database/app_database.dart';
import '../../core/database/tables.dart';
import '../quest/quest_repository.dart';

typedef GoalStatus = ({Goal goal, int savedMinor});

class NotEnoughSaved implements Exception {
  const NotEnoughSaved();
}

/// Goals are a separate notebook. Nothing here touches transactions or the recorded balance.
class GoalRepository {
  GoalRepository(this._db);

  final AppDatabase _db;

  int get _now => DateTime.now().toUtc().millisecondsSinceEpoch;

  Stream<List<GoalStatus>> watchGoals() => _statuses().watch();

  Stream<GoalStatus?> watchGoal(String id) => _statuses(id).watchSingleOrNull();

  Selectable<GoalStatus> _statuses([String? id]) => _db
      .customSelect(
        'SELECT g.*, (SELECT COALESCE(SUM(CASE e.direction '
        "WHEN 'contribution' THEN e.amount_minor ELSE -e.amount_minor END), 0) "
        'FROM goal_entries e WHERE e.goal_id = g.id) AS saved '
        'FROM goals g ${id == null ? '' : 'WHERE g.id = ?'} '
        'ORDER BY g.is_archived, g.created_at_utc, g.id',
        variables: [if (id != null) Variable(id)],
        readsFrom: {_db.goals, _db.goalEntries},
      )
      .map((r) => (goal: _db.goals.map(r.data), savedMinor: r.read('saved')));

  Stream<List<GoalEntry>> watchEntries(String goalId) =>
      (_db.select(_db.goalEntries)
            ..where((e) => e.goalId.equals(goalId))
            ..orderBy([
              (e) => OrderingTerm.desc(e.occurredAtUtc),
              (e) => OrderingTerm.desc(e.createdAtUtc),
              (e) => OrderingTerm.desc(e.id),
            ]))
          .watch();

  Future<void> save({
    required String id,
    required String title,
    required int targetMinor,
    required String iconKey,
    DateTime? targetDate,
  }) => _db.transaction(() async {
    final row = GoalsCompanion(
      id: Value(id),
      createdAtUtc: Value(_now),
      updatedAtUtc: Value(_now),
      title: Value(title.trim()),
      targetMinor: Value(targetMinor),
      iconKey: Value(iconKey),
      targetDate: Value(targetDate == null ? null : dayKey(targetDate)),
    );
    await _db
        .into(_db.goals)
        .insert(
          row,
          onConflict: DoUpdate(
            (_) => row.copyWith(createdAtUtc: const Value.absent()),
          ),
        );
    await awardMilestones(_db, DateTime.now());
  });

  /// The balance check and the insert share one transaction, so savings cannot go below zero.
  Future<void> log({
    required String id,
    required String goalId,
    required GoalDirection direction,
    required int amountMinor,
    required DateTime day,
    String memo = '',
  }) => _db.transaction(() async {
    if (direction == GoalDirection.withdrawal) {
      final done = await (_db.select(
        _db.goalEntries,
      )..where((e) => e.id.equals(id))).getSingleOrNull();
      if (done != null) return;
      final status = await _statuses(goalId).getSingle();
      if (amountMinor > status.savedMinor) throw const NotEnoughSaved();
    }
    await _db
        .into(_db.goalEntries)
        .insert(
          GoalEntriesCompanion.insert(
            id: id,
            createdAtUtc: _now,
            updatedAtUtc: _now,
            goalId: goalId,
            direction: direction,
            amountMinor: amountMinor,
            localDate: dayKey(day),
            occurredAtUtc: day.toUtc().millisecondsSinceEpoch,
            memo: Value(memo.trim().isEmpty ? null : memo.trim()),
          ),
          onConflict: DoNothing(target: [_db.goalEntries.id]),
        );
    await awardMilestones(_db, DateTime.now());
  });

  Future<void> setArchived(String id, {required bool archived}) =>
      (_db.update(_db.goals)..where((g) => g.id.equals(id))).write(
        GoalsCompanion(isArchived: Value(archived), updatedAtUtc: Value(_now)),
      );

  Future<void> delete(String id) => _db.transaction(() async {
    await (_db.delete(_db.goalEntries)..where((e) => e.goalId.equals(id))).go();
    await (_db.delete(_db.goals)..where((g) => g.id.equals(id))).go();
  });
}
