import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:pocketquest/core/calendar.dart';
import 'package:pocketquest/core/database/tables.dart';
import 'package:pocketquest/features/insights/budget_repository.dart';
import 'package:pocketquest/features/lock/lock_controller.dart';
import 'package:pocketquest/features/lock/lock_screens.dart';
import 'package:pocketquest/features/quest/pip.dart';
import 'package:pocketquest/features/settings/settings_repository.dart';

import '../support/test_app.dart';

void main() {
  Finder field(String label) => find.widgetWithText(TextField, label);
  Future<void> tapText(WidgetTester tester, String text) async {
    expect(find.text(text), findsWidgets);
    final target = find.text(text).last;
    await tester.ensureVisible(target);
    await tester.pump();
    await tester.tap(target);
    await settle(tester);
  }

  testWidgets('T-31: under 15 stops at a neutral screen', (tester) async {
    final db = await pumpApp(tester, ready: false);
    await tester.tap(find.byType(DropdownButtonFormField<int>));
    await settle(tester);
    await tapText(tester, 'March');
    await tester.enterText(field('Year'), '${DateTime.now().year - 9}');
    await tapText(tester, 'Continue');
    expect(find.text("PocketQuest isn't available for you yet"), findsOne);
    expect(find.textContaining(RegExp(r'\d')), findsNothing);
    expect((await db.select(db.settings).getSingle()).ageBand, AgeBand.under15);
  });

  testWidgets('T-33: copying over existing budgets asks first', (tester) async {
    final month = monthKey(DateTime.now());
    final db = await pumpApp(
      tester,
      location: '/insights/budgets',
      setup: (db) async {
        final b = BudgetRepository(db);
        Future<void> save(String id, String m, String? c, int limit) =>
            b.save(id: id, month: m, categoryId: c, limitMinor: limit);
        await save('1', previousMonth(month), null, 5000);
        await save('2', previousMonth(month), 'expense-food', 400);
        await save('3', month, null, 100);
      },
    );
    Future<Set<int>> limits() async => {
      for (final b in await db.select(db.budgets).get())
        if (b.periodMonth == month) b.limitMinor,
    };
    await tapText(tester, "Copy last month's budget");
    await tapText(tester, 'Cancel');
    expect(await limits(), {100});
    await tapText(tester, "Copy last month's budget");
    await tapText(tester, 'Keep mine and add missing');
    expect(await limits(), {100, 400});
    expect(find.textContaining('No transactions were added'), findsOne);
    await tapText(tester, "Copy last month's budget");
    await tapText(tester, 'Replace matching');
    expect(await limits(), {5000, 400});
  });

  testWidgets('goal: create, save, and refuse to take out too much', (
    tester,
  ) async {
    final db = await pumpApp(tester, location: '/insights/goals');
    await tapText(tester, 'Create goal');
    await tester.enterText(field('What are you saving for?'), 'Bike');
    await tester.enterText(field('Target amount'), '100');
    await tapText(tester, 'Save');
    await tapText(tester, 'Bike');
    await tapText(tester, 'Log savings');
    await tester.enterText(field('Amount'), '37.50');
    await tapText(tester, 'Save');
    expect(find.text('PKR 37.50 of PKR 100.00 (37.5%)'), findsOne);
    await tapText(tester, 'Record withdrawal');
    await tester.enterText(field('Amount'), '38');
    await tapText(tester, 'Save');
    expect(find.textContaining('more than you have saved'), findsOne);
    expect(await db.select(db.goalEntries).get(), hasLength(1));
    expect(await db.select(db.transactions).get(), isEmpty);
  });

  testWidgets('XP: a first record and a weekly review reach Quest', (
    tester,
  ) async {
    await pumpApp(tester, seed: (l) => l.addEntry(sampleEntry('a')));
    await tapText(tester, 'Insights');
    expect(find.text('Weekly review done. +20 XP'), findsOne);
    expect(find.textContaining('100%'), findsWidgets);
    await tapText(tester, 'Quest');
    expect(find.text('30 XP in total'), findsOne);
    expect(find.text('70 XP to level 2'), findsOne);
  });

  testWidgets('hiding Pip keeps progress but removes the character', (
    tester,
  ) async {
    await pumpApp(
      tester,
      location: '/quest',
      setup: (db) => SettingsRepository(db).setCompanionVisible(false),
    );
    expect(find.text('0 XP in total'), findsOne);
    expect(find.byType(Pip), findsNothing);
  });

  group('T-17', () {
    Future<void> goAway(WidgetTester tester) async {
      for (final s in [
        AppLifecycleState.inactive,
        AppLifecycleState.hidden,
        AppLifecycleState.paused,
      ]) {
        tester.binding.handleAppLifecycleStateChanged(s);
      }
    }

    Future<void> comeBack(WidgetTester tester) async {
      for (final s in [
        AppLifecycleState.hidden,
        AppLifecycleState.inactive,
        AppLifecycleState.resumed,
      ]) {
        tester.binding.handleAppLifecycleStateChanged(s);
      }
      await settle(tester);
    }

    testWidgets('stays locked until the phone says yes', (tester) async {
      var answer = AuthResult.cancelled;
      await pumpApp(
        tester,
        authenticate: (_) async => answer,
        seed: (l) => l.addEntry(sampleEntry('a')),
        setup: (db) => SettingsRepository(db).setLock(enabled: true),
      );
      expect(find.byType(UnlockScreen), findsOne);
      expect(find.text('Lunch with friends'), findsNothing);
      await tester.binding.handlePopRoute();
      await settle(tester);
      expect(find.byType(UnlockScreen), findsOne);

      answer = AuthResult.unavailable;
      await tapText(tester, 'Unlock');
      expect(find.textContaining('no screen lock right now'), findsOne);

      answer = AuthResult.ok;
      await tapText(tester, 'Unlock');
      expect(find.byType(UnlockScreen), findsNothing);
      expect(find.text('Lunch with friends'), findsOne);

      answer = AuthResult.cancelled;
      await goAway(tester);
      await comeBack(tester);
      expect(find.byType(UnlockScreen), findsOne);
      expect(find.text('Lunch with friends'), findsNothing);
    });

    testWidgets('waits for the chosen time before locking again', (
      tester,
    ) async {
      await pumpApp(
        tester,
        authenticate: (_) async => AuthResult.ok,
        setup: (db) =>
            SettingsRepository(db).setLock(enabled: true, timeoutSeconds: 300),
      );
      await goAway(tester);
      await comeBack(tester);
      expect(find.byType(UnlockScreen), findsNothing);
    });

    testWidgets('turning it on needs the phone to agree', (tester) async {
      var answer = AuthResult.unavailable;
      final db = await pumpApp(
        tester,
        location: '/settings/lock',
        authenticate: (_) async => answer,
      );
      Future<bool> enabled() async =>
          (await db.select(db.settings).getSingle()).appLockEnabled;
      await tester.tap(find.byType(Switch));
      await settle(tester);
      expect(await enabled(), isFalse);
      expect(find.textContaining('Set up a screen lock'), findsOne);
      answer = AuthResult.ok;
      await tester.tap(find.byType(Switch));
      await settle(tester);
      expect(await enabled(), isTrue);
    });
  });

  testWidgets('T-20: deleting everything takes two confirmations', (
    tester,
  ) async {
    var erased = 0;
    await pumpApp(
      tester,
      location: '/settings/data',
      onErase: () async => erased++,
    );
    await tapText(tester, 'Delete all data');
    await tapText(tester, 'Continue');
    await tapText(tester, 'Cancel');
    expect(erased, 0);
    await tapText(tester, 'Delete all data');
    await tapText(tester, 'Continue');
    await tapText(tester, 'Delete all data');
    expect(erased, 1);
  });
}
