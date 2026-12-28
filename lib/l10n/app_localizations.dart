import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:intl/intl.dart' as intl;

import 'app_localizations_en.dart';

// ignore_for_file: type=lint

/// Callers can lookup localized strings with an instance of AppLocalizations
/// returned by `AppLocalizations.of(context)`.
///
/// Applications need to include `AppLocalizations.delegate()` in their app's
/// `localizationDelegates` list, and the locales they support in the app's
/// `supportedLocales` list. For example:
///
/// ```dart
/// import 'l10n/app_localizations.dart';
///
/// return MaterialApp(
///   localizationsDelegates: AppLocalizations.localizationsDelegates,
///   supportedLocales: AppLocalizations.supportedLocales,
///   home: MyApplicationHome(),
/// );
/// ```
///
/// ## Update pubspec.yaml
///
/// Please make sure to update your pubspec.yaml to include the following
/// packages:
///
/// ```yaml
/// dependencies:
///   # Internationalization support.
///   flutter_localizations:
///     sdk: flutter
///   intl: any # Use the pinned version from flutter_localizations
///
///   # Rest of dependencies
/// ```
///
/// ## iOS Applications
///
/// iOS applications define key application metadata, including supported
/// locales, in an Info.plist file that is built into the application bundle.
/// To configure the locales supported by your app, you’ll need to edit this
/// file.
///
/// First, open your project’s ios/Runner.xcworkspace Xcode workspace file.
/// Then, in the Project Navigator, open the Info.plist file under the Runner
/// project’s Runner folder.
///
/// Next, select the Information Property List item, select Add Item from the
/// Editor menu, then select Localizations from the pop-up menu.
///
/// Select and expand the newly-created Localizations item then, for each
/// locale your application supports, add a new item and select the locale
/// you wish to add from the pop-up menu in the Value field. This list should
/// be consistent with the languages listed in the AppLocalizations.supportedLocales
/// property.
abstract class AppLocalizations {
  AppLocalizations(String locale)
    : localeName = intl.Intl.canonicalizedLocale(locale.toString());

  final String localeName;

  static AppLocalizations of(BuildContext context) {
    return Localizations.of<AppLocalizations>(context, AppLocalizations)!;
  }

  static const LocalizationsDelegate<AppLocalizations> delegate =
      _AppLocalizationsDelegate();

  /// A list of this localizations delegate along with the default localizations
  /// delegates.
  ///
  /// Returns a list of localizations delegates containing this delegate along with
  /// GlobalMaterialLocalizations.delegate, GlobalCupertinoLocalizations.delegate,
  /// and GlobalWidgetsLocalizations.delegate.
  ///
  /// Additional delegates can be added by appending to this list in
  /// MaterialApp. This list does not have to be used at all if a custom list
  /// of delegates is preferred or required.
  static const List<LocalizationsDelegate<dynamic>> localizationsDelegates =
      <LocalizationsDelegate<dynamic>>[
        delegate,
        GlobalMaterialLocalizations.delegate,
        GlobalCupertinoLocalizations.delegate,
        GlobalWidgetsLocalizations.delegate,
      ];

  /// A list of this localizations delegate's supported locales.
  static const List<Locale> supportedLocales = <Locale>[Locale('en')];

  /// No description provided for @appTitle.
  ///
  /// In en, this message translates to:
  /// **'PocketQuest'**
  String get appTitle;

  /// No description provided for @navHome.
  ///
  /// In en, this message translates to:
  /// **'Home'**
  String get navHome;

  /// No description provided for @navLedger.
  ///
  /// In en, this message translates to:
  /// **'Ledger'**
  String get navLedger;

  /// No description provided for @navAdd.
  ///
  /// In en, this message translates to:
  /// **'Add'**
  String get navAdd;

  /// No description provided for @navInsights.
  ///
  /// In en, this message translates to:
  /// **'Insights'**
  String get navInsights;

  /// No description provided for @navQuest.
  ///
  /// In en, this message translates to:
  /// **'Quest'**
  String get navQuest;

  /// No description provided for @settings.
  ///
  /// In en, this message translates to:
  /// **'Settings'**
  String get settings;

  /// No description provided for @notFoundTitle.
  ///
  /// In en, this message translates to:
  /// **'This page is no longer available'**
  String get notFoundTitle;

  /// No description provided for @backToHome.
  ///
  /// In en, this message translates to:
  /// **'Back to home'**
  String get backToHome;

  /// No description provided for @backToLedger.
  ///
  /// In en, this message translates to:
  /// **'Back to ledger'**
  String get backToLedger;

  /// No description provided for @backToSettings.
  ///
  /// In en, this message translates to:
  /// **'Back to settings'**
  String get backToSettings;

  /// No description provided for @tryAgain.
  ///
  /// In en, this message translates to:
  /// **'Try again'**
  String get tryAgain;

  /// No description provided for @cancel.
  ///
  /// In en, this message translates to:
  /// **'Cancel'**
  String get cancel;

  /// No description provided for @save.
  ///
  /// In en, this message translates to:
  /// **'Save'**
  String get save;

  /// No description provided for @edit.
  ///
  /// In en, this message translates to:
  /// **'Edit'**
  String get edit;

  /// No description provided for @delete.
  ///
  /// In en, this message translates to:
  /// **'Delete'**
  String get delete;

  /// No description provided for @next.
  ///
  /// In en, this message translates to:
  /// **'Next'**
  String get next;

  /// No description provided for @skip.
  ///
  /// In en, this message translates to:
  /// **'Skip'**
  String get skip;

  /// No description provided for @continueLabel.
  ///
  /// In en, this message translates to:
  /// **'Continue'**
  String get continueLabel;

  /// No description provided for @saveFailed.
  ///
  /// In en, this message translates to:
  /// **'That didn\'t save. Nothing was changed. Try again.'**
  String get saveFailed;

  /// No description provided for @loadFailed.
  ///
  /// In en, this message translates to:
  /// **'Your records couldn\'t be read. They have not been deleted.'**
  String get loadFailed;

  /// No description provided for @ledgerLockedTitle.
  ///
  /// In en, this message translates to:
  /// **'Your ledger can\'t be opened'**
  String get ledgerLockedTitle;

  /// No description provided for @ledgerKeyMissing.
  ///
  /// In en, this message translates to:
  /// **'This phone no longer has the key that unlocks your records. Nothing has been deleted.'**
  String get ledgerKeyMissing;

  /// No description provided for @ledgerOpenFailed.
  ///
  /// In en, this message translates to:
  /// **'Something went wrong while opening your records. Nothing has been deleted.'**
  String get ledgerOpenFailed;

  /// No description provided for @ageTitle.
  ///
  /// In en, this message translates to:
  /// **'When were you born?'**
  String get ageTitle;

  /// No description provided for @ageBody.
  ///
  /// In en, this message translates to:
  /// **'We don\'t save your birth date, and your answer stays on this device.'**
  String get ageBody;

  /// No description provided for @ageMonth.
  ///
  /// In en, this message translates to:
  /// **'Month'**
  String get ageMonth;

  /// No description provided for @ageYear.
  ///
  /// In en, this message translates to:
  /// **'Year'**
  String get ageYear;

  /// No description provided for @ageInvalid.
  ///
  /// In en, this message translates to:
  /// **'Enter a month and a year in the past.'**
  String get ageInvalid;

  /// No description provided for @onboard1Title.
  ///
  /// In en, this message translates to:
  /// **'Make every coin count'**
  String get onboard1Title;

  /// No description provided for @onboard1Body.
  ///
  /// In en, this message translates to:
  /// **'Record your money by hand. No bank connection or account needed.'**
  String get onboard1Body;

  /// No description provided for @onboard2Title.
  ///
  /// In en, this message translates to:
  /// **'Remember where it went'**
  String get onboard2Title;

  /// No description provided for @onboard2Body.
  ///
  /// In en, this message translates to:
  /// **'Add a note to any entry, then search it later.'**
  String get onboard2Body;

  /// No description provided for @onboard3Title.
  ///
  /// In en, this message translates to:
  /// **'Small habits, big progress'**
  String get onboard3Title;

  /// No description provided for @onboard3Body.
  ///
  /// In en, this message translates to:
  /// **'Recording earns virtual XP. It has no cash value.'**
  String get onboard3Body;

  /// No description provided for @onboardPage.
  ///
  /// In en, this message translates to:
  /// **'Page {page} of 3'**
  String onboardPage(int page);

  /// No description provided for @setupTitle.
  ///
  /// In en, this message translates to:
  /// **'Make it yours'**
  String get setupTitle;

  /// No description provided for @profileTitle.
  ///
  /// In en, this message translates to:
  /// **'Your profile'**
  String get profileTitle;

  /// No description provided for @setupPrivacy.
  ///
  /// In en, this message translates to:
  /// **'Your records stay on this device.'**
  String get setupPrivacy;

  /// No description provided for @nameLabel.
  ///
  /// In en, this message translates to:
  /// **'Name (optional)'**
  String get nameLabel;

  /// No description provided for @currencyLabel.
  ///
  /// In en, this message translates to:
  /// **'Currency'**
  String get currencyLabel;

  /// No description provided for @currencyLocked.
  ///
  /// In en, this message translates to:
  /// **'Currency can\'t change once you have records, because amounts are never converted.'**
  String get currencyLocked;

  /// No description provided for @openingLabel.
  ///
  /// In en, this message translates to:
  /// **'Starting balance (optional)'**
  String get openingLabel;

  /// No description provided for @openingHelp.
  ///
  /// In en, this message translates to:
  /// **'What you had before your first entry. Use a minus sign if you owed money.'**
  String get openingHelp;

  /// No description provided for @openingEditHelp.
  ///
  /// In en, this message translates to:
  /// **'Changing this changes your recorded balance.'**
  String get openingEditHelp;

  /// No description provided for @startButton.
  ///
  /// In en, this message translates to:
  /// **'Start my ledger'**
  String get startButton;

  /// No description provided for @currencyPkr.
  ///
  /// In en, this message translates to:
  /// **'Pakistani rupee (PKR)'**
  String get currencyPkr;

  /// No description provided for @currencyUsd.
  ///
  /// In en, this message translates to:
  /// **'US dollar (USD)'**
  String get currencyUsd;

  /// No description provided for @currencyGbp.
  ///
  /// In en, this message translates to:
  /// **'British pound (GBP)'**
  String get currencyGbp;

  /// No description provided for @currencyEur.
  ///
  /// In en, this message translates to:
  /// **'Euro (EUR)'**
  String get currencyEur;

  /// No description provided for @homeTitle.
  ///
  /// In en, this message translates to:
  /// **'Your ledger'**
  String get homeTitle;

  /// No description provided for @homeGreeting.
  ///
  /// In en, this message translates to:
  /// **'Hi, {name}'**
  String homeGreeting(String name);

  /// No description provided for @recordedBalance.
  ///
  /// In en, this message translates to:
  /// **'Recorded balance'**
  String get recordedBalance;

  /// No description provided for @allTimeIncome.
  ///
  /// In en, this message translates to:
  /// **'All-time income'**
  String get allTimeIncome;

  /// No description provided for @allTimeExpenses.
  ///
  /// In en, this message translates to:
  /// **'All-time expenses'**
  String get allTimeExpenses;

  /// No description provided for @addExpense.
  ///
  /// In en, this message translates to:
  /// **'Add expense'**
  String get addExpense;

  /// No description provided for @addIncome.
  ///
  /// In en, this message translates to:
  /// **'Add income'**
  String get addIncome;

  /// No description provided for @recentActivity.
  ///
  /// In en, this message translates to:
  /// **'Recent activity'**
  String get recentActivity;

  /// No description provided for @viewAll.
  ///
  /// In en, this message translates to:
  /// **'View all'**
  String get viewAll;

  /// No description provided for @emptyLedgerTitle.
  ///
  /// In en, this message translates to:
  /// **'Start your ledger'**
  String get emptyLedgerTitle;

  /// No description provided for @emptyLedgerBody.
  ///
  /// In en, this message translates to:
  /// **'Your first expense or income will show up here.'**
  String get emptyLedgerBody;

  /// No description provided for @expense.
  ///
  /// In en, this message translates to:
  /// **'Expense'**
  String get expense;

  /// No description provided for @income.
  ///
  /// In en, this message translates to:
  /// **'Income'**
  String get income;

  /// No description provided for @expenses.
  ///
  /// In en, this message translates to:
  /// **'Expenses'**
  String get expenses;

  /// No description provided for @all.
  ///
  /// In en, this message translates to:
  /// **'All'**
  String get all;

  /// No description provided for @editEntry.
  ///
  /// In en, this message translates to:
  /// **'Edit transaction'**
  String get editEntry;

  /// No description provided for @saveExpense.
  ///
  /// In en, this message translates to:
  /// **'Save expense'**
  String get saveExpense;

  /// No description provided for @saveIncome.
  ///
  /// In en, this message translates to:
  /// **'Save income'**
  String get saveIncome;

  /// No description provided for @saveChanges.
  ///
  /// In en, this message translates to:
  /// **'Save changes'**
  String get saveChanges;

  /// No description provided for @amountLabel.
  ///
  /// In en, this message translates to:
  /// **'Amount'**
  String get amountLabel;

  /// No description provided for @category.
  ///
  /// In en, this message translates to:
  /// **'Category'**
  String get category;

  /// No description provided for @chooseCategory.
  ///
  /// In en, this message translates to:
  /// **'Choose a category.'**
  String get chooseCategory;

  /// No description provided for @descriptionLabel.
  ///
  /// In en, this message translates to:
  /// **'Description (optional)'**
  String get descriptionLabel;

  /// No description provided for @notesLabel.
  ///
  /// In en, this message translates to:
  /// **'Notes (optional)'**
  String get notesLabel;

  /// No description provided for @dateLabel.
  ///
  /// In en, this message translates to:
  /// **'Date'**
  String get dateLabel;

  /// No description provided for @timeLabel.
  ///
  /// In en, this message translates to:
  /// **'Time'**
  String get timeLabel;

  /// No description provided for @expenseSaved.
  ///
  /// In en, this message translates to:
  /// **'Expense saved'**
  String get expenseSaved;

  /// No description provided for @incomeSaved.
  ///
  /// In en, this message translates to:
  /// **'Income saved'**
  String get incomeSaved;

  /// No description provided for @changesSaved.
  ///
  /// In en, this message translates to:
  /// **'Changes saved'**
  String get changesSaved;

  /// No description provided for @amountEmpty.
  ///
  /// In en, this message translates to:
  /// **'Enter an amount.'**
  String get amountEmpty;

  /// No description provided for @amountInvalid.
  ///
  /// In en, this message translates to:
  /// **'Use numbers only, like 350.25.'**
  String get amountInvalid;

  /// No description provided for @amountNotPositive.
  ///
  /// In en, this message translates to:
  /// **'Enter an amount greater than zero.'**
  String get amountNotPositive;

  /// No description provided for @amountDecimals.
  ///
  /// In en, this message translates to:
  /// **'Use up to 2 decimal places.'**
  String get amountDecimals;

  /// No description provided for @amountTooLarge.
  ///
  /// In en, this message translates to:
  /// **'That amount is too large.'**
  String get amountTooLarge;

  /// No description provided for @discardTitle.
  ///
  /// In en, this message translates to:
  /// **'Discard unsaved changes?'**
  String get discardTitle;

  /// No description provided for @discard.
  ///
  /// In en, this message translates to:
  /// **'Discard'**
  String get discard;

  /// No description provided for @keepEditing.
  ///
  /// In en, this message translates to:
  /// **'Keep editing'**
  String get keepEditing;

  /// No description provided for @searchHint.
  ///
  /// In en, this message translates to:
  /// **'Search descriptions, notes, categories'**
  String get searchHint;

  /// No description provided for @clearSearch.
  ///
  /// In en, this message translates to:
  /// **'Clear search'**
  String get clearSearch;

  /// No description provided for @thisMonth.
  ///
  /// In en, this message translates to:
  /// **'This month'**
  String get thisMonth;

  /// No description provided for @thisWeek.
  ///
  /// In en, this message translates to:
  /// **'This week'**
  String get thisWeek;

  /// No description provided for @thisYear.
  ///
  /// In en, this message translates to:
  /// **'This year'**
  String get thisYear;

  /// No description provided for @date.
  ///
  /// In en, this message translates to:
  /// **'Date'**
  String get date;

  /// No description provided for @anyDate.
  ///
  /// In en, this message translates to:
  /// **'Any date'**
  String get anyDate;

  /// No description provided for @anyCategory.
  ///
  /// In en, this message translates to:
  /// **'Any category'**
  String get anyCategory;

  /// No description provided for @clearFilters.
  ///
  /// In en, this message translates to:
  /// **'Clear filters'**
  String get clearFilters;

  /// No description provided for @totalsAll.
  ///
  /// In en, this message translates to:
  /// **'All entries'**
  String get totalsAll;

  /// No description provided for @totalsFiltered.
  ///
  /// In en, this message translates to:
  /// **'Matching entries'**
  String get totalsFiltered;

  /// No description provided for @noMatchesTitle.
  ///
  /// In en, this message translates to:
  /// **'Nothing matches'**
  String get noMatchesTitle;

  /// No description provided for @noMatchesBody.
  ///
  /// In en, this message translates to:
  /// **'Try a different search or clear the filters.'**
  String get noMatchesBody;

  /// No description provided for @today.
  ///
  /// In en, this message translates to:
  /// **'Today'**
  String get today;

  /// No description provided for @yesterday.
  ///
  /// In en, this message translates to:
  /// **'Yesterday'**
  String get yesterday;

  /// No description provided for @entryTitle.
  ///
  /// In en, this message translates to:
  /// **'Transaction'**
  String get entryTitle;

  /// No description provided for @entryGone.
  ///
  /// In en, this message translates to:
  /// **'This transaction is no longer available'**
  String get entryGone;

  /// No description provided for @notes.
  ///
  /// In en, this message translates to:
  /// **'Notes'**
  String get notes;

  /// No description provided for @deleteExpenseTitle.
  ///
  /// In en, this message translates to:
  /// **'Delete this expense?'**
  String get deleteExpenseTitle;

  /// No description provided for @deleteIncomeTitle.
  ///
  /// In en, this message translates to:
  /// **'Delete this income?'**
  String get deleteIncomeTitle;

  /// No description provided for @deleteBody.
  ///
  /// In en, this message translates to:
  /// **'{title}, {amount}. Your balance will change. This can\'t be undone.'**
  String deleteBody(String title, String amount);

  /// No description provided for @deleted.
  ///
  /// In en, this message translates to:
  /// **'Deleted'**
  String get deleted;

  /// No description provided for @categories.
  ///
  /// In en, this message translates to:
  /// **'Categories'**
  String get categories;

  /// No description provided for @addCategory.
  ///
  /// In en, this message translates to:
  /// **'Add category'**
  String get addCategory;

  /// No description provided for @editCategory.
  ///
  /// In en, this message translates to:
  /// **'Edit category'**
  String get editCategory;

  /// No description provided for @categoryName.
  ///
  /// In en, this message translates to:
  /// **'Name'**
  String get categoryName;

  /// No description provided for @icon.
  ///
  /// In en, this message translates to:
  /// **'Icon'**
  String get icon;

  /// No description provided for @categoryNameEmpty.
  ///
  /// In en, this message translates to:
  /// **'Enter a name.'**
  String get categoryNameEmpty;

  /// No description provided for @categoryDuplicate.
  ///
  /// In en, this message translates to:
  /// **'You already have a category with this name.'**
  String get categoryDuplicate;

  /// No description provided for @categoryArchivedDuplicate.
  ///
  /// In en, this message translates to:
  /// **'An archived category has this name.'**
  String get categoryArchivedDuplicate;

  /// No description provided for @restoreIt.
  ///
  /// In en, this message translates to:
  /// **'Restore it'**
  String get restoreIt;

  /// No description provided for @archive.
  ///
  /// In en, this message translates to:
  /// **'Archive'**
  String get archive;

  /// No description provided for @restore.
  ///
  /// In en, this message translates to:
  /// **'Restore'**
  String get restore;

  /// No description provided for @archived.
  ///
  /// In en, this message translates to:
  /// **'Archived'**
  String get archived;

  /// No description provided for @archiveTitle.
  ///
  /// In en, this message translates to:
  /// **'Archive {name}?'**
  String archiveTitle(String name);

  /// No description provided for @archiveBody.
  ///
  /// In en, this message translates to:
  /// **'It won\'t be offered for new entries. Past entries keep it.'**
  String get archiveBody;

  /// No description provided for @moreFor.
  ///
  /// In en, this message translates to:
  /// **'Options for {name}'**
  String moreFor(String name);

  /// No description provided for @appearance.
  ///
  /// In en, this message translates to:
  /// **'Appearance'**
  String get appearance;

  /// No description provided for @themeSystem.
  ///
  /// In en, this message translates to:
  /// **'Same as phone'**
  String get themeSystem;

  /// No description provided for @themeLight.
  ///
  /// In en, this message translates to:
  /// **'Light'**
  String get themeLight;

  /// No description provided for @themeDark.
  ///
  /// In en, this message translates to:
  /// **'Dark'**
  String get themeDark;

  /// No description provided for @profileRow.
  ///
  /// In en, this message translates to:
  /// **'Profile, currency and starting balance'**
  String get profileRow;

  /// No description provided for @account.
  ///
  /// In en, this message translates to:
  /// **'Account'**
  String get account;

  /// No description provided for @accountUnavailable.
  ///
  /// In en, this message translates to:
  /// **'Not available in this version'**
  String get accountUnavailable;

  /// No description provided for @accountNotice.
  ///
  /// In en, this message translates to:
  /// **'Accounts are not available in this version. Your records are stored on this device only.'**
  String get accountNotice;

  /// No description provided for @logIn.
  ///
  /// In en, this message translates to:
  /// **'Log in'**
  String get logIn;

  /// No description provided for @signUp.
  ///
  /// In en, this message translates to:
  /// **'Sign up'**
  String get signUp;

  /// No description provided for @forgotPassword.
  ///
  /// In en, this message translates to:
  /// **'Forgot password'**
  String get forgotPassword;

  /// No description provided for @createAccount.
  ///
  /// In en, this message translates to:
  /// **'Create account'**
  String get createAccount;

  /// No description provided for @sendResetLink.
  ///
  /// In en, this message translates to:
  /// **'Send reset link'**
  String get sendResetLink;

  /// No description provided for @email.
  ///
  /// In en, this message translates to:
  /// **'Email'**
  String get email;

  /// No description provided for @password.
  ///
  /// In en, this message translates to:
  /// **'Password'**
  String get password;

  /// No description provided for @confirmPassword.
  ///
  /// In en, this message translates to:
  /// **'Confirm password'**
  String get confirmPassword;

  /// No description provided for @tooYoungTitle.
  ///
  /// In en, this message translates to:
  /// **'PocketQuest isn\'t available for you yet'**
  String get tooYoungTitle;

  /// No description provided for @tooYoungBody.
  ///
  /// In en, this message translates to:
  /// **'Thanks for answering. Nothing else is needed, and your birth month and year were not saved.'**
  String get tooYoungBody;

  /// No description provided for @habits.
  ///
  /// In en, this message translates to:
  /// **'Habits'**
  String get habits;

  /// No description provided for @habitDone.
  ///
  /// In en, this message translates to:
  /// **'Done'**
  String get habitDone;

  /// No description provided for @habitRecord.
  ///
  /// In en, this message translates to:
  /// **'Record something today'**
  String get habitRecord;

  /// No description provided for @habitReview.
  ///
  /// In en, this message translates to:
  /// **'Look at Insights this week'**
  String get habitReview;

  /// No description provided for @xpReward.
  ///
  /// In en, this message translates to:
  /// **'+{points} XP'**
  String xpReward(int points);

  /// No description provided for @levelNumber.
  ///
  /// In en, this message translates to:
  /// **'Level {level}'**
  String levelNumber(int level);

  /// No description provided for @totalXp.
  ///
  /// In en, this message translates to:
  /// **'{xp} XP in total'**
  String totalXp(int xp);

  /// No description provided for @xpToNext.
  ///
  /// In en, this message translates to:
  /// **'{xp} XP to level {level}'**
  String xpToNext(int xp, int level);

  /// No description provided for @topLevel.
  ///
  /// In en, this message translates to:
  /// **'You have reached the top level.'**
  String get topLevel;

  /// No description provided for @xpNoCash.
  ///
  /// In en, this message translates to:
  /// **'Virtual XP has no cash value.'**
  String get xpNoCash;

  /// No description provided for @outfits.
  ///
  /// In en, this message translates to:
  /// **'Outfits'**
  String get outfits;

  /// No description provided for @outfitNone.
  ///
  /// In en, this message translates to:
  /// **'No outfit'**
  String get outfitNone;

  /// No description provided for @outfitScarf.
  ///
  /// In en, this message translates to:
  /// **'Scarf'**
  String get outfitScarf;

  /// No description provided for @outfitGlasses.
  ///
  /// In en, this message translates to:
  /// **'Glasses'**
  String get outfitGlasses;

  /// No description provided for @outfitCap.
  ///
  /// In en, this message translates to:
  /// **'Cap'**
  String get outfitCap;

  /// No description provided for @outfitCape.
  ///
  /// In en, this message translates to:
  /// **'Cape'**
  String get outfitCape;

  /// No description provided for @wearing.
  ///
  /// In en, this message translates to:
  /// **'Wearing'**
  String get wearing;

  /// No description provided for @wear.
  ///
  /// In en, this message translates to:
  /// **'Wear'**
  String get wear;

  /// No description provided for @unlocksAt.
  ///
  /// In en, this message translates to:
  /// **'Unlocks at level {level}'**
  String unlocksAt(int level);

  /// No description provided for @milestones.
  ///
  /// In en, this message translates to:
  /// **'Milestones'**
  String get milestones;

  /// No description provided for @milestonesEarned.
  ///
  /// In en, this message translates to:
  /// **'{earned} of {total} earned'**
  String milestonesEarned(int earned, int total);

  /// No description provided for @progressOf.
  ///
  /// In en, this message translates to:
  /// **'{count} of {target} so far.'**
  String progressOf(int count, int target);

  /// No description provided for @earnedOn.
  ///
  /// In en, this message translates to:
  /// **'Earned {date}'**
  String earnedOn(String date);

  /// No description provided for @msFirstEntry.
  ///
  /// In en, this message translates to:
  /// **'First record'**
  String get msFirstEntry;

  /// No description provided for @msFirstEntryHow.
  ///
  /// In en, this message translates to:
  /// **'Record any income or expense.'**
  String get msFirstEntryHow;

  /// No description provided for @msDays.
  ///
  /// In en, this message translates to:
  /// **'{days} recording days'**
  String msDays(int days);

  /// No description provided for @msDaysHow.
  ///
  /// In en, this message translates to:
  /// **'Record something on {days} different days.'**
  String msDaysHow(int days);

  /// No description provided for @msFirstIncome.
  ///
  /// In en, this message translates to:
  /// **'First income'**
  String get msFirstIncome;

  /// No description provided for @msFirstIncomeHow.
  ///
  /// In en, this message translates to:
  /// **'Record an income.'**
  String get msFirstIncomeHow;

  /// No description provided for @msFirstExpense.
  ///
  /// In en, this message translates to:
  /// **'First expense'**
  String get msFirstExpense;

  /// No description provided for @msFirstExpenseHow.
  ///
  /// In en, this message translates to:
  /// **'Record an expense.'**
  String get msFirstExpenseHow;

  /// No description provided for @msCategory.
  ///
  /// In en, this message translates to:
  /// **'Your own category'**
  String get msCategory;

  /// No description provided for @msCategoryHow.
  ///
  /// In en, this message translates to:
  /// **'Add a category.'**
  String get msCategoryHow;

  /// No description provided for @msReview.
  ///
  /// In en, this message translates to:
  /// **'First review'**
  String get msReview;

  /// No description provided for @msReviewHow.
  ///
  /// In en, this message translates to:
  /// **'Open Insights in a week with a record.'**
  String get msReviewHow;

  /// No description provided for @msReviews3.
  ///
  /// In en, this message translates to:
  /// **'Three weekly reviews'**
  String get msReviews3;

  /// No description provided for @msReviews3How.
  ///
  /// In en, this message translates to:
  /// **'Review Insights in three different weeks.'**
  String get msReviews3How;

  /// No description provided for @msBudget.
  ///
  /// In en, this message translates to:
  /// **'First budget'**
  String get msBudget;

  /// No description provided for @msBudgetHow.
  ///
  /// In en, this message translates to:
  /// **'Create a budget.'**
  String get msBudgetHow;

  /// No description provided for @msGoal.
  ///
  /// In en, this message translates to:
  /// **'First goal'**
  String get msGoal;

  /// No description provided for @msGoalHow.
  ///
  /// In en, this message translates to:
  /// **'Create a savings goal.'**
  String get msGoalHow;

  /// No description provided for @msGoalLogs.
  ///
  /// In en, this message translates to:
  /// **'Steady saver'**
  String get msGoalLogs;

  /// No description provided for @msGoalLogsHow.
  ///
  /// In en, this message translates to:
  /// **'Log savings on one goal four times.'**
  String get msGoalLogsHow;

  /// No description provided for @expenseSavedXp.
  ///
  /// In en, this message translates to:
  /// **'Expense saved. +{points} XP'**
  String expenseSavedXp(int points);

  /// No description provided for @incomeSavedXp.
  ///
  /// In en, this message translates to:
  /// **'Income saved. +{points} XP'**
  String incomeSavedXp(int points);

  /// No description provided for @reviewDone.
  ///
  /// In en, this message translates to:
  /// **'Weekly review done. +{points} XP'**
  String reviewDone(int points);

  /// No description provided for @previousPeriod.
  ///
  /// In en, this message translates to:
  /// **'Previous'**
  String get previousPeriod;

  /// No description provided for @nextPeriod.
  ///
  /// In en, this message translates to:
  /// **'Next'**
  String get nextPeriod;

  /// No description provided for @week.
  ///
  /// In en, this message translates to:
  /// **'Week'**
  String get week;

  /// No description provided for @month.
  ///
  /// In en, this message translates to:
  /// **'Month'**
  String get month;

  /// No description provided for @year.
  ///
  /// In en, this message translates to:
  /// **'Year'**
  String get year;

  /// No description provided for @net.
  ///
  /// In en, this message translates to:
  /// **'Net'**
  String get net;

  /// No description provided for @byDay.
  ///
  /// In en, this message translates to:
  /// **'By day'**
  String get byDay;

  /// No description provided for @byMonth.
  ///
  /// In en, this message translates to:
  /// **'By month'**
  String get byMonth;

  /// No description provided for @highest.
  ///
  /// In en, this message translates to:
  /// **'Highest: {when}, {amount}'**
  String highest(String when, String amount);

  /// No description provided for @showAmounts.
  ///
  /// In en, this message translates to:
  /// **'Show amounts as a list'**
  String get showAmounts;

  /// No description provided for @whereItWent.
  ///
  /// In en, this message translates to:
  /// **'Where it went'**
  String get whereItWent;

  /// No description provided for @whereItCameFrom.
  ///
  /// In en, this message translates to:
  /// **'Where it came from'**
  String get whereItCameFrom;

  /// No description provided for @otherColour.
  ///
  /// In en, this message translates to:
  /// **'Categories after the top three share one colour in the chart.'**
  String get otherColour;

  /// No description provided for @noSpending.
  ///
  /// In en, this message translates to:
  /// **'No spending in this period'**
  String get noSpending;

  /// No description provided for @noIncome.
  ///
  /// In en, this message translates to:
  /// **'No income in this period'**
  String get noIncome;

  /// No description provided for @noDataBody.
  ///
  /// In en, this message translates to:
  /// **'Choose another period, or add a record.'**
  String get noDataBody;

  /// No description provided for @budgets.
  ///
  /// In en, this message translates to:
  /// **'Budgets'**
  String get budgets;

  /// No description provided for @budgetsRow.
  ///
  /// In en, this message translates to:
  /// **'Monthly spending limits'**
  String get budgetsRow;

  /// No description provided for @goals.
  ///
  /// In en, this message translates to:
  /// **'Savings goals'**
  String get goals;

  /// No description provided for @goalsRow.
  ///
  /// In en, this message translates to:
  /// **'Track what you\'ve set aside'**
  String get goalsRow;

  /// No description provided for @budget.
  ///
  /// In en, this message translates to:
  /// **'Budget'**
  String get budget;

  /// No description provided for @createBudget.
  ///
  /// In en, this message translates to:
  /// **'Create budget'**
  String get createBudget;

  /// No description provided for @noBudgets.
  ///
  /// In en, this message translates to:
  /// **'No budgets this month'**
  String get noBudgets;

  /// No description provided for @noBudgetsBody.
  ///
  /// In en, this message translates to:
  /// **'Set a limit for all spending or for one category.'**
  String get noBudgetsBody;

  /// No description provided for @copyLastMonth.
  ///
  /// In en, this message translates to:
  /// **'Copy last month\'s budget'**
  String get copyLastMonth;

  /// No description provided for @nothingToCopy.
  ///
  /// In en, this message translates to:
  /// **'Last month has no budgets to copy.'**
  String get nothingToCopy;

  /// No description provided for @copyClashTitle.
  ///
  /// In en, this message translates to:
  /// **'{month} already has {count, plural, =1{1 budget} other{{count} budgets}}'**
  String copyClashTitle(String month, int count);

  /// No description provided for @copyClashBody.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =0{None of them match last month. The missing ones will be added.} =1{1 matches last month. Keep it, or replace it with last month’s limit?} other{{count} match last month. Keep them, or replace them with last month’s limits?}}'**
  String copyClashBody(int count);

  /// No description provided for @copyKeep.
  ///
  /// In en, this message translates to:
  /// **'Keep mine and add missing'**
  String get copyKeep;

  /// No description provided for @copyReplace.
  ///
  /// In en, this message translates to:
  /// **'Replace matching'**
  String get copyReplace;

  /// No description provided for @copied.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =0{No budgets needed copying.} =1{1 budget copied.} other{{count} budgets copied.}} No transactions were added.'**
  String copied(int count);

  /// No description provided for @copySkipped.
  ///
  /// In en, this message translates to:
  /// **'Skipped because archived: {names}.'**
  String copySkipped(String names);

  /// No description provided for @overallBudget.
  ///
  /// In en, this message translates to:
  /// **'Overall'**
  String get overallBudget;

  /// No description provided for @categoryBudgets.
  ///
  /// In en, this message translates to:
  /// **'By category'**
  String get categoryBudgets;

  /// No description provided for @allSpending.
  ///
  /// In en, this message translates to:
  /// **'All spending'**
  String get allSpending;

  /// No description provided for @usedOf.
  ///
  /// In en, this message translates to:
  /// **'{used} of {limit} ({percent})'**
  String usedOf(String used, String limit, String percent);

  /// No description provided for @left.
  ///
  /// In en, this message translates to:
  /// **'{amount} left'**
  String left(String amount);

  /// No description provided for @overBy.
  ///
  /// In en, this message translates to:
  /// **'Over by {amount}'**
  String overBy(String amount);

  /// No description provided for @changeLimit.
  ///
  /// In en, this message translates to:
  /// **'Change limit'**
  String get changeLimit;

  /// No description provided for @removeBudget.
  ///
  /// In en, this message translates to:
  /// **'Remove budget'**
  String get removeBudget;

  /// No description provided for @removeLabel.
  ///
  /// In en, this message translates to:
  /// **'Remove'**
  String get removeLabel;

  /// No description provided for @removeBudgetTitle.
  ///
  /// In en, this message translates to:
  /// **'Remove this budget?'**
  String get removeBudgetTitle;

  /// No description provided for @removeBudgetBody.
  ///
  /// In en, this message translates to:
  /// **'Your transactions stay as they are.'**
  String get removeBudgetBody;

  /// No description provided for @noExpensesYet.
  ///
  /// In en, this message translates to:
  /// **'No matching expenses this month.'**
  String get noExpensesYet;

  /// No description provided for @latest100.
  ///
  /// In en, this message translates to:
  /// **'Showing the latest 100. See the rest in Ledger.'**
  String get latest100;

  /// No description provided for @budgetFor.
  ///
  /// In en, this message translates to:
  /// **'Budget for'**
  String get budgetFor;

  /// No description provided for @monthlyLimit.
  ///
  /// In en, this message translates to:
  /// **'Monthly limit'**
  String get monthlyLimit;

  /// No description provided for @budgetExists.
  ///
  /// In en, this message translates to:
  /// **'This month already has a budget for that. Change its limit instead.'**
  String get budgetExists;

  /// No description provided for @goBack.
  ///
  /// In en, this message translates to:
  /// **'Go back'**
  String get goBack;

  /// No description provided for @goal.
  ///
  /// In en, this message translates to:
  /// **'Goal'**
  String get goal;

  /// No description provided for @createGoal.
  ///
  /// In en, this message translates to:
  /// **'Create goal'**
  String get createGoal;

  /// No description provided for @editGoal.
  ///
  /// In en, this message translates to:
  /// **'Edit goal'**
  String get editGoal;

  /// No description provided for @noGoals.
  ///
  /// In en, this message translates to:
  /// **'No savings goals yet'**
  String get noGoals;

  /// No description provided for @goalsExplain.
  ///
  /// In en, this message translates to:
  /// **'Track what you\'ve set aside. No money moves, and your recorded balance doesn\'t change.'**
  String get goalsExplain;

  /// No description provided for @goalName.
  ///
  /// In en, this message translates to:
  /// **'What are you saving for?'**
  String get goalName;

  /// No description provided for @goalTarget.
  ///
  /// In en, this message translates to:
  /// **'Target amount'**
  String get goalTarget;

  /// No description provided for @goalDate.
  ///
  /// In en, this message translates to:
  /// **'Target date (optional)'**
  String get goalDate;

  /// No description provided for @clearDate.
  ///
  /// In en, this message translates to:
  /// **'Clear date'**
  String get clearDate;

  /// No description provided for @savedOf.
  ///
  /// In en, this message translates to:
  /// **'{saved} of {target} ({percent})'**
  String savedOf(String saved, String target, String percent);

  /// No description provided for @goalReached.
  ///
  /// In en, this message translates to:
  /// **'Goal reached'**
  String get goalReached;

  /// No description provided for @byDate.
  ///
  /// In en, this message translates to:
  /// **'By {date}'**
  String byDate(String date);

  /// No description provided for @logSavings.
  ///
  /// In en, this message translates to:
  /// **'Log savings'**
  String get logSavings;

  /// No description provided for @recordWithdrawal.
  ///
  /// In en, this message translates to:
  /// **'Record withdrawal'**
  String get recordWithdrawal;

  /// No description provided for @notEnoughSaved.
  ///
  /// In en, this message translates to:
  /// **'That\'s more than you have saved toward this goal.'**
  String get notEnoughSaved;

  /// No description provided for @history.
  ///
  /// In en, this message translates to:
  /// **'History'**
  String get history;

  /// No description provided for @savedLabel.
  ///
  /// In en, this message translates to:
  /// **'Saved'**
  String get savedLabel;

  /// No description provided for @withdrawnLabel.
  ///
  /// In en, this message translates to:
  /// **'Withdrawn'**
  String get withdrawnLabel;

  /// No description provided for @deleteGoalTitle.
  ///
  /// In en, this message translates to:
  /// **'Delete {name}?'**
  String deleteGoalTitle(String name);

  /// No description provided for @deleteGoalBody.
  ///
  /// In en, this message translates to:
  /// **'Its savings history goes too. Your ledger doesn\'t change. This can\'t be undone.'**
  String get deleteGoalBody;

  /// No description provided for @showPip.
  ///
  /// In en, this message translates to:
  /// **'Show Pip'**
  String get showPip;

  /// No description provided for @showPipHint.
  ///
  /// In en, this message translates to:
  /// **'Your companion on Home and Quest'**
  String get showPipHint;

  /// No description provided for @yourData.
  ///
  /// In en, this message translates to:
  /// **'Your data'**
  String get yourData;

  /// No description provided for @dataRow.
  ///
  /// In en, this message translates to:
  /// **'Backup, export and delete'**
  String get dataRow;

  /// No description provided for @dataIntro.
  ///
  /// In en, this message translates to:
  /// **'Your records are stored only on this device. If you lose it without a backup, they are gone.'**
  String get dataIntro;

  /// No description provided for @backupTitle.
  ///
  /// In en, this message translates to:
  /// **'Encrypted backup'**
  String get backupTitle;

  /// No description provided for @backupBody.
  ///
  /// In en, this message translates to:
  /// **'One file with everything, locked with a passphrase you choose.'**
  String get backupBody;

  /// No description provided for @createBackup.
  ///
  /// In en, this message translates to:
  /// **'Create backup'**
  String get createBackup;

  /// No description provided for @restoreBackup.
  ///
  /// In en, this message translates to:
  /// **'Restore backup'**
  String get restoreBackup;

  /// No description provided for @spreadsheet.
  ///
  /// In en, this message translates to:
  /// **'Spreadsheet'**
  String get spreadsheet;

  /// No description provided for @exportCsv.
  ///
  /// In en, this message translates to:
  /// **'Export CSV'**
  String get exportCsv;

  /// No description provided for @csvWarning.
  ///
  /// In en, this message translates to:
  /// **'A CSV file is not encrypted. Anyone who opens it can read it.'**
  String get csvWarning;

  /// No description provided for @deleteAll.
  ///
  /// In en, this message translates to:
  /// **'Delete all data'**
  String get deleteAll;

  /// No description provided for @deleteAllHint.
  ///
  /// In en, this message translates to:
  /// **'Removes every record, goal, setting and all XP from this device.'**
  String get deleteAllHint;

  /// No description provided for @deleteAllTitle.
  ///
  /// In en, this message translates to:
  /// **'Delete everything on this device?'**
  String get deleteAllTitle;

  /// No description provided for @deleteAllBody.
  ///
  /// In en, this message translates to:
  /// **'Records, budgets, goals, settings and XP will be removed. Backups and CSV files you saved elsewhere stay where they are.'**
  String get deleteAllBody;

  /// No description provided for @deleteAllSure.
  ///
  /// In en, this message translates to:
  /// **'Are you sure?'**
  String get deleteAllSure;

  /// No description provided for @cannotUndo.
  ///
  /// In en, this message translates to:
  /// **'This can\'t be undone.'**
  String get cannotUndo;

  /// No description provided for @passphrase.
  ///
  /// In en, this message translates to:
  /// **'Passphrase'**
  String get passphrase;

  /// No description provided for @passphraseAgain.
  ///
  /// In en, this message translates to:
  /// **'Passphrase again'**
  String get passphraseAgain;

  /// No description provided for @passphraseHelp.
  ///
  /// In en, this message translates to:
  /// **'Use a few words you\'ll remember. If you forget it, no one can open the backup.'**
  String get passphraseHelp;

  /// No description provided for @passphraseAsk.
  ///
  /// In en, this message translates to:
  /// **'Enter the passphrase you chose for this backup.'**
  String get passphraseAsk;

  /// No description provided for @passphraseShort.
  ///
  /// In en, this message translates to:
  /// **'Use at least {count} characters.'**
  String passphraseShort(int count);

  /// No description provided for @passphraseEmpty.
  ///
  /// In en, this message translates to:
  /// **'Enter the passphrase.'**
  String get passphraseEmpty;

  /// No description provided for @passphraseDiffers.
  ///
  /// In en, this message translates to:
  /// **'The two don\'t match.'**
  String get passphraseDiffers;

  /// No description provided for @showPassphrase.
  ///
  /// In en, this message translates to:
  /// **'Show passphrase'**
  String get showPassphrase;

  /// No description provided for @working.
  ///
  /// In en, this message translates to:
  /// **'Working…'**
  String get working;

  /// No description provided for @encrypting.
  ///
  /// In en, this message translates to:
  /// **'Encrypting…'**
  String get encrypting;

  /// No description provided for @checking.
  ///
  /// In en, this message translates to:
  /// **'Checking the backup…'**
  String get checking;

  /// No description provided for @fileSaved.
  ///
  /// In en, this message translates to:
  /// **'File saved'**
  String get fileSaved;

  /// No description provided for @fileFailed.
  ///
  /// In en, this message translates to:
  /// **'That file couldn\'t be saved or opened. Your records are unchanged.'**
  String get fileFailed;

  /// No description provided for @backupUnreadable.
  ///
  /// In en, this message translates to:
  /// **'This isn\'t a backup PocketQuest can read. Your records are unchanged.'**
  String get backupUnreadable;

  /// No description provided for @backupLocked.
  ///
  /// In en, this message translates to:
  /// **'Wrong passphrase, or the file is damaged. Your records are unchanged.'**
  String get backupLocked;

  /// No description provided for @restoreTitle.
  ///
  /// In en, this message translates to:
  /// **'Replace your records?'**
  String get restoreTitle;

  /// No description provided for @restoreBody.
  ///
  /// In en, this message translates to:
  /// **'This backup from {date} has {entries, plural, =1{1 transaction} other{{entries} transactions}}, {budgets, plural, =1{1 budget} other{{budgets} budgets}} and {goals, plural, =1{1 goal} other{{goals} goals}}. It replaces everything here now.'**
  String restoreBody(String date, int entries, int budgets, int goals);

  /// No description provided for @replaceRecords.
  ///
  /// In en, this message translates to:
  /// **'Replace'**
  String get replaceRecords;

  /// No description provided for @restored.
  ///
  /// In en, this message translates to:
  /// **'Backup restored'**
  String get restored;

  /// No description provided for @appLock.
  ///
  /// In en, this message translates to:
  /// **'App lock'**
  String get appLock;

  /// No description provided for @lockOn.
  ///
  /// In en, this message translates to:
  /// **'On'**
  String get lockOn;

  /// No description provided for @lockOff.
  ///
  /// In en, this message translates to:
  /// **'Off'**
  String get lockOff;

  /// No description provided for @lockIntro.
  ///
  /// In en, this message translates to:
  /// **'Ask for this phone\'s fingerprint, face or screen lock before showing your ledger.'**
  String get lockIntro;

  /// No description provided for @lockWhen.
  ///
  /// In en, this message translates to:
  /// **'Lock after leaving the app'**
  String get lockWhen;

  /// No description provided for @lockAtOnce.
  ///
  /// In en, this message translates to:
  /// **'Immediately'**
  String get lockAtOnce;

  /// No description provided for @lockAfterMinute.
  ///
  /// In en, this message translates to:
  /// **'After 1 minute'**
  String get lockAfterMinute;

  /// No description provided for @lockAfter5.
  ///
  /// In en, this message translates to:
  /// **'After 5 minutes'**
  String get lockAfter5;

  /// No description provided for @lockUnavailable.
  ///
  /// In en, this message translates to:
  /// **'Set up a screen lock in your phone settings first.'**
  String get lockUnavailable;

  /// No description provided for @lockUnchanged.
  ///
  /// In en, this message translates to:
  /// **'App lock was not changed.'**
  String get lockUnchanged;

  /// No description provided for @lockedTitle.
  ///
  /// In en, this message translates to:
  /// **'PocketQuest is locked'**
  String get lockedTitle;

  /// No description provided for @unlock.
  ///
  /// In en, this message translates to:
  /// **'Unlock'**
  String get unlock;

  /// No description provided for @unlockReason.
  ///
  /// In en, this message translates to:
  /// **'Unlock PocketQuest'**
  String get unlockReason;

  /// No description provided for @lockLost.
  ///
  /// In en, this message translates to:
  /// **'This phone has no screen lock right now. Set one up in phone settings, then try again.'**
  String get lockLost;

  /// No description provided for @about.
  ///
  /// In en, this message translates to:
  /// **'Privacy and about'**
  String get about;

  /// No description provided for @version.
  ///
  /// In en, this message translates to:
  /// **'Version {version}'**
  String version(String version);

  /// No description provided for @aboutBody.
  ///
  /// In en, this message translates to:
  /// **'PocketQuest records personal expenses and income. It does not hold or transfer money. Virtual XP is not redeemable. Your records are encrypted and stored only on this device.'**
  String get aboutBody;

  /// No description provided for @policyOnline.
  ///
  /// In en, this message translates to:
  /// **'Privacy policy online'**
  String get policyOnline;

  /// No description provided for @support.
  ///
  /// In en, this message translates to:
  /// **'Get help'**
  String get support;

  /// No description provided for @supportHint.
  ///
  /// In en, this message translates to:
  /// **'Opens a public page. Leave out financial details.'**
  String get supportHint;

  /// No description provided for @licences.
  ///
  /// In en, this message translates to:
  /// **'Open-source licences'**
  String get licences;

  /// No description provided for @linkFailed.
  ///
  /// In en, this message translates to:
  /// **'The link couldn\'t be opened.'**
  String get linkFailed;

  /// No description provided for @startOver.
  ///
  /// In en, this message translates to:
  /// **'Delete and start again'**
  String get startOver;

  /// No description provided for @startOverBody.
  ///
  /// In en, this message translates to:
  /// **'The locked records on this phone will be deleted. If you have a backup, you can restore it afterwards from Settings, Your data.'**
  String get startOverBody;
}

class _AppLocalizationsDelegate
    extends LocalizationsDelegate<AppLocalizations> {
  const _AppLocalizationsDelegate();

  @override
  Future<AppLocalizations> load(Locale locale) {
    return SynchronousFuture<AppLocalizations>(lookupAppLocalizations(locale));
  }

  @override
  bool isSupported(Locale locale) =>
      <String>['en'].contains(locale.languageCode);

  @override
  bool shouldReload(_AppLocalizationsDelegate old) => false;
}

AppLocalizations lookupAppLocalizations(Locale locale) {
  // Lookup logic when only language code is specified.
  switch (locale.languageCode) {
    case 'en':
      return AppLocalizationsEn();
  }

  throw FlutterError(
    'AppLocalizations.delegate failed to load unsupported locale "$locale". This is likely '
    'an issue with the localizations generation tool. Please file an issue '
    'on GitHub with a reproducible sample app and the gen-l10n configuration '
    'that was used.',
  );
}
