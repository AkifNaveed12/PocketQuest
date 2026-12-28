import 'package:flutter/services.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:pocketquest/app/app.dart';
import 'package:pocketquest/core/database/app_database.dart';
import 'package:pocketquest/features/lock/lock_controller.dart';
import 'package:pocketquest/features/quest/pip.dart';
import 'package:pocketquest/features/settings/settings_repository.dart';
import 'package:pocketquest/core/database/tables.dart';

import '../support/test_app.dart';

void main() {
  late bool handlesBack;
  setUp(() {
    handlesBack = false;
    final binding = TestWidgetsFlutterBinding.ensureInitialized();
    // Flutter reports to Android only while in front.
    binding.handleAppLifecycleStateChanged(AppLifecycleState.resumed);
    binding.defaultBinaryMessenger.setMockMethodCallHandler(
      SystemChannels.platform,
      (call) async {
        if (call.method == 'SystemNavigator.setFrameworkHandlesBack') {
          handlesBack = call.arguments as bool;
        }
        return null;
      },
    );
  });

  /// Presses Back as Android 13 and later do: Flutter is asked only if it said it would handle it.
  /// Returns whether Android closed the app.
  Future<bool> back(WidgetTester tester) async {
    if (!handlesBack) return true;
    await tester.binding.handlePopRoute();
    await settle(tester);
    return false;
  }

  int tab(WidgetTester tester) =>
      tester.widget<NavigationBar>(find.byType(NavigationBar)).selectedIndex;

  testWidgets('Back returns to Home before leaving the app', (tester) async {
    await pumpApp(tester);
    for (final label in ['Ledger', 'Insights', 'Quest']) {
      await tester.tap(find.text(label).last);
      await settle(tester);
      expect(tab(tester), isNot(0));
      expect(await back(tester), isFalse);
      expect(tab(tester), 0);
    }
    expect(await back(tester), isTrue);
  });

  testWidgets('Back steps through setup and onboarding', (tester) async {
    await pumpApp(tester, ready: false, ageDone: true, location: '/onboarding');
    await tester.tap(find.text('Next'));
    await settle(tester);
    expect(find.text('Remember where it went'), findsOne);
    await tester.tap(find.text('Skip'));
    await settle(tester);
    expect(find.text('Start my ledger'), findsOne);
    expect(await back(tester), isFalse);
    expect(find.text('Remember where it went'), findsOne);
    expect(await back(tester), isFalse);
    expect(find.text('Make every coin count'), findsOne);
    expect(await back(tester), isTrue);
  });

  testWidgets('habits and date filters move on at midnight', (tester) async {
    await pumpApp(tester, seed: (l) => l.addEntry(sampleEntry('a')));
    await tester.tap(find.text('Ledger').last);
    await settle(tester);
    expect(find.text('Today'), findsOne);
    await tester.tap(find.text('Quest').last);
    await settle(tester);
    expect(find.text('Done'), findsOne);

    await tester.pump(const Duration(days: 1));
    await settle(tester);
    expect(find.text('Done'), findsNothing);
    await tester.tap(find.text('Ledger').last);
    await settle(tester);
    expect(find.text('Yesterday'), findsOne);
  });

  testWidgets('Pip shows while the ledger opens', (tester) async {
    await tester.pumpWidget(
      PocketQuestApp(
        open: () => Future<AppDatabase>.delayed(
          const Duration(seconds: 1),
          () => throw StateError('stop here'),
        ),
        erase: () async {},
      ),
    );
    expect(find.byType(Pip), findsOne);
    await tester.pump(const Duration(seconds: 2));
    expect(find.byType(Pip), findsNothing);
  });

  testWidgets('status bar icons follow the app theme, not the phone', (
    tester,
  ) async {
    await pumpApp(
      tester,
      authenticate: (_) async => AuthResult.cancelled,
      setup: (db) async {
        final settings = SettingsRepository(db);
        await settings.setTheme(ThemeChoice.dark);
        await settings.setLock(enabled: true);
      },
    );
    expect(find.text('PocketQuest is locked'), findsOne);
    expect(SystemChrome.latestStyle?.statusBarIconBrightness, Brightness.light);
  });
}
