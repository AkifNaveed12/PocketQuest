import 'package:drift/drift.dart';

import '../../core/calendar.dart';
import '../../core/database/app_database.dart';
import '../../core/database/tables.dart';
import '../quest/quest_repository.dart';
import '../quest/quest_rules.dart';

/// An entry with the category it belongs to.
typedef LedgerRow = ({Entry entry, Category category});

class Totals {
  const Totals({required this.income, required this.expense});
  final int income, expense;
  int get net => income - expense;
}

/// What the ledger list and its totals show. Both use the same conditions, so they always agree.
class LedgerFilter {
  const LedgerFilter({
    this.type,
    this.categoryId,
    this.period,
    this.query = '',
  });

  final EntryType? type;
  final String? categoryId;
  final Period? period;
  final String query;

  bool get isActive =>
      type != null ||
      categoryId != null ||
      period != null ||
      query.trim().isNotEmpty;

  LedgerFilter copyWith({
    EntryType? Function()? type,
    String? Function()? categoryId,
    Period? Function()? period,
    String? query,
  }) => LedgerFilter(
    type: type == null ? this.type : type(),
    categoryId: categoryId == null ? this.categoryId : categoryId(),
    period: period == null ? this.period : period(),
    query: query ?? this.query,
  );

  @override
  bool operator ==(Object other) =>
      other is LedgerFilter &&
      other.type == type &&
      other.categoryId == categoryId &&
      other.period == period &&
      other.query == query;

  @override
  int get hashCode => Object.hash(type, categoryId, period, query);
}

class EntryDraft {
  const EntryDraft({
    required this.id,
    required this.type,
    required this.amountMinor,
    required this.categoryId,
    required this.occurredAt,
    this.title = '',
    this.note = '',
  });

  /// Chosen when the form opens, so a repeated save cannot create a second entry.
  final String id;
  final EntryType type;
  final int amountMinor;
  final String categoryId;
  final DateTime occurredAt;
  final String title, note;
}

enum CategorySaveResult { saved, duplicate, archivedDuplicate }

class LedgerRepository {
  LedgerRepository(this._db);

  final AppDatabase _db;

  int get _now => DateTime.now().toUtc().millisecondsSinceEpoch;

  // ---- Entries

  /// Returns whether this was the first record of the day, which earns XP.
  Future<bool> addEntry(EntryDraft d) => _db.transaction(() async {
    await _db
        .into(_db.transactions)
        .insert(
          _row(d).copyWith(createdAtUtc: Value(_now)),
          // Same ID means the same save arrived twice. Other violations still throw.
          onConflict: DoNothing(target: [_db.transactions.id]),
        );
    // Keyed by the day of recording, not the date typed on the entry.
    final now = DateTime.now();
    final earned = await awardXp(
      _db,
      'daily-record:${dayKey(now)}',
      dailyRecordPoints,
      now,
    );
    await awardMilestones(_db, now);
    return earned;
  });

  /// With [keepTime] the original moment, day and offset stay as first recorded.
  Future<void> updateEntry(EntryDraft d, {bool keepTime = false}) async {
    var row = _row(d);
    if (keepTime) {
      row = row.copyWith(
        occurredAtUtc: const Value.absent(),
        localDate: const Value.absent(),
        utcOffsetMin: const Value.absent(),
      );
    }
    await _db.transaction(() async {
      await (_db.update(
        _db.transactions,
      )..where((t) => t.id.equals(d.id))).write(row);
      await awardMilestones(_db, DateTime.now());
    });
  }

  Future<void> deleteEntry(String id) =>
      (_db.delete(_db.transactions)..where((t) => t.id.equals(id))).go();

  TransactionsCompanion _row(EntryDraft d) {
    final title = d.title.trim(), note = d.note.trim();
    return TransactionsCompanion(
      id: Value(d.id),
      updatedAtUtc: Value(_now),
      categoryId: Value(d.categoryId),
      type: Value(d.type),
      amountMinor: Value(d.amountMinor),
      occurredAtUtc: Value(d.occurredAt.toUtc().millisecondsSinceEpoch),
      localDate: Value(dayKey(d.occurredAt)),
      utcOffsetMin: Value(d.occurredAt.timeZoneOffset.inMinutes),
      title: Value(title),
      note: Value(note.isEmpty ? null : note),
      searchText: Value('$title\n$note'.toLowerCase()),
    );
  }

  Stream<LedgerRow?> watchEntry(String id) =>
      (_joined()..where(_db.transactions.id.equals(id)))
          .watchSingleOrNull()
          .map((r) => r == null ? null : _toRow(r));

  /// A null [limit] reads everything.
  Stream<List<LedgerRow>> watchEntries(LedgerFilter filter, int? limit) {
    final query = _joined()
      ..where(_matches(filter))
      ..orderBy([
        OrderingTerm.desc(_db.transactions.localDate),
        OrderingTerm.desc(_db.transactions.occurredAtUtc),
        OrderingTerm.desc(_db.transactions.createdAtUtc),
        OrderingTerm.desc(_db.transactions.id),
      ]);
    if (limit != null) query.limit(limit);
    return query.watch().map((rows) => rows.map(_toRow).toList());
  }

  Stream<Totals> watchTotals(LedgerFilter filter) {
    final t = _db.transactions;
    final income = t.amountMinor.sum(
      filter: t.type.equalsValue(EntryType.income),
    );
    final expense = t.amountMinor.sum(
      filter: t.type.equalsValue(EntryType.expense),
    );
    return (_db.selectOnly(t).join([
            innerJoin(
              _db.categories,
              _db.categories.id.equalsExp(t.categoryId),
              useColumns: false,
            ),
          ])
          ..addColumns([income, expense])
          ..where(_matches(filter)))
        .watchSingle()
        .map(
          (r) => Totals(
            income: r.read(income) ?? 0,
            expense: r.read(expense) ?? 0,
          ),
        );
  }

  JoinedSelectStatement _joined() => _db.select(_db.transactions).join([
    innerJoin(
      _db.categories,
      _db.categories.id.equalsExp(_db.transactions.categoryId),
    ),
  ]);

  LedgerRow _toRow(TypedResult r) => (
    entry: r.readTable(_db.transactions),
    category: r.readTable(_db.categories),
  );

  Expression<bool> _matches(LedgerFilter f) {
    final t = _db.transactions;
    final query = f.query.trim().toLowerCase();
    // Typed % and _ are ordinary characters, not wildcards.
    final pattern =
        '%${query.replaceAllMapped(RegExp(r'[\\%_]'), (m) => '\\${m[0]}')}%';
    return Expression.and([
      if (f.type != null) t.type.equalsValue(f.type!),
      if (f.categoryId != null) t.categoryId.equals(f.categoryId!),
      if (f.period != null)
        t.localDate.isBiggerOrEqualValue(f.period!.startKey) &
            t.localDate.isSmallerThanValue(f.period!.endKey),
      if (query.isNotEmpty)
        t.searchText.like(pattern, escapeChar: r'\') |
            _db.categories.normalizedName.like(pattern, escapeChar: r'\'),
    ], ifEmpty: const Constant(true));
  }

  // ---- Categories

  Stream<List<Category>> watchCategories() =>
      (_db.select(_db.categories)..orderBy([
            (c) => OrderingTerm.asc(c.createdAtUtc),
            (c) => OrderingTerm.asc(c.rowId),
          ]))
          .watch();

  Future<CategorySaveResult> saveCategory({
    required String id,
    required EntryType type,
    required String name,
    required String iconKey,
  }) => _db.transaction(() async {
    final normalized = normalizeName(name);
    final clash =
        await (_db.select(_db.categories)..where(
              (c) =>
                  c.type.equalsValue(type) &
                  c.normalizedName.equals(normalized) &
                  c.id.equals(id).not(),
            ))
            .getSingleOrNull();
    if (clash != null) {
      return clash.isArchived
          ? CategorySaveResult.archivedDuplicate
          : CategorySaveResult.duplicate;
    }
    final now = _now;
    await _db
        .into(_db.categories)
        .insert(
          CategoriesCompanion.insert(
            id: id,
            type: type,
            name: name.trim(),
            normalizedName: normalized,
            iconKey: iconKey,
            createdAtUtc: now,
            updatedAtUtc: now,
          ),
          // Type is left out on purpose: it is fixed once created.
          onConflict: DoUpdate(
            (_) => CategoriesCompanion(
              name: Value(name.trim()),
              normalizedName: Value(normalized),
              iconKey: Value(iconKey),
              updatedAtUtc: Value(now),
            ),
          ),
        );
    await awardMilestones(_db, DateTime.now());
    return CategorySaveResult.saved;
  });

  Future<void> setArchived(String id, {required bool archived}) =>
      (_db.update(_db.categories)..where((c) => c.id.equals(id))).write(
        CategoriesCompanion(
          isArchived: Value(archived),
          updatedAtUtc: Value(_now),
        ),
      );

  Future<void> restoreByName(EntryType type, String name) =>
      (_db.update(_db.categories)..where(
            (c) =>
                c.type.equalsValue(type) &
                c.normalizedName.equals(normalizeName(name)),
          ))
          .write(
            CategoriesCompanion(
              isArchived: const Value(false),
              updatedAtUtc: Value(_now),
            ),
          );
}
