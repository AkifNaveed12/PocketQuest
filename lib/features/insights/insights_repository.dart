import 'package:drift/drift.dart';

import '../../core/calendar.dart';
import '../../core/database/app_database.dart';
import '../../core/database/tables.dart';

typedef CategoryTotal = ({Category category, int minor});

/// One bar: a day in a week or month, a month in a year.
typedef Bucket = ({String key, int minor});

class InsightsRepository {
  InsightsRepository(this._db);

  final AppDatabase _db;

  Expression<bool> _in(Period period, EntryType type) {
    final t = _db.transactions;
    return t.type.equalsValue(type) &
        t.localDate.isBiggerOrEqualValue(period.startKey) &
        t.localDate.isSmallerThanValue(period.endKey);
  }

  /// Largest first.
  Stream<List<CategoryTotal>> watchByCategory(Period period, EntryType type) {
    final t = _db.transactions, c = _db.categories;
    final sum = t.amountMinor.sum();
    return (_db.select(c).join([
            innerJoin(t, t.categoryId.equalsExp(c.id), useColumns: false),
          ])
          ..addColumns([sum])
          ..where(_in(period, type))
          ..groupBy([c.id])
          ..orderBy([OrderingTerm.desc(sum), OrderingTerm.asc(c.name)]))
        .watch()
        .map(
          (rows) => [
            for (final r in rows)
              (category: r.readTable(c), minor: r.read(sum)!),
          ],
        );
  }

  /// Every bucket of the period in order, including empty ones.
  Stream<List<Bucket>> watchTrend(Period period, EntryType type) {
    final t = _db.transactions;
    final yearly = period.kind == PeriodKind.year;
    final key = yearly ? t.localDate.substr(1, 7) : t.localDate;
    final sum = t.amountMinor.sum();
    return (_db.selectOnly(t)
          ..addColumns([key, sum])
          ..where(_in(period, type))
          ..groupBy([key]))
        .watch()
        .map((rows) {
          final found = {for (final r in rows) r.read(key)!: r.read(sum)!};
          return [
            for (
              var d = period.start;
              d.isBefore(period.end);
              d = yearly
                  ? DateTime.utc(d.year, d.month + 1)
                  : DateTime.utc(d.year, d.month, d.day + 1)
            )
              (
                key: yearly ? monthKey(d) : dayKey(d),
                minor: found[yearly ? monthKey(d) : dayKey(d)] ?? 0,
              ),
          ];
        });
  }
}
