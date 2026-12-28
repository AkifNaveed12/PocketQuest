import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:pocketquest/core/database/tables.dart';
import 'package:pocketquest/features/ledger/entry_tile.dart';

import '../support/test_app.dart';

void main() {
  Finder field(String label) => find.widgetWithText(TextField, label);
  Future<void> tapText(WidgetTester tester, String text) async {
    expect(
      find.text(text),
      findsWidgets,
      reason:
          'on screen: ${tester.widgetList<Text>(find.byType(Text)).map((t) => t.data).toList()}',
    );
    final target = find.text(text).last;
    await tester.ensureVisible(target);
    await tester.tap(target);
    await settle(tester);
  }

  testWidgets('T-01, T-31: first launch to the first entry', (tester) async {
    final db = await pumpApp(tester, ready: false, location: '/ledger');
    expect(find.text('When were you born?'), findsOneWidget);

    // Neutral: refuses an empty answer and never mentions an age.
    await tapText(tester, 'Continue');
    expect(find.text('Enter a month and a year in the past.'), findsOneWidget);
    expect(find.textContaining(RegExp(r'\d')), findsNothing);
    await tester.tap(find.byType(DropdownButtonFormField<int>));
    await settle(tester);
    await tapText(tester, 'March');
    await tester.enterText(field('Year'), '2008');
    await tapText(tester, 'Continue');

    final settings = await db.select(db.settings).getSingle();
    expect(settings.ageBand, isNotNull);
    expect(settings.toString(), isNot(contains('2008')));

    await tapText(tester, 'Skip');
    await tester.enterText(field('Starting balance (optional)'), '12.345');
    await tapText(tester, 'Start my ledger');
    expect(find.text('Use up to 2 decimal places.'), findsOneWidget);
    await tester.enterText(field('Starting balance (optional)'), '1,000');
    await tapText(tester, 'Start my ledger');
    expect(find.text('PKR 1,000.00'), findsOneWidget);
    expect(find.text('Start your ledger'), findsOneWidget);

    await tapText(tester, 'Add expense');
    await tapText(tester, 'Save expense');
    expect(find.text('Enter an amount.'), findsOneWidget);
    await tester.enterText(field('Amount'), '350.25');
    await tapText(tester, 'Save expense');
    expect(find.text('Choose a category.'), findsOneWidget);
    await tapText(tester, 'Food & dining');
    final save = find.text('Save expense');
    await tester.ensureVisible(save);
    await tester.tap(save);
    await tester.tap(save, warnIfMissed: false); // T-04: double tap
    await settle(tester);
    expect(find.text('PKR 649.75'), findsOneWidget);
    expect(find.byType(EntryTile), findsOneWidget);
    expect(await db.select(db.transactions).get(), hasLength(1));
  });

  testWidgets('T-05, T-06: edit, discard, type change and delete', (
    tester,
  ) async {
    final db = await pumpApp(
      tester,
      seed: (l) => l.addEntry(sampleEntry('a', at: DateTime(2026, 12, 1, 9))),
    );
    await tapText(tester, 'Lunch with friends');
    await tapText(tester, 'Edit');
    await tester.enterText(field('Amount'), '9');
    await tester.pump();
    await tester.pageBack();
    await settle(tester);
    await tapText(tester, 'Keep editing');
    await tester.pageBack();
    await settle(tester);
    await tapText(tester, 'Discard');
    expect((await db.select(db.transactions).getSingle()).amountMinor, 35025);

    await tapText(tester, 'Edit');
    await tester.ensureVisible(find.text('Income'));
    await tapText(tester, 'Income');
    await tapText(tester, 'Save changes');
    expect(find.text('Choose a category.'), findsOneWidget);
    await tapText(tester, 'Gift');
    await tapText(tester, 'Save changes');
    final entry = await db.select(db.transactions).getSingle();
    expect((entry.type, entry.localDate), (EntryType.income, '2026-12-01'));

    await tapText(tester, 'Delete');
    await tapText(tester, 'Cancel');
    expect(await db.select(db.transactions).get(), hasLength(1));
    await tapText(tester, 'Delete');
    await tapText(tester, 'Delete');
    expect(await db.select(db.transactions).get(), isEmpty);
    expect(find.text('Start your ledger'), findsOneWidget);
  });

  testWidgets('T-08: search, no matches and clear', (tester) async {
    await pumpApp(
      tester,
      location: '/ledger',
      seed: (l) async {
        await l.addEntry(sampleEntry('a'));
        await l.addEntry(sampleEntry('b', title: 'Bus', amount: 12000));
      },
    );
    expect(find.byType(EntryTile), findsNWidgets(2));
    await tester.enterText(find.byType(TextField), 'bus');
    await tester.pump(const Duration(milliseconds: 300));
    await settle(tester);
    expect(find.byType(EntryTile), findsOneWidget);
    expect(find.textContaining('Matching entries'), findsOneWidget);
    await tester.enterText(find.byType(TextField), 'zzz');
    await tester.pump(const Duration(milliseconds: 300));
    await settle(tester);
    expect(find.text('Nothing matches'), findsOneWidget);
    await tapText(tester, 'Clear filters');
    expect(find.byType(EntryTile), findsNWidgets(2));
  });

  testWidgets('long ledgers load further pages while scrolling', (
    tester,
  ) async {
    await pumpApp(
      tester,
      location: '/ledger',
      seed: (l) async {
        for (var i = 0; i < 120; i++) {
          await l.addEntry(
            sampleEntry(
              'e$i',
              title: 'Entry $i',
              at: DateTime(2026, 6).subtract(Duration(days: i)),
            ),
          );
        }
      },
    );
    final last = find.text('Entry 119');
    for (var i = 0; i < 60 && last.evaluate().isEmpty; i++) {
      await tester.drag(find.byType(CustomScrollView), const Offset(0, -700));
      await settle(tester);
    }
    expect(find.text('Entry 119'), findsOneWidget);
  });

  testWidgets('a reused archived category name offers to restore it', (
    tester,
  ) async {
    final db = await pumpApp(
      tester,
      location: '/settings/categories',
      seed: (l) => l.setArchived('expense-bills', archived: true),
    );
    await tester.tap(find.byTooltip('Add category'));
    await settle(tester);
    await tester.enterText(field('Name'), 'bills');
    await tapText(tester, 'Save');
    await tapText(tester, 'Restore it');
    final bills = await (db.select(
      db.categories,
    )..where((c) => c.id.equals('expense-bills'))).getSingle();
    expect(bills.isArchived, isFalse);
  });

  testWidgets('T-32: account screens accept nothing', (tester) async {
    for (final (path, fields) in [
      ('login', 2),
      ('sign-up', 3),
      ('forgot-password', 1),
    ]) {
      await pumpApp(tester, location: '/settings/account/$path');
      expect(find.textContaining('not available in this version'), findsOne);
      final inputs = tester.widgetList<TextField>(find.byType(TextField));
      expect(inputs, hasLength(fields));
      for (final input in inputs) {
        expect((input.enabled, input.controller), (false, null));
      }
      await tester.tap(find.byType(TextField).first, warnIfMissed: false);
      await tester.pump();
      expect(tester.testTextInput.hasAnyClients, isFalse);
      final submit = tester.widget<FilledButton>(find.byType(FilledButton));
      expect(submit.onPressed, isNull);
      await tester.pumpWidget(const SizedBox());
    }
  });
}
