import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';

import 'app/app.dart';
import 'core/database/open_database.dart';

void main() {
  LicenseRegistry.addLicense(() async* {
    yield LicenseEntryWithLineBreaks([
      'Plus Jakarta Sans',
    ], await rootBundle.loadString('assets/fonts/OFL.txt'));
  });
  WidgetsFlutterBinding.ensureInitialized();
  runApp(
    PocketQuestApp(
      open: () async => openLedger(await ledgerFile(), const SecureKeyStore()),
      erase: () async =>
          deleteLedger(await ledgerFile(), const SecureKeyStore()),
    ),
  );
}
