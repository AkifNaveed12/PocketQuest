import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:pocketquest/app/app.dart';
import 'package:pocketquest/core/database/open_database.dart';

import '../support/test_app.dart';

void main() {
  Finder title(String text) =>
      find.descendant(of: find.byType(AppBar), matching: find.text(text));

  testWidgets('bottom bar on phones, rail from 600 dp', (tester) async {
    for (final (width, rail) in [(599.0, false), (600.0, true)]) {
      await pumpApp(tester, size: Size(width, 900));
      expect(find.byType(NavigationRail).evaluate().isNotEmpty, rail);
      expect(find.byType(NavigationBar).evaluate().isNotEmpty, !rail);
      await tester.pumpWidget(const SizedBox());
    }
  });

  testWidgets('every tab opens and Add returns to the same tab', (
    tester,
  ) async {
    await pumpApp(tester);
    Future<void> open(String tab) async {
      await tester.tap(find.widgetWithText(NavigationDestination, tab));
      await settle(tester);
    }

    for (final (tab, heading) in [
      ('Ledger', 'Ledger'),
      ('Insights', 'Insights'),
      ('Home', 'Your ledger'),
      ('Quest', 'Quest'),
    ]) {
      await open(tab);
      expect(title(heading), findsOneWidget);
    }
    await open('Add');
    expect(title('Add expense'), findsOneWidget);
    await tester.pageBack();
    await settle(tester);
    expect(title('Quest'), findsOneWidget);
  });

  testWidgets('unknown links and deleted entries have a way out', (
    tester,
  ) async {
    await pumpApp(tester, location: '/nope');
    await tester.tap(find.text('Back to home'));
    await settle(tester);
    expect(find.byType(NavigationBar), findsOneWidget);
    await tester.pumpWidget(const SizedBox());

    await pumpApp(tester, location: '/transactions/gone');
    await tester.tap(find.text('Back to ledger'));
    await settle(tester);
    expect(title('Ledger'), findsOneWidget);
  });

  testWidgets('T-16: a lost key explains itself and offers a retry', (
    tester,
  ) async {
    var attempts = 0;
    var erased = false;
    await tester.pumpWidget(
      PocketQuestApp(
        open: () async {
          attempts++;
          throw const DatabaseKeyMissing();
        },
        erase: () async => erased = true,
      ),
    );
    await settle(tester);
    expect(find.textContaining('Nothing has been deleted'), findsOneWidget);
    await tester.tap(find.text('Try again'));
    await settle(tester);
    expect(attempts, 2);
    expect(erased, isFalse);
    await tester.tap(find.text('Delete and start again'));
    await settle(tester);
    await tester.tap(find.text('Delete and start again').last);
    await settle(tester);
    expect((erased, attempts), (true, 3));
  });
}
