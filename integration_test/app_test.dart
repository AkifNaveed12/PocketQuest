import 'package:flutter_test/flutter_test.dart';
import 'package:integration_test/integration_test.dart';
import 'package:pocketquest/app/app.dart';

import '../test/cipher_check.dart';

void main() {
  IntegrationTestWidgetsFlutterBinding.ensureInitialized();

  testWidgets('app shell starts on Android', (tester) async {
    await tester.pumpWidget(const PocketQuestApp());
    await tester.pumpAndSettle();
    expect(find.text('Home'), findsWidgets);
  });

  test('bundled SQLite encrypts on Android', checkCipher);
}
