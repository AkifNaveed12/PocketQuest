import 'dart:convert';

import 'package:drift/drift.dart';

import '../../core/calendar.dart';
import '../../core/database/app_database.dart';
import '../../core/database/tables.dart';
import '../../core/money.dart';
import '../ledger/ledger_repository.dart';
import '../quest/quest_rules.dart';
import 'backup_crypto.dart';
import 'csv_export.dart';

const _format = 1;

/// A checked backup, ready to replace the ledger.
class Backup {
  Backup._(this._data, this.createdAt);

  final _Snapshot _data;
  final DateTime createdAt;

  int get entries => _data.entries.length;
  int get categories => _data.categories.length;
  int get budgets => _data.budgets.length;
  int get goals => _data.goals.length;
}

typedef _Snapshot = ({
  LedgerProfile profile,
  ThemeChoice theme,
  bool companionVisible,
  String? outfit,
  List<Category> categories,
  List<Entry> entries,
  List<Budget> budgets,
  List<Goal> goals,
  List<GoalEntry> goalEntries,
  List<XpEvent> xp,
  List<Achievement> achievements,
});

class DataRepository {
  DataRepository(this._db);

  final AppDatabase _db;

  /// Readable text, oldest entry first.
  Future<Uint8List> exportCsv(Period? period, Currency currency) async {
    final rows = await LedgerRepository(
      _db,
    ).watchEntries(LedgerFilter(period: period), null).first;
    return utf8.encode(ledgerCsv(rows.reversed.toList(), currency));
  }

  Future<Uint8List> createBackup(String passphrase) async {
    // One transaction, so the backup is a single consistent moment.
    final json = await _db.transaction(() async {
      final settings = await _db.select(_db.settings).getSingle();
      Future<List<Object>> all<T extends DataClass>(
        TableInfo<Table, T> table,
      ) async => [
        for (final row in await _db.select(table).get()) row.toJson(),
      ];
      return {
        'format': _format,
        'createdAt': DateTime.now().toUtc().toIso8601String(),
        'profile': (await _db.select(_db.ledgerProfiles).getSingle()).toJson(),
        // Age and app lock belong to this phone and stay out of backups.
        'theme': settings.theme.name,
        'companionVisible': settings.companionVisible,
        'outfit': settings.equippedOutfit,
        'categories': await all(_db.categories),
        'entries': await all(_db.transactions),
        'budgets': await all(_db.budgets),
        'goals': await all(_db.goals),
        'goalEntries': await all(_db.goalEntries),
        'xp': await all(_db.xpEvents),
        'achievements': await all(_db.achievements),
      };
    });
    return sealBackup(utf8.encode(jsonEncode(json)), passphrase);
  }

  /// Decrypts and checks a file. Changes nothing.
  Future<Backup> readBackup(Uint8List file, String passphrase) async {
    final plain = await openBackup(file, passphrase);
    try {
      final json = jsonDecode(utf8.decode(plain)) as Map<String, dynamic>;
      if (json['format'] != _format) throw const BackupUnreadable();
      List<T> rows<T>(String key, T Function(Map<String, dynamic>) read) => [
        for (final row in json[key] as List) read(row as Map<String, dynamic>),
      ];
      final _Snapshot data = (
        profile: LedgerProfile.fromJson(
          json['profile'] as Map<String, dynamic>,
        ),
        theme: ThemeChoice.values.byName(json['theme'] as String),
        companionVisible: json['companionVisible'] as bool,
        outfit: json['outfit'] as String?,
        categories: rows('categories', Category.fromJson),
        entries: rows('entries', Entry.fromJson),
        budgets: rows('budgets', Budget.fromJson),
        goals: rows('goals', Goal.fromJson),
        goalEntries: rows('goalEntries', GoalEntry.fromJson),
        xp: rows('xp', XpEvent.fromJson),
        achievements: rows('achievements', Achievement.fromJson),
      );
      _check(data);
      return Backup._(data, DateTime.parse(json['createdAt'] as String));
    } on BackupUnreadable {
      rethrow;
    } catch (_) {
      // Wrong types, unknown values, missing parts: all mean the same to the user.
      throw const BackupUnreadable();
    }
  }

  /// What the database itself does not enforce.
  void _check(_Snapshot d) {
    void require(bool ok) => ok ? null : throw const BackupUnreadable();
    void day(String key) => require(dayKey(parseDay(key)) == key);

    Currency.fromCode(d.profile.currencyCode);
    require(d.profile.openingMinor.abs() <= maxMinor);
    if (d.outfit != null) Outfit.values.byName(d.outfit!);
    for (final e in d.entries) {
      day(e.localDate);
      require(e.utcOffsetMin.abs() <= 18 * 60);
    }
    for (final b in d.budgets) {
      day('${b.periodMonth}-01');
    }
    for (final g in d.goals) {
      if (g.targetDate != null) day(g.targetDate!);
    }
    final saved = <String, int>{};
    for (final e in d.goalEntries) {
      day(e.localDate);
      final signed = e.direction == GoalDirection.contribution
          ? e.amountMinor
          : -e.amountMinor;
      saved[e.goalId] = (saved[e.goalId] ?? 0) + signed;
    }
    require(saved.values.every((minor) => minor >= 0));
    require(d.xp.every((x) => x.points <= weeklyReviewPoints));
  }

  /// Replaces every record in one transaction. Any error leaves the ledger as it was.
  Future<void> restore(Backup backup) => _db.transaction(() async {
    final d = backup._data;
    for (final table in <TableInfo>[
      _db.goalEntries,
      _db.goals,
      _db.budgets,
      _db.transactions,
      _db.categories,
      _db.xpEvents,
      _db.achievements,
      _db.ledgerProfiles,
    ]) {
      await _db.delete(table).go();
    }
    await _db.into(_db.ledgerProfiles).insert(d.profile);
    await _db.batch((b) {
      b.insertAll(_db.categories, [
        for (final c in d.categories)
          c.copyWith(normalizedName: normalizeName(c.name)),
      ]);
      b.insertAll(_db.transactions, [
        for (final e in d.entries)
          e.copyWith(searchText: '${e.title}\n${e.note ?? ''}'.toLowerCase()),
      ]);
      b.insertAll(_db.budgets, d.budgets);
      b.insertAll(_db.goals, d.goals);
      b.insertAll(_db.goalEntries, d.goalEntries);
      b.insertAll(_db.xpEvents, d.xp);
      b.insertAll(_db.achievements, d.achievements);
    });
    await _db
        .update(_db.settings)
        .write(
          SettingsCompanion(
            theme: Value(d.theme),
            companionVisible: Value(d.companionVisible),
            equippedOutfit: Value(d.outfit),
            onboardingDone: const Value(true),
          ),
        );
  });
}
