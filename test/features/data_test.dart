import 'dart:convert';
import 'dart:io';
import 'dart:typed_data';

import 'package:drift/drift.dart' show DataClass;
import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:pocketquest/core/database/app_database.dart';
import 'package:pocketquest/core/database/open_database.dart';
import 'package:pocketquest/core/database/tables.dart';
import 'package:pocketquest/core/money.dart';
import 'package:pocketquest/features/data/backup_crypto.dart';
import 'package:pocketquest/features/data/csv_export.dart';
import 'package:pocketquest/features/data/data_repository.dart';
import 'package:pocketquest/features/goals/goal_repository.dart';
import 'package:pocketquest/features/insights/budget_repository.dart';
import 'package:pocketquest/features/ledger/ledger_repository.dart';
import 'package:pocketquest/features/settings/settings_repository.dart';

const _pass = 'correct horse';

class _Keys implements KeyStore {
  String? key;
  @override
  Future<String?> read() async => key;
  @override
  Future<void> write(String k) async => key = k;
  @override
  Future<void> delete() async => key = null;
}

Future<void> _fill(AppDatabase db, {String title = 'Lunch دوپہر'}) async {
  final settings = SettingsRepository(db);
  await settings.setAgeBand(AgeBand.from15, DateTime(2026));
  await settings.saveProfile(
    name: 'Sam',
    currency: Currency.gbp,
    openingMinor: -50,
  );
  await LedgerRepository(db).addEntry(
    EntryDraft(
      id: 'a',
      type: EntryType.expense,
      amountMinor: 35025,
      categoryId: 'expense-food',
      occurredAt: DateTime(2026, 12, 28, 13, 5),
      title: title,
      note: 'line one\n"quoted", 🎉',
    ),
  );
  await BudgetRepository(
    db,
  ).save(id: 'b', month: '2026-12', categoryId: null, limitMinor: 9);
  final goals = GoalRepository(db);
  await goals.save(id: 'g', title: 'Bike', targetMinor: 9, iconKey: 'gift');
  await goals.log(
    id: 'l',
    goalId: 'g',
    direction: GoalDirection.contribution,
    amountMinor: 4,
    day: DateTime(2026, 12, 1),
  );
}

Future<String> _dump(AppDatabase db) async => jsonEncode([
  for (final table in db.allTables)
    if (table != db.settings)
      [
        for (final row in await db.select(table).get())
          (row as DataClass).toJson(),
      ],
]);

void main() {
  late AppDatabase db;
  setUp(() => db = AppDatabase(NativeDatabase.memory()));
  tearDown(() => db.close());

  test('T-18: CSV quotes text and disarms formulas', () async {
    expect(csvText('=1+1'), '"\'=1+1"');
    expect(csvText('  @SUM(A1)'), '"\'  @SUM(A1)"');
    expect(csvText('\t=1'), '"\'\t=1"');
    expect(csvText('say "hi", ok'), '"say ""hi"", ok"');
    await _fill(db, title: '-2+3');
    final csv = utf8.decode(
      await DataRepository(db).exportCsv(null, Currency.gbp),
      allowMalformed: false,
    );
    expect(csv, contains('Date,Time,Type,Category,Amount,Currency'));
    expect(
      csv,
      contains(
        '2026-12-28,13:05,Expense,"Food & dining",350.25,GBP,"\'-2+3",'
        '"line one\n""quoted"", 🎉"\r\n',
      ),
    );
  });

  group('T-19', () {
    late Uint8List file;
    setUp(() async {
      await _fill(db);
      file = await DataRepository(db).createBackup(_pass);
    });

    test('restores everything into another ledger', () async {
      final other = AppDatabase(NativeDatabase.memory());
      addTearDown(other.close);
      await SettingsRepository(other).setLock(enabled: true);
      final target = DataRepository(other);
      final backup = await target.readBackup(file, _pass);
      expect((backup.entries, backup.budgets, backup.goals), (1, 1, 1));
      await target.restore(backup);
      expect(await _dump(other), await _dump(db));
      final settings = await other.select(other.settings).getSingle();
      // Lock and age belong to the phone, not the backup.
      expect((settings.appLockEnabled, settings.ageBand), (true, null));
      expect(settings.onboardingDone, isTrue);
      await target.restore(backup); // again, over existing records
      expect(await _dump(other), await _dump(db));
    });

    test('reveals nothing and uses fresh randomness', () async {
      final text = latin1.decode(file);
      expect(text, isNot(contains('Bike')));
      expect(text, isNot(contains('categories')));
      expect(await DataRepository(db).createBackup(_pass), isNot(file));
    });

    test('refuses wrong, damaged, foreign and oversized files', () async {
      final data = DataRepository(db);
      final before = await _dump(db);
      Uint8List flip(int at) => Uint8List.fromList(file)..[at] ^= 1;
      await expectLater(
        data.readBackup(file, 'wrong horse'),
        throwsA(isA<BackupLocked>()),
      );
      for (final bad in [
        flip(20), // salt
        flip(35), // nonce
        flip(60), // text
        flip(file.length - 1), // tag
        file.sublist(0, file.length - 5),
      ]) {
        await expectLater(
          data.readBackup(bad, _pass),
          throwsA(isA<BackupLocked>()),
        );
      }
      for (final bad in [
        Uint8List(0),
        Uint8List(500),
        file.sublist(0, 30),
        flip(0),
        flip(4), // version
        flip(5), // asks for gigabytes of memory
        Uint8List(maxBackupBytes + 1)..setAll(0, file),
      ]) {
        await expectLater(
          () async => data.readBackup(bad, _pass),
          throwsA(isA<BackupUnreadable>()),
        );
      }
      expect(await _dump(db), before);
    });

    test('a file that breaks the rules changes nothing', () async {
      final data = DataRepository(db);
      final plain = utf8.decode(await openBackup(file, _pass));
      Future<Uint8List> edited(String from, String to) {
        expect(plain, contains(from));
        return sealBackup(utf8.encode(plain.replaceAll(from, to)), _pass);
      }

      for (final (from, to) in [
        ('"format":1', '"format":2'),
        ('"GBP"', '"XYZ"'),
        ('"contribution"', '"withdrawal"'),
        ('"localDate":"2026-12-28"', '"localDate":"2026-02-31"'),
        ('"entries":[', '"entries":[7,'),
      ]) {
        await expectLater(
          data.readBackup(await edited(from, to), _pass),
          throwsA(isA<BackupUnreadable>()),
          reason: to,
        );
      }

      // Passes the first checks, then breaks a database rule half way through.
      final before = await _dump(db);
      for (final (from, to) in [
        ('"amountMinor":35025', '"amountMinor":-1'),
        ('"categoryId":"expense-food"', '"categoryId":"income-gift"'),
      ]) {
        final backup = await data.readBackup(await edited(from, to), _pass);
        await expectLater(data.restore(backup), throwsA(anything), reason: to);
        expect(await _dump(db), before, reason: to);
      }
    });
  });

  test(
    'T-20: delete all removes the file and key, then starts clean',
    () async {
      final folder = Directory.systemTemp.createTempSync('pq');
      addTearDown(() => folder.deleteSync(recursive: true));
      final file = File('${folder.path}/ledger.db');
      final keys = _Keys();
      var ledger = await openLedger(file, keys);
      await _fill(ledger);
      final oldKey = keys.key;
      await ledger.close();
      await deleteLedger(file, keys);
      expect(folder.listSync(), isEmpty);
      expect(keys.key, isNull);
      ledger = await openLedger(file, keys);
      expect(await ledger.select(ledger.transactions).get(), isEmpty);
      expect(keys.key, isNot(oldKey));
      await ledger.close();
    },
  );
}
