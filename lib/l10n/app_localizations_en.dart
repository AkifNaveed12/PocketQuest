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
  String get backToLedger => 'Back to ledger';

  @override
  String get backToSettings => 'Back to settings';

  @override
  String get tryAgain => 'Try again';

  @override
  String get cancel => 'Cancel';

  @override
  String get save => 'Save';

  @override
  String get edit => 'Edit';

  @override
  String get delete => 'Delete';

  @override
  String get next => 'Next';

  @override
  String get skip => 'Skip';

  @override
  String get continueLabel => 'Continue';

  @override
  String get saveFailed => 'That didn\'t save. Nothing was changed. Try again.';

  @override
  String get loadFailed =>
      'Your records couldn\'t be read. They have not been deleted.';

  @override
  String get ledgerLockedTitle => 'Your ledger can\'t be opened';

  @override
  String get ledgerKeyMissing =>
      'This phone no longer has the key that unlocks your records. Nothing has been deleted.';

  @override
  String get ledgerOpenFailed =>
      'Something went wrong while opening your records. Nothing has been deleted.';

  @override
  String get ageTitle => 'When were you born?';

  @override
  String get ageBody => 'We only keep your age group, and only on this device.';

  @override
  String get ageMonth => 'Month';

  @override
  String get ageYear => 'Year';

  @override
  String get ageInvalid => 'Enter a month and a year in the past.';

  @override
  String get onboard1Title => 'Make every rupee count';

  @override
  String get onboard1Body =>
      'Record your money by hand. No bank connection or account needed.';

  @override
  String get onboard2Title => 'Remember where it went';

  @override
  String get onboard2Body => 'Add a note to any entry, then search it later.';

  @override
  String get onboard3Title => 'Small habits, big progress';

  @override
  String get onboard3Body =>
      'Recording earns virtual XP. It has no cash value.';

  @override
  String onboardPage(int page) {
    return 'Page $page of 3';
  }

  @override
  String get setupTitle => 'Make it yours';

  @override
  String get profileTitle => 'Your profile';

  @override
  String get setupPrivacy => 'Your records stay on this device.';

  @override
  String get nameLabel => 'Name (optional)';

  @override
  String get currencyLabel => 'Currency';

  @override
  String get currencyLocked =>
      'Currency can\'t change once you have records, because amounts are never converted.';

  @override
  String get openingLabel => 'Starting balance (optional)';

  @override
  String get openingHelp =>
      'What you had before your first entry. Use a minus sign if you owed money.';

  @override
  String get openingEditHelp => 'Changing this changes your recorded balance.';

  @override
  String get startButton => 'Start my ledger';

  @override
  String get currencyPkr => 'Pakistani rupee (PKR)';

  @override
  String get currencyUsd => 'US dollar (USD)';

  @override
  String get currencyGbp => 'British pound (GBP)';

  @override
  String get currencyEur => 'Euro (EUR)';

  @override
  String get homeTitle => 'Your ledger';

  @override
  String homeGreeting(String name) {
    return 'Hi, $name';
  }

  @override
  String get recordedBalance => 'Recorded balance';

  @override
  String get allTimeIncome => 'All-time income';

  @override
  String get allTimeExpenses => 'All-time expenses';

  @override
  String get addExpense => 'Add expense';

  @override
  String get addIncome => 'Add income';

  @override
  String get recentActivity => 'Recent activity';

  @override
  String get viewAll => 'View all';

  @override
  String get emptyLedgerTitle => 'Start your ledger';

  @override
  String get emptyLedgerBody =>
      'Your first expense or income will show up here.';

  @override
  String get expense => 'Expense';

  @override
  String get income => 'Income';

  @override
  String get expenses => 'Expenses';

  @override
  String get all => 'All';

  @override
  String get editEntry => 'Edit transaction';

  @override
  String get saveExpense => 'Save expense';

  @override
  String get saveIncome => 'Save income';

  @override
  String get saveChanges => 'Save changes';

  @override
  String get amountLabel => 'Amount';

  @override
  String get category => 'Category';

  @override
  String get chooseCategory => 'Choose a category.';

  @override
  String get descriptionLabel => 'Description (optional)';

  @override
  String get notesLabel => 'Notes (optional)';

  @override
  String get dateLabel => 'Date';

  @override
  String get timeLabel => 'Time';

  @override
  String get expenseSaved => 'Expense saved';

  @override
  String get incomeSaved => 'Income saved';

  @override
  String get changesSaved => 'Changes saved';

  @override
  String get amountEmpty => 'Enter an amount.';

  @override
  String get amountInvalid => 'Use numbers only, like 350.25.';

  @override
  String get amountNotPositive => 'Enter an amount greater than zero.';

  @override
  String get amountDecimals => 'Use up to 2 decimal places.';

  @override
  String get amountTooLarge => 'That amount is too large.';

  @override
  String get discardTitle => 'Discard unsaved changes?';

  @override
  String get discard => 'Discard';

  @override
  String get keepEditing => 'Keep editing';

  @override
  String get searchHint => 'Search descriptions, notes, categories';

  @override
  String get clearSearch => 'Clear search';

  @override
  String get thisMonth => 'This month';

  @override
  String get thisWeek => 'This week';

  @override
  String get thisYear => 'This year';

  @override
  String get date => 'Date';

  @override
  String get anyDate => 'Any date';

  @override
  String get anyCategory => 'Any category';

  @override
  String get clearFilters => 'Clear filters';

  @override
  String get totalsAll => 'All entries';

  @override
  String get totalsFiltered => 'Matching entries';

  @override
  String get noMatchesTitle => 'Nothing matches';

  @override
  String get noMatchesBody => 'Try a different search or clear the filters.';

  @override
  String get today => 'Today';

  @override
  String get yesterday => 'Yesterday';

  @override
  String get entryTitle => 'Transaction';

  @override
  String get entryGone => 'This transaction is no longer available';

  @override
  String get notes => 'Notes';

  @override
  String get deleteExpenseTitle => 'Delete this expense?';

  @override
  String get deleteIncomeTitle => 'Delete this income?';

  @override
  String deleteBody(String title, String amount) {
    return '$title, $amount. Your balance will change. This can\'t be undone.';
  }

  @override
  String get deleted => 'Deleted';

  @override
  String get categories => 'Categories';

  @override
  String get addCategory => 'Add category';

  @override
  String get editCategory => 'Edit category';

  @override
  String get categoryName => 'Name';

  @override
  String get icon => 'Icon';

  @override
  String get categoryNameEmpty => 'Enter a name.';

  @override
  String get categoryDuplicate => 'You already have a category with this name.';

  @override
  String get categoryArchivedDuplicate => 'An archived category has this name.';

  @override
  String get restoreIt => 'Restore it';

  @override
  String get archive => 'Archive';

  @override
  String get restore => 'Restore';

  @override
  String get archived => 'Archived';

  @override
  String archiveTitle(String name) {
    return 'Archive $name?';
  }

  @override
  String get archiveBody =>
      'It won\'t be offered for new entries. Past entries keep it.';

  @override
  String moreFor(String name) {
    return 'Options for $name';
  }

  @override
  String get appearance => 'Appearance';

  @override
  String get themeSystem => 'Same as phone';

  @override
  String get themeLight => 'Light';

  @override
  String get themeDark => 'Dark';

  @override
  String get profileRow => 'Profile, currency and starting balance';

  @override
  String get account => 'Account';

  @override
  String get accountUnavailable => 'Not available in this version';

  @override
  String get accountNotice =>
      'Accounts are not available in this version. Your records are stored on this device only.';

  @override
  String get logIn => 'Log in';

  @override
  String get signUp => 'Sign up';

  @override
  String get forgotPassword => 'Forgot password';

  @override
  String get createAccount => 'Create account';

  @override
  String get sendResetLink => 'Send reset link';

  @override
  String get email => 'Email';

  @override
  String get password => 'Password';

  @override
  String get confirmPassword => 'Confirm password';
}
