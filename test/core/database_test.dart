import 'dart:io';

import 'package:drift/drift.dart' show Value;
import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:path/path.dart' as p;
import 'package:pocketquest/core/database/app_database.dart';
import 'package:pocketquest/core/database/open_database.dart';
import 'package:pocketquest/core/database/tables.dart';

class MemoryKeys implements KeyStore {
  String? value;
  @override
  Future<String?> read() async => value;
  @override
  Future<void> write(String key) async => value = key;
  @override
  Future<void> delete() async => value = null;
}

TransactionsCompanion entry({
  String id = 'e1',
  String category = 'expense-food',
  EntryType type = EntryType.expense,
  int amount = 35025,
}) => TransactionsCompanion.insert(
  id: id,
  createdAtUtc: 0,
  updatedAtUtc: 0,
  categoryId: category,
  type: type,
  amountMinor: amount,
  occurredAtUtc: 0,
  localDate: '2026-12-28',
  utcOffsetMin: 300,
  title: 'Lunch',
  searchText: 'lunch',
);

void main() {
  group('encrypted file', () {
    late Directory dir;
    late File file;
    late MemoryKeys keys;
    setUp(() {
      dir = Directory.systemTemp.createTempSync('pq_db');
      file = File(p.join(dir.path, 'ledger.db'));
      keys = MemoryKeys();
    });
    tearDown(() => dir.deleteSync(recursive: true));

    test('survives a restart and is unreadable on disk', () async {
      var db = await openLedger(file, keys);
      await db.into(db.transactions).insert(entry());
      await db.close();
      expect(keys.value, hasLength(64));
      expect(
        String.fromCharCodes(file.readAsBytesSync()),
        isNot(contains('Lunch')),
      );

      db = await openLedger(file, keys);
      expect((await db.select(db.transactions).getSingle()).title, 'Lunch');
      await db.close();
    });

    test('T-16: wrong or missing key fails and keeps the file', () async {
      await (await openLedger(file, keys)).close();
      final before = file.readAsBytesSync();

      keys.value = 'f' * 64;
      await expectLater(openLedger(file, keys), throwsA(anything));
      keys.value = null;
      await expectLater(
        openLedger(file, keys),
        throwsA(isA<DatabaseKeyMissing>()),
      );
      expect(keys.value, isNull, reason: 'no replacement key');
      expect(file.readAsBytesSync(), before);
    });
  });

  group('rules', () {
    late AppDatabase db;
    setUp(() => db = AppDatabase(NativeDatabase.memory()));
    tearDown(() => db.close());

    test('seeds categories and one settings row', () async {
      expect(await db.select(db.categories).get(), hasLength(14));
      final settings = await db.select(db.settings).getSingle();
      expect(settings.onboardingDone, isFalse);
      expect(settings.ageBand, isNull);
    });

    test('refuses bad amounts and mismatched categories', () async {
      Future<void> add(TransactionsCompanion e) =>
          db.into(db.transactions).insert(e);
      await expectLater(add(entry(amount: 0)), throwsA(anything));
      await expectLater(add(entry(amount: -1)), throwsA(anything));
      await expectLater(add(entry(category: 'income-gift')), throwsA(anything));
      await expectLater(add(entry(category: 'nope')), throwsA(anything));
      await add(entry());
      await expectLater(add(entry()), throwsA(anything), reason: 'same ID');
      expect(await db.select(db.transactions).get(), hasLength(1));
    });

    test('every money table limits its amount', () async {
      for (final table in [
        'transactions',
        'budgets',
        'goals',
        'goal_entries',
      ]) {
        final row = await db
            .customSelect("SELECT sql FROM sqlite_master WHERE name = '$table'")
            .getSingle();
        expect(row.data['sql'], contains('BETWEEN 1 AND 1000000000000'));
      }
    });

    test('allows one active budget per scope and month', () async {
      Future<void> add(String id, {String? category, bool archived = false}) =>
          db
              .into(db.budgets)
              .insert(
                BudgetsCompanion.insert(
                  id: id,
                  createdAtUtc: 0,
                  updatedAtUtc: 0,
                  periodMonth: '2026-12',
                  scope: category == null
                      ? BudgetScope.overall
                      : BudgetScope.category,
                  categoryId: Value(category),
                  limitMinor: 100,
                  isArchived: Value(archived),
                ),
              );
      await add('a');
      await expectLater(add('b'), throwsA(anything));
      await add('c', archived: true);
      await add('d', category: 'expense-food');
      await expectLater(add('e', category: 'expense-food'), throwsA(anything));
    });
  });
}
