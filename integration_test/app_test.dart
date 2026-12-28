import 'package:flutter_test/flutter_test.dart';
import 'package:integration_test/integration_test.dart';
import 'package:pocketquest/main.dart';

import '../test/cipher_check.dart';

void main() {
  IntegrationTestWidgetsFlutterBinding.ensureInitialized();

  testWidgets('app shell starts on Android', (tester) async {
    await tester.pumpWidget(const PocketQuestApp());
    expect(find.text('PocketQuest'), findsOneWidget);
  });

  test('bundled SQLite encrypts on Android', checkCipher);
}
