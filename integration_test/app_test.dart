import 'dart:io';

import 'package:flutter/foundation.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:integration_test/integration_test.dart';
import 'package:path/path.dart' as p;
import 'package:path_provider/path_provider.dart';
import 'package:pocketquest/app/app.dart';
import 'package:pocketquest/core/calendar.dart';
import 'package:pocketquest/core/database/app_database.dart';
import 'package:pocketquest/core/database/open_database.dart';
import 'package:pocketquest/core/database/tables.dart';
import 'package:pocketquest/core/money.dart';
import 'package:pocketquest/features/insights/insights_repository.dart';
import 'package:pocketquest/features/ledger/ledger_repository.dart';
import 'package:pocketquest/features/settings/settings_repository.dart';

import '../test/cipher_check.dart';

/// Uses the real Android Keystore under its own name, so it never touches a real ledger's key.
const _keys = SecureKeyStore(name: 'integration_test_key');

void main() {
  IntegrationTestWidgetsFlutterBinding.ensureInitialized();

  test('bundled SQLite encrypts on Android', checkCipher);

  testWidgets('T-26: 10,000 records stay quick', (tester) async {
    final folder = await getTemporaryDirectory();
    final file = File(p.join(folder.path, 'speed_test.db'));
    addTearDown(() => deleteLedger(file, _keys));
    if (file.existsSync()) file.deleteSync();
    final db = await openLedger(file, _keys);
    final now = DateTime.now().millisecondsSinceEpoch;
    await db.batch(
      (b) => b.insertAll(db.transactions, [
        for (var i = 0; i < 10000; i++)
          TransactionsCompanion.insert(
            id: 'speed-$i',
            createdAtUtc: now,
            updatedAtUtc: now,
            categoryId: 'expense-food',
            type: EntryType.expense,
            amountMinor: i + 1,
            occurredAtUtc: now - i * 3600000,
            localDate: dayKey(DateTime.now().subtract(Duration(hours: i))),
            utcOffsetMin: 0,
            title: 'Entry $i',
            searchText: 'entry $i\n',
          ),
      ]),
    );
    final ledger = LedgerRepository(db);
    final year = Period.containing(PeriodKind.year, DateTime.now());
    for (final (name, read) in <(String, Future<void> Function())>[
      ('totals', () => ledger.watchTotals(const LedgerFilter()).first),
      ('first page', () => ledger.watchEntries(const LedgerFilter(), 50).first),
      (
        'search',
        () => ledger.watchEntries(const LedgerFilter(query: '9999'), 50).first,
      ),
      (
        'year chart',
        () => InsightsRepository(db).watchTrend(year, EntryType.expense).first,
      ),
    ]) {
      final watch = Stopwatch()..start();
      await read();
      debugPrint('SPEED $name ${watch.elapsedMilliseconds} ms');
      // Loose, because CI emulators are slow. The printed figures are the measurement.
      expect(watch.elapsedMilliseconds, lessThan(2000), reason: name);
    }
    await db.close();
  });

  testWidgets('an encrypted ledger survives a restart', (tester) async {
    final folder = await getTemporaryDirectory();
    final file = File(p.join(folder.path, 'integration_test.db'));
    void clean() {
      for (final end in ['', '-wal', '-shm', '-journal']) {
        final f = File('${file.path}$end');
        if (f.existsSync()) f.deleteSync();
      }
    }

    clean();
    addTearDown(() async {
      clean();
      await _keys.delete();
    });

    var db = await openLedger(file, _keys);
    final settings = SettingsRepository(db);
    await settings.setAgeBand(AgeBand.from15, DateTime.now());
    await settings.saveProfile(
      name: 'Sam',
      currency: Currency.gbp,
      openingMinor: 100000,
    );
    await LedgerRepository(db).addEntry(
      EntryDraft(
        id: 'one',
        type: EntryType.expense,
        amountMinor: 35025,
        categoryId: 'expense-food',
        occurredAt: DateTime.now(),
        title: 'Lunch',
      ),
    );
    await db.close();
    expect(
      String.fromCharCodes(file.readAsBytesSync().take(15)),
      isNot('SQLite format 3'),
    );

    db = await openLedger(file, _keys);
    await tester.pumpWidget(
      PocketQuestApp(open: () async => db, erase: () async {}),
    );
    for (var i = 0; i < 50 && find.text('Lunch').evaluate().isEmpty; i++) {
      await tester.pump(const Duration(milliseconds: 100));
    }
    expect(find.text('Hi, Sam'), findsOneWidget);
    expect(find.text('£649.75'), findsOneWidget);
    expect(find.text('Lunch'), findsOneWidget);
    await db.close();
  });
}
