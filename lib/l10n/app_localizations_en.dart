// ignore: unused_import
import 'package:intl/intl.dart' as intl;
import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for English (`en`).
class AppLocalizationsEn extends AppLocalizations {
  AppLocalizationsEn([String locale = 'en']) : super(locale);

  @override
  String get appTitle => 'PocketQuest';

  @override
  String get navHome => 'Home';

  @override
  String get navLedger => 'Ledger';

  @override
  String get navAdd => 'Add';

  @override
  String get navInsights => 'Insights';

  @override
  String get navQuest => 'Quest';

  @override
  String get settings => 'Settings';

  @override
  String get notBuiltTitle => 'Not built yet';

  @override
  String get notBuiltBody => 'This screen is part of a later phase.';

  @override
  String get notFoundTitle => 'This page is no longer available';

  @override
  String get backToHome => 'Back to home';

  @override
  String get tryAgain => 'Try again';

  @override
  String get cancel => 'Cancel';
}
