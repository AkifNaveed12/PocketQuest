import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:integration_test/integration_test.dart';
import 'package:path/path.dart' as p;
import 'package:path_provider/path_provider.dart';
import 'package:pocketquest/app/app.dart';
import 'package:pocketquest/core/database/open_database.dart';
import 'package:pocketquest/core/database/tables.dart';
import 'package:pocketquest/core/money.dart';
import 'package:pocketquest/features/ledger/ledger_repository.dart';
import 'package:pocketquest/features/settings/settings_repository.dart';

import '../test/cipher_check.dart';

/// Uses the real Android Keystore under its own name, so it never touches a real ledger's key.
const _keys = SecureKeyStore(name: 'integration_test_key');

void main() {
  IntegrationTestWidgetsFlutterBinding.ensureInitialized();

  test('bundled SQLite encrypts on Android', checkCipher);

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
    await settings.setAgeBand(AgeBand.adult, DateTime.now());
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
    await tester.pumpWidget(PocketQuestApp(open: () async => db));
    for (var i = 0; i < 50 && find.text('Lunch').evaluate().isEmpty; i++) {
      await tester.pump(const Duration(milliseconds: 100));
    }
    expect(find.text('Hi, Sam'), findsOneWidget);
    expect(find.text('£649.75'), findsOneWidget);
    expect(find.text('Lunch'), findsOneWidget);
    await db.close();
  });
}
