import 'package:drift/drift.dart';

import '../../core/calendar.dart';
import '../../core/database/app_database.dart';
import '../../core/database/tables.dart';
import '../../core/money.dart';

class SettingsRepository {
  SettingsRepository(this._db);

  final AppDatabase _db;

  Stream<Setting> watchSettings() => _db.select(_db.settings).watchSingle();

  Stream<LedgerProfile?> watchProfile() =>
      _db.select(_db.ledgerProfiles).watchSingleOrNull();

  Future<void> _set(SettingsCompanion values) =>
      _db.update(_db.settings).write(values);

  Future<void> setTheme(ThemeChoice theme) =>
      _set(SettingsCompanion(theme: Value(theme)));

  Future<void> setCompanionVisible(bool visible) =>
      _set(SettingsCompanion(companionVisible: Value(visible)));

  /// Leaves out whatever is null.
  Future<void> setLock({bool? enabled, int? timeoutSeconds}) => _set(
    SettingsCompanion(
      appLockEnabled: Value.absentIfNull(enabled),
      lockTimeoutSeconds: Value.absentIfNull(timeoutSeconds),
    ),
  );

  /// Only the band and the day it was given are kept, never the birth month or year.
  Future<void> setAgeBand(AgeBand band, DateTime now) => _set(
    SettingsCompanion(ageBand: Value(band), ageBandSetOn: Value(dayKey(now))),
  );

  /// Creates or edits the profile. Currency is ignored once any amount has been recorded in it.
  Future<void> saveProfile({
    required String name,
    required Currency currency,
    required int openingMinor,
  }) => _db.transaction(() async {
    final trimmed = name.trim();
    final current = await _db.select(_db.ledgerProfiles).getSingleOrNull();
    final locked = current != null && await hasMoneyRecords();
    await _db
        .into(_db.ledgerProfiles)
        .insertOnConflictUpdate(
          LedgerProfilesCompanion.insert(
            id: const Value(1),
            displayName: Value(trimmed.isEmpty ? null : trimmed),
            currencyCode: locked ? current.currencyCode : currency.code,
            openingMinor: Value(openingMinor),
          ),
        );
    await _set(const SettingsCompanion(onboardingDone: Value(true)));
  });

  Future<bool> hasMoneyRecords() async {
    final row = await _db
        .customSelect(
          'SELECT EXISTS (SELECT 1 FROM transactions) '
          'OR EXISTS (SELECT 1 FROM budgets) '
          'OR EXISTS (SELECT 1 FROM goals) AS used',
        )
        .getSingle();
    return row.read<bool>('used');
  }
}
