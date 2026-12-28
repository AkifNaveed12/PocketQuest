import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:pocketquest/core/calendar.dart';
import 'package:pocketquest/core/database/tables.dart';
import 'package:pocketquest/core/money.dart';
import 'package:pocketquest/features/goals/goal_repository.dart';
import 'package:pocketquest/features/insights/budget_repository.dart';
import 'package:pocketquest/features/quest/quest_repository.dart';

import '../support/test_app.dart';

/// Tall enough that no control is cut off by scrolling, so every tap target can be measured.
const _tall = Size(390, 6000);

/// T-23 and T-24: an overflow fails a test on its own.
void main() {
  const sizes = [
    Size(320, 568),
    Size(390, 844),
    Size(600, 960),
    Size(1024, 768),
    Size(844, 390),
    _tall,
  ];
  const screens = [
    '/home',
    '/ledger',
    '/transactions/new',
    '/transactions/big',
    '/transactions/big/edit',
    '/settings',
    '/settings/profile',
    '/settings/categories',
    '/settings/account/login',
    '/settings/account/sign-up',
    '/insights',
    '/insights/budgets',
    '/insights/budgets/over',
    '/insights/goals',
    '/insights/goals/bike',
    '/quest',
    '/quest/achievements',
    '/settings/data',
    '/settings/lock',
    '/settings/about',
    '/age',
    '/onboarding',
    '/setup',
  ];

  for (final screen in screens) {
    testWidgets('$screen fits, reads and taps well', (tester) async {
      final semantics = tester.ensureSemantics();
      final firstRun = ['/age', '/onboarding', '/setup'].contains(screen);
      await pumpApp(
        tester,
        location: screen,
        ready: !firstRun,
        ageDone: screen != '/age',
        setup: (db) async {
          final month = monthKey(DateTime.now());
          final budgets = BudgetRepository(db);
          for (final (id, category, limit) in [
            ('all', null, maxMinor),
            ('over', 'expense-food', 100),
          ]) {
            await budgets.save(
              id: id,
              month: month,
              categoryId: category,
              limitMinor: limit,
            );
          }
          final goals = GoalRepository(db);
          await goals.save(
            id: 'bike',
            title: 'A goal with quite a long name to wrap onto lines',
            targetMinor: maxMinor - 1,
            iconKey: 'gift',
            targetDate: DateTime(2030),
          );
          await goals.log(
            id: 'l',
            goalId: 'bike',
            direction: GoalDirection.contribution,
            amountMinor: maxMinor ~/ 3,
            day: DateTime.now(),
            memo: 'Birthday money from the whole family',
          );
          await QuestRepository(db).reviewWeek(DateTime.now());
        },
        seed: (l) async {
          await l.addEntry(
            sampleEntry(
              'big',
              amount: maxMinor,
              title: 'A long description that keeps going ' * 3,
              note: 'Unicode نوٹ 🎉\n' * 8,
            ),
          );
          await l.addEntry(sampleEntry('in', type: EntryType.income));
        },
      );
      for (final size in sizes) {
        for (final scale in [1.0, 2.0]) {
          for (final brightness in Brightness.values) {
            // Resizing one running app also covers rotation and split screen.
            tester.view.physicalSize = size;
            tester.platformDispatcher
              ..textScaleFactorTestValue = scale
              ..platformBrightnessTestValue = brightness;
            await settle(tester);
            final reason = '$screen $size x$scale ${brightness.name}';
            Future<void> check(String part) async {
              final at = '$reason, $part';
              expect(tester.takeException(), isNull, reason: at);
              for (final rule in [
                // Colours do not depend on window size, so one phone size is enough.
                if (size == const Size(390, 844)) textContrastGuideline,
                labeledTapTargetGuideline,
                if (size == _tall) androidTapTargetGuideline,
              ]) {
                await expectLater(tester, meetsGuideline(rule), reason: at);
              }
            }

            await check('top');
            // The last one is the page; in short windows the navigation rail scrolls too.
            final pages = find.byWidgetPredicate(
              (w) => w is SingleChildScrollView || w is CustomScrollView,
            );
            if (pages.evaluate().isNotEmpty) {
              await tester.drag(pages.last, const Offset(0, -6000));
              await settle(tester);
              await check('bottom');
            }
            // Proves the case judged loaded content, not an empty or error page.
            if (screen.contains('big') || screen == '/ledger') {
              expect(
                find.textContaining('A long description', skipOffstage: false),
                findsWidgets,
                reason: reason,
              );
            }
            if (pages.evaluate().isNotEmpty) {
              await tester.drag(pages.last, const Offset(0, 6000));
              await settle(tester);
            }
          }
        }
      }
      semantics.dispose();
    });
  }
}
