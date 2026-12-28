import 'package:drift/drift.dart';
import 'package:uuid/uuid.dart';

import '../../core/calendar.dart';
import '../../core/database/app_database.dart';
import '../../core/database/tables.dart';
import '../quest/quest_repository.dart';

/// A null [category] means the overall budget.
class BudgetStatus {
  const BudgetStatus(this.budget, this.category, this.usedMinor);
  final Budget budget;
  final Category? category;
  final int usedMinor;

  /// Negative when over the limit.
  int get remainingMinor => budget.limitMinor - usedMinor;
}

class CopyResult {
  const CopyResult(this.copied, this.skippedArchived);
  final int copied;
  final List<String> skippedArchived;
}

/// Another active budget already covers this month and category.
class BudgetExists implements Exception {
  const BudgetExists();
}

class BudgetRepository {
  BudgetRepository(this._db);

  final AppDatabase _db;

  int get _now => DateTime.now().toUtc().millisecondsSinceEpoch;

  /// Active budgets of [month], overall first.
  Stream<List<BudgetStatus>> watchMonth(String month) =>
      _statuses('b.period_month = ? AND b.is_archived = 0', month).watch();

  Stream<BudgetStatus?> watchBudget(String id) =>
      _statuses('b.id = ?', id).watchSingleOrNull();

  Selectable<BudgetStatus> _statuses(String where, String value) => _db
      .customSelect(
        'SELECT b.*, c.id AS cat, '
        '(SELECT COALESCE(SUM(t.amount_minor), 0) FROM transactions t '
        "WHERE t.type = 'expense' "
        "AND t.local_date >= b.period_month || '-01' "
        "AND t.local_date <= b.period_month || '-31' "
        'AND (b.category_id IS NULL OR t.category_id = b.category_id)) AS used, '
        'c.type AS c_type, c.name AS c_name, c.normalized_name AS c_norm, '
        'c.icon_key AS c_icon, c.is_archived AS c_arch, '
        'c.created_at_utc AS c_created, c.updated_at_utc AS c_updated '
        'FROM budgets b LEFT JOIN categories c ON c.id = b.category_id '
        'WHERE $where ORDER BY b.category_id IS NOT NULL, c.name',
        variables: [Variable(value)],
        readsFrom: {_db.budgets, _db.categories, _db.transactions},
      )
      .map(
        (r) => BudgetStatus(
          _db.budgets.map(r.data),
          r.readNullable<String>('cat') == null
              ? null
              : Category(
                  id: r.read('cat'),
                  type: EntryType.values.byName(r.read('c_type')),
                  name: r.read('c_name'),
                  normalizedName: r.read('c_norm'),
                  iconKey: r.read('c_icon'),
                  isArchived: r.read('c_arch'),
                  createdAtUtc: r.read('c_created'),
                  updatedAtUtc: r.read('c_updated'),
                ),
          r.read('used'),
        ),
      );

  /// Creates a budget, or changes the limit of the one with this [id].
  Future<void> save({
    required String id,
    required String month,
    required String? categoryId,
    required int limitMinor,
  }) => _db.transaction(() async {
    final clash =
        await (_db.select(_db.budgets)..where(
              (b) =>
                  b.periodMonth.equals(month) &
                  b.isArchived.equals(false) &
                  b.id.equals(id).not() &
                  _sameTarget(b, categoryId),
            ))
            .getSingleOrNull();
    if (clash != null) throw const BudgetExists();
    await _db
        .into(_db.budgets)
        .insert(
          _new(id, month, categoryId, limitMinor),
          onConflict: DoUpdate(
            (_) => BudgetsCompanion(
              limitMinor: Value(limitMinor),
              updatedAtUtc: Value(_now),
            ),
          ),
        );
    await awardMilestones(_db, DateTime.now());
  });

  Future<void> archive(String id) =>
      (_db.update(_db.budgets)..where((b) => b.id.equals(id))).write(
        BudgetsCompanion(
          isArchived: const Value(true),
          updatedAtUtc: Value(_now),
        ),
      );

  /// Copies last month's limits into [month]. Never reads or writes transactions.
  /// Matching budgets change only when [replace] is true.
  Future<CopyResult> copyLastMonth(String month, {required bool replace}) =>
      _db.transaction(() async {
        final source = await watchMonth(previousMonth(month)).first;
        final existing = {
          for (final s in await watchMonth(month).first)
            s.budget.categoryId: s.budget,
        };
        var copied = 0;
        final skipped = <String>[];
        for (final s in source) {
          if (s.category?.isArchived ?? false) {
            skipped.add(s.category!.name);
            continue;
          }
          final match = existing[s.budget.categoryId];
          if (match == null) {
            await _db
                .into(_db.budgets)
                .insert(
                  _new(
                    const Uuid().v4(),
                    month,
                    s.budget.categoryId,
                    s.budget.limitMinor,
                  ),
                );
            copied++;
          } else if (replace && match.limitMinor != s.budget.limitMinor) {
            await (_db.update(
              _db.budgets,
            )..where((b) => b.id.equals(match.id))).write(
              BudgetsCompanion(
                limitMinor: Value(s.budget.limitMinor),
                updatedAtUtc: Value(_now),
              ),
            );
            copied++;
          }
        }
        return CopyResult(copied, skipped);
      });

  Expression<bool> _sameTarget($BudgetsTable b, String? categoryId) =>
      categoryId == null
      ? b.categoryId.isNull()
      : b.categoryId.equals(categoryId);

  BudgetsCompanion _new(
    String id,
    String month,
    String? categoryId,
    int limit,
  ) => BudgetsCompanion.insert(
    id: id,
    createdAtUtc: _now,
    updatedAtUtc: _now,
    periodMonth: month,
    scope: categoryId == null ? BudgetScope.overall : BudgetScope.category,
    categoryId: Value(categoryId),
    limitMinor: limit,
  );
}
