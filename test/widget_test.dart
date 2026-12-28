import 'package:flutter_test/flutter_test.dart';
import 'package:pocketquest/main.dart';

void main() {
  testWidgets('app shell starts', (tester) async {
    await tester.pumpWidget(const PocketQuestApp());
    expect(find.text('PocketQuest'), findsOneWidget);
    await expectLater(tester, meetsGuideline(textContrastGuideline));
  });
}
