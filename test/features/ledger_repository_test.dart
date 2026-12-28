import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:pocketquest/core/calendar.dart';
import 'package:pocketquest/core/database/app_database.dart';
import 'package:pocketquest/core/database/tables.dart';
import 'package:pocketquest/core/money.dart';
import 'package:pocketquest/features/ledger/ledger_repository.dart';
import 'package:pocketquest/features/settings/settings_repository.dart';

void main() {
  late AppDatabase db;
  late LedgerRepository ledger;
  setUp(() {
    db = AppDatabase(NativeDatabase.memory());
    ledger = LedgerRepository(db);
  });
  tearDown(() => db.close());

  EntryDraft draft(
    String id, {
    EntryType type = EntryType.expense,
    int amount = 35025,
    String? category,
    DateTime? at,
    String title = '',
    String note = '',
  }) => EntryDraft(
    id: id,
    type: type,
    amountMinor: amount,
    categoryId:
        category ??
        (type == EntryType.expense ? 'expense-food' : 'income-pocket'),
    occurredAt: at ?? DateTime(2026, 12, 28, 12),
    title: title,
    note: note,
  );

  Future<List<String>> ids([LedgerFilter f = const LedgerFilter()]) async => [
    for (final r in await ledger.watchEntries(f, 100).first) r.entry.id,
  ];
  Future<int> net([LedgerFilter f = const LedgerFilter()]) async =>
      (await ledger.watchTotals(f).first).net;

  test(
    'T-02, T-04 to T-06: totals follow add, retry, edit and delete',
    () async {
      await ledger.addEntry(
        draft('in', type: EntryType.income, amount: 500000),
      );
      await ledger.addEntry(draft('out'));
      await ledger.addEntry(draft('out')); // the same save again
      expect(await ids(), hasLength(2));
      expect(await net(), 464975);

      await ledger.updateEntry(
        draft('out', amount: 100, category: 'expense-other'),
      );
      expect(await net(), 499900);
      await ledger.updateEntry(
        draft('out', type: EntryType.income, amount: 100),
      );
      expect(await net(), 500100);
      await ledger.deleteEntry('out');
      expect(await net(), 500000);
    },
  );

  test('entries in the same minute show the newest first', () async {
    for (final id in ['c', 'a', 'b']) {
      await ledger.addEntry(draft(id));
      await Future<void>.delayed(const Duration(milliseconds: 5));
    }
    expect(await ids(), ['b', 'a', 'c']);
  });

  test('an edit cannot leave type and category mismatched', () async {
    await ledger.addEntry(draft('a'));
    await expectLater(
      ledger.updateEntry(draft('a', category: 'income-gift')),
      throwsA(anything),
    );
    expect(await net(), -35025);
  });

  test(
    'T-07, T-08: search covers titles, notes, categories and any script',
    () async {
      await ledger.addEntry(
        draft('a', title: 'Café ÉCLAIR', note: 'line one\n🎉 دوپہر'),
      );
      await ledger.addEntry(
        draft('b', title: '100% juice', category: 'expense-other'),
      );
      expect(await ids(const LedgerFilter(query: 'éclair')), ['a']);
      expect(await ids(const LedgerFilter(query: 'دوپہر')), ['a']);
      expect(await ids(const LedgerFilter(query: 'DINING')), ['a']);
      expect(await ids(const LedgerFilter(query: '0%')), ['b']);
      expect(await ids(const LedgerFilter(query: '%')), ['b']);
      expect(await ids(const LedgerFilter(query: '_')), isEmpty);
    },
  );

  test('T-09: list and totals share exact month edges', () async {
    await ledger.addEntry(draft('dec', at: DateTime(2026, 12, 31, 23, 59)));
    await ledger.addEntry(draft('jan', at: DateTime(2027), amount: 100));
    final dec = LedgerFilter(
      period: Period.containing(PeriodKind.month, DateTime(2026, 12)),
    );
    expect(await ids(dec), ['dec']);
    expect(await net(dec), -35025);
    expect(await ids(), ['jan', 'dec']);
  });

  test('categories: duplicates, archive, restore and history', () async {
    Future<CategorySaveResult> save(String id, String name) =>
        ledger.saveCategory(
          id: id,
          type: EntryType.expense,
          name: name,
          iconKey: 'food',
        );
    expect(await save('x', '  food &  DINING '), CategorySaveResult.duplicate);
    expect(await save('x', 'Books'), CategorySaveResult.saved);
    await ledger.addEntry(draft('a', category: 'x'));
    await ledger.setArchived('x', archived: true);
    expect(await save('y', 'books'), CategorySaveResult.archivedDuplicate);
    final row = await ledger.watchEntry('a').first;
    expect((row!.category.name, row.category.isArchived), ('Books', true));
    await ledger.restoreByName(EntryType.expense, 'books');
    expect((await ledger.watchEntry('a').first)!.category.isArchived, isFalse);
    expect(await save('x', 'Novels'), CategorySaveResult.saved);
    expect((await ledger.watchEntry('a').first)!.category.name, 'Novels');
  });

  test(
    'currency locks after the first record; opening balance does not',
    () async {
      final settings = SettingsRepository(db);
      Future<void> save(Currency c, int opening) =>
          settings.saveProfile(name: ' ', currency: c, openingMinor: opening);
      await save(Currency.pkr, 0);
      await save(Currency.gbp, 0);
      expect((await settings.watchProfile().first)!.currencyCode, 'GBP');
      await ledger.addEntry(draft('a'));
      await save(Currency.usd, -500);
      final profile = await settings.watchProfile().first;
      expect(
        (profile!.currencyCode, profile.openingMinor, profile.displayName),
        ('GBP', -500, null),
      );
    },
  );
}
