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
  String get ageBody =>
      'We don\'t save your birth date, and your answer stays on this device.';

  @override
  String get ageMonth => 'Month';

  @override
  String get ageYear => 'Year';

  @override
  String get ageInvalid => 'Enter a month and a year in the past.';

  @override
  String get onboard1Title => 'Make every coin count';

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

  @override
  String get tooYoungTitle => 'PocketQuest isn\'t available for you yet';

  @override
  String get tooYoungBody =>
      'Thanks for answering. Nothing else is needed, and your birth month and year were not saved.';

  @override
  String get habits => 'Habits';

  @override
  String get habitDone => 'Done';

  @override
  String get habitRecord => 'Record something today';

  @override
  String get habitReview => 'Look at Insights this week';

  @override
  String xpReward(int points) {
    return '+$points XP';
  }

  @override
  String levelNumber(int level) {
    return 'Level $level';
  }

  @override
  String totalXp(int xp) {
    return '$xp XP in total';
  }

  @override
  String xpToNext(int xp, int level) {
    return '$xp XP to level $level';
  }

  @override
  String get topLevel => 'You have reached the top level.';

  @override
  String get xpNoCash => 'Virtual XP has no cash value.';

  @override
  String get outfits => 'Outfits';

  @override
  String get outfitNone => 'No outfit';

  @override
  String get outfitScarf => 'Scarf';

  @override
  String get outfitGlasses => 'Glasses';

  @override
  String get outfitCap => 'Cap';

  @override
  String get outfitCape => 'Cape';

  @override
  String get wearing => 'Wearing';

  @override
  String get wear => 'Wear';

  @override
  String unlocksAt(int level) {
    return 'Unlocks at level $level';
  }

  @override
  String get milestones => 'Milestones';

  @override
  String milestonesEarned(int earned, int total) {
    return '$earned of $total earned';
  }

  @override
  String progressOf(int count, int target) {
    return '$count of $target so far.';
  }

  @override
  String earnedOn(String date) {
    return 'Earned $date';
  }

  @override
  String get msFirstEntry => 'First record';

  @override
  String get msFirstEntryHow => 'Record any income or expense.';

  @override
  String msDays(int days) {
    return '$days recording days';
  }

  @override
  String msDaysHow(int days) {
    return 'Record something on $days different days.';
  }

  @override
  String get msFirstIncome => 'First income';

  @override
  String get msFirstIncomeHow => 'Record an income.';

  @override
  String get msFirstExpense => 'First expense';

  @override
  String get msFirstExpenseHow => 'Record an expense.';

  @override
  String get msCategory => 'Your own category';

  @override
  String get msCategoryHow => 'Add a category.';

  @override
  String get msReview => 'First review';

  @override
  String get msReviewHow => 'Open Insights in a week with a record.';

  @override
  String get msReviews3 => 'Three weekly reviews';

  @override
  String get msReviews3How => 'Review Insights in three different weeks.';

  @override
  String get msBudget => 'First budget';

  @override
  String get msBudgetHow => 'Create a budget.';

  @override
  String get msGoal => 'First goal';

  @override
  String get msGoalHow => 'Create a savings goal.';

  @override
  String get msGoalLogs => 'Steady saver';

  @override
  String get msGoalLogsHow => 'Log savings on one goal four times.';

  @override
  String expenseSavedXp(int points) {
    return 'Expense saved. +$points XP';
  }

  @override
  String incomeSavedXp(int points) {
    return 'Income saved. +$points XP';
  }

  @override
  String reviewDone(int points) {
    return 'Weekly review done. +$points XP';
  }

  @override
  String get previousPeriod => 'Previous';

  @override
  String get nextPeriod => 'Next';

  @override
  String get week => 'Week';

  @override
  String get month => 'Month';

  @override
  String get year => 'Year';

  @override
  String get net => 'Net';

  @override
  String get byDay => 'By day';

  @override
  String get byMonth => 'By month';

  @override
  String highest(String when, String amount) {
    return 'Highest: $when, $amount';
  }

  @override
  String get showAmounts => 'Show amounts as a list';

  @override
  String get whereItWent => 'Where it went';

  @override
  String get whereItCameFrom => 'Where it came from';

  @override
  String get otherColour =>
      'Categories after the top three share one colour in the chart.';

  @override
  String get noSpending => 'No spending in this period';

  @override
  String get noIncome => 'No income in this period';

  @override
  String get noDataBody => 'Choose another period, or add a record.';

  @override
  String get budgets => 'Budgets';

  @override
  String get budgetsRow => 'Monthly spending limits';

  @override
  String get goals => 'Savings goals';

  @override
  String get goalsRow => 'Track what you\'ve set aside';

  @override
  String get budget => 'Budget';

  @override
  String get createBudget => 'Create budget';

  @override
  String get noBudgets => 'No budgets this month';

  @override
  String get noBudgetsBody =>
      'Set a limit for all spending or for one category.';

  @override
  String get copyLastMonth => 'Copy last month\'s budget';

  @override
  String get nothingToCopy => 'Last month has no budgets to copy.';

  @override
  String copyClashTitle(String month, int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count budgets',
      one: '1 budget',
    );
    return '$month already has $_temp0';
  }

  @override
  String copyClashBody(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other:
          '$count match last month. Keep them, or replace them with last month’s limits?',
      one:
          '1 matches last month. Keep it, or replace it with last month’s limit?',
      zero: 'None of them match last month. The missing ones will be added.',
    );
    return '$_temp0';
  }

  @override
  String get copyKeep => 'Keep mine and add missing';

  @override
  String get copyReplace => 'Replace matching';

  @override
  String copied(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count budgets copied.',
      one: '1 budget copied.',
      zero: 'No budgets needed copying.',
    );
    return '$_temp0 No transactions were added.';
  }

  @override
  String copySkipped(String names) {
    return 'Skipped because archived: $names.';
  }

  @override
  String get overallBudget => 'Overall';

  @override
  String get categoryBudgets => 'By category';

  @override
  String get allSpending => 'All spending';

  @override
  String usedOf(String used, String limit, String percent) {
    return '$used of $limit ($percent)';
  }

  @override
  String left(String amount) {
    return '$amount left';
  }

  @override
  String overBy(String amount) {
    return 'Over by $amount';
  }

  @override
  String get changeLimit => 'Change limit';

  @override
  String get removeBudget => 'Remove budget';

  @override
  String get removeLabel => 'Remove';

  @override
  String get removeBudgetTitle => 'Remove this budget?';

  @override
  String get removeBudgetBody => 'Your transactions stay as they are.';

  @override
  String get noExpensesYet => 'No matching expenses this month.';

  @override
  String get latest100 => 'Showing the latest 100. See the rest in Ledger.';

  @override
  String get budgetFor => 'Budget for';

  @override
  String get monthlyLimit => 'Monthly limit';

  @override
  String get budgetExists =>
      'This month already has a budget for that. Change its limit instead.';

  @override
  String get goBack => 'Go back';

  @override
  String get goal => 'Goal';

  @override
  String get createGoal => 'Create goal';

  @override
  String get editGoal => 'Edit goal';

  @override
  String get noGoals => 'No savings goals yet';

  @override
  String get goalsExplain =>
      'Track what you\'ve set aside. No money moves, and your recorded balance doesn\'t change.';

  @override
  String get goalName => 'What are you saving for?';

  @override
  String get goalTarget => 'Target amount';

  @override
  String get goalDate => 'Target date (optional)';

  @override
  String get clearDate => 'Clear date';

  @override
  String savedOf(String saved, String target, String percent) {
    return '$saved of $target ($percent)';
  }

  @override
  String get goalReached => 'Goal reached';

  @override
  String byDate(String date) {
    return 'By $date';
  }

  @override
  String get logSavings => 'Log savings';

  @override
  String get recordWithdrawal => 'Record withdrawal';

  @override
  String get notEnoughSaved =>
      'That\'s more than you have saved toward this goal.';

  @override
  String get history => 'History';

  @override
  String get savedLabel => 'Saved';

  @override
  String get withdrawnLabel => 'Withdrawn';

  @override
  String deleteGoalTitle(String name) {
    return 'Delete $name?';
  }

  @override
  String get deleteGoalBody =>
      'Its savings history goes too. Your ledger doesn\'t change. This can\'t be undone.';

  @override
  String get showPip => 'Show Pip';

  @override
  String get showPipHint => 'Your companion on Home and Quest';

  @override
  String get yourData => 'Your data';

  @override
  String get dataRow => 'Backup, export and delete';

  @override
  String get dataIntro =>
      'Your records are stored only on this device. If you lose it without a backup, they are gone.';

  @override
  String get backupTitle => 'Encrypted backup';

  @override
  String get backupBody =>
      'One file with everything, locked with a passphrase you choose.';

  @override
  String get createBackup => 'Create backup';

  @override
  String get restoreBackup => 'Restore backup';

  @override
  String get spreadsheet => 'Spreadsheet';

  @override
  String get exportCsv => 'Export CSV';

  @override
  String get csvWarning =>
      'A CSV file is not encrypted. Anyone who opens it can read it.';

  @override
  String get deleteAll => 'Delete all data';

  @override
  String get deleteAllHint =>
      'Removes every record, goal, setting and all XP from this device.';

  @override
  String get deleteAllTitle => 'Delete everything on this device?';

  @override
  String get deleteAllBody =>
      'Records, budgets, goals, settings and XP will be removed. Backups and CSV files you saved elsewhere stay where they are.';

  @override
  String get deleteAllSure => 'Are you sure?';

  @override
  String get cannotUndo => 'This can\'t be undone.';

  @override
  String get passphrase => 'Passphrase';

  @override
  String get passphraseAgain => 'Passphrase again';

  @override
  String get passphraseHelp =>
      'Use a few words you\'ll remember. If you forget it, no one can open the backup.';

  @override
  String get passphraseAsk => 'Enter the passphrase you chose for this backup.';

  @override
  String passphraseShort(int count) {
    return 'Use at least $count characters.';
  }

  @override
  String get passphraseEmpty => 'Enter the passphrase.';

  @override
  String get passphraseDiffers => 'The two don\'t match.';

  @override
  String get showPassphrase => 'Show passphrase';

  @override
  String get working => 'Working…';

  @override
  String get encrypting => 'Encrypting…';

  @override
  String get checking => 'Checking the backup…';

  @override
  String get fileSaved => 'File saved';

  @override
  String get fileFailed =>
      'That file couldn\'t be saved or opened. Your records are unchanged.';

  @override
  String get backupUnreadable =>
      'This isn\'t a backup PocketQuest can read. Your records are unchanged.';

  @override
  String get backupLocked =>
      'Wrong passphrase, or the file is damaged. Your records are unchanged.';

  @override
  String get restoreTitle => 'Replace your records?';

  @override
  String restoreBody(String date, int entries, int budgets, int goals) {
    String _temp0 = intl.Intl.pluralLogic(
      entries,
      locale: localeName,
      other: '$entries transactions',
      one: '1 transaction',
    );
    String _temp1 = intl.Intl.pluralLogic(
      budgets,
      locale: localeName,
      other: '$budgets budgets',
      one: '1 budget',
    );
    String _temp2 = intl.Intl.pluralLogic(
      goals,
      locale: localeName,
      other: '$goals goals',
      one: '1 goal',
    );
    return 'This backup from $date has $_temp0, $_temp1 and $_temp2. It replaces everything here now.';
  }

  @override
  String get replaceRecords => 'Replace';

  @override
  String get restored => 'Backup restored';

  @override
  String get appLock => 'App lock';

  @override
  String get lockOn => 'On';

  @override
  String get lockOff => 'Off';

  @override
  String get lockIntro =>
      'Ask for this phone\'s fingerprint, face or screen lock before showing your ledger.';

  @override
  String get lockWhen => 'Lock after leaving the app';

  @override
  String get lockAtOnce => 'Immediately';

  @override
  String get lockAfterMinute => 'After 1 minute';

  @override
  String get lockAfter5 => 'After 5 minutes';

  @override
  String get lockUnavailable =>
      'Set up a screen lock in your phone settings first.';

  @override
  String get lockUnchanged => 'App lock was not changed.';

  @override
  String get lockedTitle => 'PocketQuest is locked';

  @override
  String get unlock => 'Unlock';

  @override
  String get unlockReason => 'Unlock PocketQuest';

  @override
  String get lockLost =>
      'This phone has no screen lock right now. Set one up in phone settings, then try again.';

  @override
  String get about => 'Privacy and about';

  @override
  String version(String version) {
    return 'Version $version';
  }

  @override
  String get aboutBody =>
      'PocketQuest records personal expenses and income. It does not hold or transfer money. Virtual XP is not redeemable. Your records are encrypted and stored only on this device.';

  @override
  String get policyOnline => 'Privacy policy online';

  @override
  String get support => 'Get help';

  @override
  String get supportHint => 'Opens a public page. Leave out financial details.';

  @override
  String get licences => 'Open-source licences';

  @override
  String get linkFailed => 'The link couldn\'t be opened.';

  @override
  String get startOver => 'Delete and start again';

  @override
  String get startOverBody =>
      'The locked records on this phone will be deleted. If you have a backup, you can restore it afterwards from Settings, Your data.';
}
