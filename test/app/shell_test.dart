import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:pocketquest/app/app.dart';

void main() {
  Future<void> pump(
    WidgetTester tester, {
    double width = 390,
    double height = 844,
    double textScale = 1,
    Brightness brightness = Brightness.light,
    String location = '/home',
  }) async {
    tester.view
      ..physicalSize = Size(width, height)
      ..devicePixelRatio = 1;
    tester.platformDispatcher
      ..textScaleFactorTestValue = textScale
      ..platformBrightnessTestValue = brightness;
    addTearDown(tester.view.reset);
    addTearDown(tester.platformDispatcher.clearAllTestValues);
    await tester.pumpWidget(PocketQuestApp(initialLocation: location));
    await tester.pumpAndSettle();
  }

  // T-23 and T-24: an overflow fails the test on its own.
  for (final brightness in Brightness.values) {
    for (final (width, height) in [
      (320.0, 568.0),
      (390.0, 844.0),
      (600.0, 960.0),
      (840.0, 1100.0),
      (844.0, 390.0),
    ]) {
      for (final scale in [1.0, 2.0]) {
        testWidgets('fits ${width}x$height, text x$scale, ${brightness.name}', (
          tester,
        ) async {
          final semantics = tester.ensureSemantics();
          await pump(
            tester,
            width: width,
            height: height,
            textScale: scale,
            brightness: brightness,
          );
          final usesRail = width >= 600;
          expect(
            find.byType(NavigationRail),
            usesRail ? findsOneWidget : findsNothing,
          );
          expect(
            find.byType(NavigationBar),
            usesRail ? findsNothing : findsOneWidget,
          );
          await expectLater(tester, meetsGuideline(textContrastGuideline));
          await expectLater(tester, meetsGuideline(labeledTapTargetGuideline));
          await expectLater(tester, meetsGuideline(androidTapTargetGuideline));
          semantics.dispose();
        });
      }
    }
  }

  testWidgets('every tab opens and Add returns to the same tab', (
    tester,
  ) async {
    await pump(tester);
    Finder title(String text) =>
        find.descendant(of: find.byType(AppBar), matching: find.text(text));
    for (final tab in ['Ledger', 'Insights', 'Quest', 'Home']) {
      await tester.tap(find.widgetWithText(NavigationDestination, tab));
      await tester.pumpAndSettle();
      expect(title(tab), findsOneWidget);
    }
    await tester.tap(find.widgetWithText(NavigationDestination, 'Quest'));
    await tester.pumpAndSettle();
    await tester.tap(find.widgetWithText(NavigationDestination, 'Add'));
    await tester.pumpAndSettle();
    expect(title('Add'), findsOneWidget);
    await tester.pageBack();
    await tester.pumpAndSettle();
    expect(title('Quest'), findsOneWidget);
  });

  testWidgets('an unknown link leads back home', (tester) async {
    await pump(tester, location: '/nope');
    await tester.tap(find.text('Back to home'));
    await tester.pumpAndSettle();
    expect(find.byType(NavigationBar), findsOneWidget);
  });
}
