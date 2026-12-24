import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:material_ui/material_ui.dart' show GlobalMaterialLocalizations;
import 'package:intl/intl.dart' as intl;

import 'app_localizations_en.dart';
import 'app_localizations_zh.dart';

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

  static AppLocalizations? of(BuildContext context) {
    return Localizations.of<AppLocalizations>(context, AppLocalizations);
  }

  static const LocalizationsDelegate<AppLocalizations> delegate =
      _AppLocalizationsDelegate();

  /// A list of this localizations delegate along with the default localizations
  /// delegates.
  ///
  /// Returns a list of localizations delegates containing this delegate along with
  /// GlobalMaterialLocalizations.delegates.
  ///
  /// Additional delegates can be added by appending to this list in
  /// MaterialApp. This list does not have to be used at all if a custom list
  /// of delegates is preferred or required.
  static const List<LocalizationsDelegate<dynamic>> localizationsDelegates =
      <LocalizationsDelegate<dynamic>>[
        delegate,
        ...GlobalMaterialLocalizations.delegates,
      ];

  /// A list of this localizations delegate's supported locales.
  static const List<Locale> supportedLocales = <Locale>[
    Locale('en'),
    Locale('zh'),
  ];

  /// Application title
  ///
  /// In en, this message translates to:
  /// **'Personal Finance Tracking'**
  String get appTitle;

  /// No description provided for @navHome.
  ///
  /// In en, this message translates to:
  /// **'Home'**
  String get navHome;

  /// No description provided for @navActivity.
  ///
  /// In en, this message translates to:
  /// **'Activity'**
  String get navActivity;

  /// No description provided for @navGroups.
  ///
  /// In en, this message translates to:
  /// **'Groups'**
  String get navGroups;

  /// No description provided for @navProfile.
  ///
  /// In en, this message translates to:
  /// **'Profile'**
  String get navProfile;

  /// No description provided for @quickAddTooltip.
  ///
  /// In en, this message translates to:
  /// **'Quick Add Transaction'**
  String get quickAddTooltip;

  /// No description provided for @commonClose.
  ///
  /// In en, this message translates to:
  /// **'Close'**
  String get commonClose;

  /// No description provided for @commonCurrency.
  ///
  /// In en, this message translates to:
  /// **'Currency'**
  String get commonCurrency;

  /// No description provided for @commonAmount.
  ///
  /// In en, this message translates to:
  /// **'Amount'**
  String get commonAmount;

  /// No description provided for @commonGeneral.
  ///
  /// In en, this message translates to:
  /// **'General'**
  String get commonGeneral;

  /// No description provided for @commonCategory.
  ///
  /// In en, this message translates to:
  /// **'Category'**
  String get commonCategory;

  /// No description provided for @commonGroup.
  ///
  /// In en, this message translates to:
  /// **'Group'**
  String get commonGroup;

  /// No description provided for @commonPersonal.
  ///
  /// In en, this message translates to:
  /// **'Personal'**
  String get commonPersonal;

  /// No description provided for @commonShared.
  ///
  /// In en, this message translates to:
  /// **'Shared'**
  String get commonShared;

  /// No description provided for @commonToday.
  ///
  /// In en, this message translates to:
  /// **'Today'**
  String get commonToday;

  /// No description provided for @commonYesterday.
  ///
  /// In en, this message translates to:
  /// **'Yesterday'**
  String get commonYesterday;

  /// No description provided for @commonUntitledTransaction.
  ///
  /// In en, this message translates to:
  /// **'Untitled transaction'**
  String get commonUntitledTransaction;

  /// No description provided for @catFood.
  ///
  /// In en, this message translates to:
  /// **'Food & Dining'**
  String get catFood;

  /// No description provided for @catTransport.
  ///
  /// In en, this message translates to:
  /// **'Transport'**
  String get catTransport;

  /// No description provided for @catShopping.
  ///
  /// In en, this message translates to:
  /// **'Shopping'**
  String get catShopping;

  /// No description provided for @catBills.
  ///
  /// In en, this message translates to:
  /// **'Bills & Utilities'**
  String get catBills;

  /// No description provided for @catTravel.
  ///
  /// In en, this message translates to:
  /// **'Travel & Stay'**
  String get catTravel;

  /// No description provided for @catSalary.
  ///
  /// In en, this message translates to:
  /// **'Salary'**
  String get catSalary;

  /// No description provided for @catFreelance.
  ///
  /// In en, this message translates to:
  /// **'Freelance'**
  String get catFreelance;

  /// No description provided for @homeGreeting.
  ///
  /// In en, this message translates to:
  /// **'Hi, {name}'**
  String homeGreeting(String name);

  /// No description provided for @homeSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Personal Finance Overview'**
  String get homeSubtitle;

  /// No description provided for @homeActiveGroupsSection.
  ///
  /// In en, this message translates to:
  /// **'Active Travel & Event Groups'**
  String get homeActiveGroupsSection;

  /// No description provided for @homeAllGroups.
  ///
  /// In en, this message translates to:
  /// **'All groups'**
  String get homeAllGroups;

  /// No description provided for @homeNoGroupsTitle.
  ///
  /// In en, this message translates to:
  /// **'No travel or event groups yet'**
  String get homeNoGroupsTitle;

  /// No description provided for @homeNoGroupsSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Create a group to set a budget and track live remaining money.'**
  String get homeNoGroupsSubtitle;

  /// No description provided for @homeGoToGroups.
  ///
  /// In en, this message translates to:
  /// **'Go to Groups'**
  String get homeGoToGroups;

  /// No description provided for @homeOverBudget.
  ///
  /// In en, this message translates to:
  /// **'Over budget'**
  String get homeOverBudget;

  /// No description provided for @homeRemaining.
  ///
  /// In en, this message translates to:
  /// **'Remaining'**
  String get homeRemaining;

  /// No description provided for @homeOfBudget.
  ///
  /// In en, this message translates to:
  /// **'of {amount}'**
  String homeOfBudget(String amount);

  /// No description provided for @homeRecentActivity.
  ///
  /// In en, this message translates to:
  /// **'Recent Activity'**
  String get homeRecentActivity;

  /// No description provided for @homeSeeAll.
  ///
  /// In en, this message translates to:
  /// **'See all'**
  String get homeSeeAll;

  /// No description provided for @homeNoTxTitle.
  ///
  /// In en, this message translates to:
  /// **'No transactions yet'**
  String get homeNoTxTitle;

  /// No description provided for @homeNoTxSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Tap + to record your first daily expense or revenue.'**
  String get homeNoTxSubtitle;

  /// No description provided for @homeAddTransaction.
  ///
  /// In en, this message translates to:
  /// **'Add Transaction'**
  String get homeAddTransaction;

  /// No description provided for @homePrevMonth.
  ///
  /// In en, this message translates to:
  /// **'Previous month'**
  String get homePrevMonth;

  /// No description provided for @homeNextMonth.
  ///
  /// In en, this message translates to:
  /// **'Next month'**
  String get homeNextMonth;

  /// No description provided for @homeNetSavings.
  ///
  /// In en, this message translates to:
  /// **'Net Savings'**
  String get homeNetSavings;

  /// No description provided for @homeSavedRate.
  ///
  /// In en, this message translates to:
  /// **'{rate}% saved'**
  String homeSavedRate(String rate);

  /// No description provided for @homeRevenue.
  ///
  /// In en, this message translates to:
  /// **'Revenue'**
  String get homeRevenue;

  /// No description provided for @homeSpending.
  ///
  /// In en, this message translates to:
  /// **'Spending'**
  String get homeSpending;

  /// No description provided for @homeIncludeGroupSpending.
  ///
  /// In en, this message translates to:
  /// **'Include Travel / Group spending'**
  String get homeIncludeGroupSpending;

  /// No description provided for @txTitle.
  ///
  /// In en, this message translates to:
  /// **'Transactions'**
  String get txTitle;

  /// No description provided for @txSearchHint.
  ///
  /// In en, this message translates to:
  /// **'Search notes, categories, groups, currency...'**
  String get txSearchHint;

  /// No description provided for @txFilterAll.
  ///
  /// In en, this message translates to:
  /// **'All'**
  String get txFilterAll;

  /// No description provided for @txFilterDaily.
  ///
  /// In en, this message translates to:
  /// **'Daily'**
  String get txFilterDaily;

  /// No description provided for @txFilterGroup.
  ///
  /// In en, this message translates to:
  /// **'Travel / Group'**
  String get txFilterGroup;

  /// No description provided for @txFilterIncome.
  ///
  /// In en, this message translates to:
  /// **'Income'**
  String get txFilterIncome;

  /// No description provided for @txEmptyTitle.
  ///
  /// In en, this message translates to:
  /// **'No matching transactions'**
  String get txEmptyTitle;

  /// No description provided for @txEmptySubtitle.
  ///
  /// In en, this message translates to:
  /// **'Try clearing your search or selecting a different filter.'**
  String get txEmptySubtitle;

  /// No description provided for @txResetFilters.
  ///
  /// In en, this message translates to:
  /// **'Reset filters'**
  String get txResetFilters;

  /// No description provided for @quickAddTitle.
  ///
  /// In en, this message translates to:
  /// **'New Entry'**
  String get quickAddTitle;

  /// No description provided for @txTypeExpense.
  ///
  /// In en, this message translates to:
  /// **'Expense'**
  String get txTypeExpense;

  /// No description provided for @txTypeIncome.
  ///
  /// In en, this message translates to:
  /// **'Income'**
  String get txTypeIncome;

  /// No description provided for @scopeDailyUse.
  ///
  /// In en, this message translates to:
  /// **'Daily Use'**
  String get scopeDailyUse;

  /// No description provided for @scopeTravelGroup.
  ///
  /// In en, this message translates to:
  /// **'Travel / Group'**
  String get scopeTravelGroup;

  /// No description provided for @fieldTravelGroup.
  ///
  /// In en, this message translates to:
  /// **'Travel / Event Group'**
  String get fieldTravelGroup;

  /// No description provided for @validationAmountPositive.
  ///
  /// In en, this message translates to:
  /// **'Enter an amount > 0'**
  String get validationAmountPositive;

  /// No description provided for @validationFxRatePositive.
  ///
  /// In en, this message translates to:
  /// **'Enter a valid FX rate > 0'**
  String get validationFxRatePositive;

  /// No description provided for @quickAddFxPreview.
  ///
  /// In en, this message translates to:
  /// **'Locked FX Rate Preview'**
  String get quickAddFxPreview;

  /// No description provided for @quickAddExchangeRateTo.
  ///
  /// In en, this message translates to:
  /// **'Exchange Rate → {currency}'**
  String quickAddExchangeRateTo(String currency);

  /// No description provided for @quickAddDateLabel.
  ///
  /// In en, this message translates to:
  /// **'Date: {date}'**
  String quickAddDateLabel(String date);

  /// No description provided for @fieldNoteLabel.
  ///
  /// In en, this message translates to:
  /// **'Note / Description'**
  String get fieldNoteLabel;

  /// No description provided for @fieldNoteHint.
  ///
  /// In en, this message translates to:
  /// **'e.g., Dinner at Shibuya or Monthly salary'**
  String get fieldNoteHint;

  /// No description provided for @btnSaveTransaction.
  ///
  /// In en, this message translates to:
  /// **'Save Transaction'**
  String get btnSaveTransaction;

  /// No description provided for @snackSelectGroupFirst.
  ///
  /// In en, this message translates to:
  /// **'Create or select a travel/event group first.'**
  String get snackSelectGroupFirst;

  /// No description provided for @snackTransactionSaved.
  ///
  /// In en, this message translates to:
  /// **'Transaction saved'**
  String get snackTransactionSaved;

  /// No description provided for @groupsTitle.
  ///
  /// In en, this message translates to:
  /// **'Travel & Event Groups'**
  String get groupsTitle;

  /// No description provided for @groupsNewButton.
  ///
  /// In en, this message translates to:
  /// **'New Group'**
  String get groupsNewButton;

  /// No description provided for @groupsCreateSheetTitle.
  ///
  /// In en, this message translates to:
  /// **'New Travel / Event Group'**
  String get groupsCreateSheetTitle;

  /// No description provided for @fieldGroupName.
  ///
  /// In en, this message translates to:
  /// **'Group Name'**
  String get fieldGroupName;

  /// No description provided for @fieldGroupNameHint.
  ///
  /// In en, this message translates to:
  /// **'e.g., Korea Autumn Trip'**
  String get fieldGroupNameHint;

  /// No description provided for @validationGroupName.
  ///
  /// In en, this message translates to:
  /// **'Enter a group name'**
  String get validationGroupName;

  /// No description provided for @fieldDescriptionOptional.
  ///
  /// In en, this message translates to:
  /// **'Description (optional)'**
  String get fieldDescriptionOptional;

  /// No description provided for @fieldDescriptionHint.
  ///
  /// In en, this message translates to:
  /// **'Flights, hotels, and dining'**
  String get fieldDescriptionHint;

  /// No description provided for @fieldStartingBudget.
  ///
  /// In en, this message translates to:
  /// **'Starting Money (Budget)'**
  String get fieldStartingBudget;

  /// No description provided for @validationBudgetPositive.
  ///
  /// In en, this message translates to:
  /// **'Enter budget > 0'**
  String get validationBudgetPositive;

  /// No description provided for @groupsIncludeMonthlyTitle.
  ///
  /// In en, this message translates to:
  /// **'Include in Monthly Review'**
  String get groupsIncludeMonthlyTitle;

  /// No description provided for @groupsIncludeMonthlySubtitle.
  ///
  /// In en, this message translates to:
  /// **'Count group expenses toward monthly total spending'**
  String get groupsIncludeMonthlySubtitle;

  /// No description provided for @btnCreateGroup.
  ///
  /// In en, this message translates to:
  /// **'Create Group'**
  String get btnCreateGroup;

  /// No description provided for @groupsEmptyTitle.
  ///
  /// In en, this message translates to:
  /// **'No groups yet'**
  String get groupsEmptyTitle;

  /// No description provided for @groupsEmptySubtitle.
  ///
  /// In en, this message translates to:
  /// **'Key in a starting budget for a trip or event to track live remaining money.'**
  String get groupsEmptySubtitle;

  /// No description provided for @groupsSharedCount.
  ///
  /// In en, this message translates to:
  /// **'Shared · {count}'**
  String groupsSharedCount(int count);

  /// No description provided for @groupsOverBudgetTitle.
  ///
  /// In en, this message translates to:
  /// **'Over Budget'**
  String get groupsOverBudgetTitle;

  /// No description provided for @groupsRemainingMoney.
  ///
  /// In en, this message translates to:
  /// **'Remaining Money'**
  String get groupsRemainingMoney;

  /// No description provided for @groupsPercentUsed.
  ///
  /// In en, this message translates to:
  /// **'{percent}% used'**
  String groupsPercentUsed(int percent);

  /// No description provided for @groupDetailNotFoundTitle.
  ///
  /// In en, this message translates to:
  /// **'Group not found'**
  String get groupDetailNotFoundTitle;

  /// No description provided for @groupDetailNotFoundSubtitle.
  ///
  /// In en, this message translates to:
  /// **'This travel or event group may have been removed.'**
  String get groupDetailNotFoundSubtitle;

  /// No description provided for @groupDetailAddExpense.
  ///
  /// In en, this message translates to:
  /// **'Add Expense'**
  String get groupDetailAddExpense;

  /// No description provided for @groupDetailOverBudgetBy.
  ///
  /// In en, this message translates to:
  /// **'Over Budget By'**
  String get groupDetailOverBudgetBy;

  /// No description provided for @groupDetailStartingMoney.
  ///
  /// In en, this message translates to:
  /// **'Starting Money'**
  String get groupDetailStartingMoney;

  /// No description provided for @groupDetailTotalSpent.
  ///
  /// In en, this message translates to:
  /// **'Total Spent'**
  String get groupDetailTotalSpent;

  /// No description provided for @groupDetailSplitSummary.
  ///
  /// In en, this message translates to:
  /// **'Shared Split Summary'**
  String get groupDetailSplitSummary;

  /// No description provided for @groupDetailMemberPaidShare.
  ///
  /// In en, this message translates to:
  /// **'Paid {paid} · Share {share}'**
  String groupDetailMemberPaidShare(String paid, String share);

  /// No description provided for @groupDetailGetsBack.
  ///
  /// In en, this message translates to:
  /// **'Gets back'**
  String get groupDetailGetsBack;

  /// No description provided for @groupDetailOwes.
  ///
  /// In en, this message translates to:
  /// **'Owes'**
  String get groupDetailOwes;

  /// No description provided for @groupDetailExpensesCount.
  ///
  /// In en, this message translates to:
  /// **'Group Expenses ({count})'**
  String groupDetailExpensesCount(int count);

  /// No description provided for @groupDetailNoExpensesTitle.
  ///
  /// In en, this message translates to:
  /// **'No expenses in this group yet'**
  String get groupDetailNoExpensesTitle;

  /// No description provided for @groupDetailNoExpensesSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Tap \"Add Expense\" to record your first cost.'**
  String get groupDetailNoExpensesSubtitle;

  /// No description provided for @settingsMonthlyBudgets.
  ///
  /// In en, this message translates to:
  /// **'Monthly Category Budgets'**
  String get settingsMonthlyBudgets;

  /// No description provided for @settingsPreferences.
  ///
  /// In en, this message translates to:
  /// **'Preferences'**
  String get settingsPreferences;

  /// No description provided for @settingsBaseCurrency.
  ///
  /// In en, this message translates to:
  /// **'Home / Base Currency'**
  String get settingsBaseCurrency;

  /// No description provided for @settingsLanguage.
  ///
  /// In en, this message translates to:
  /// **'Language'**
  String get settingsLanguage;

  /// No description provided for @languageEnglish.
  ///
  /// In en, this message translates to:
  /// **'English'**
  String get languageEnglish;

  /// No description provided for @languageChinese.
  ///
  /// In en, this message translates to:
  /// **'中文'**
  String get languageChinese;

  /// No description provided for @settingsAppearance.
  ///
  /// In en, this message translates to:
  /// **'Appearance'**
  String get settingsAppearance;

  /// No description provided for @themeSystem.
  ///
  /// In en, this message translates to:
  /// **'System'**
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

  /// No description provided for @btnSignOut.
  ///
  /// In en, this message translates to:
  /// **'Sign Out'**
  String get btnSignOut;

  /// No description provided for @loginWelcomeBack.
  ///
  /// In en, this message translates to:
  /// **'Welcome back'**
  String get loginWelcomeBack;

  /// No description provided for @loginSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Track everyday spending, monthly savings, and travel groups.'**
  String get loginSubtitle;

  /// No description provided for @fieldEmail.
  ///
  /// In en, this message translates to:
  /// **'Email'**
  String get fieldEmail;

  /// No description provided for @validationValidEmail.
  ///
  /// In en, this message translates to:
  /// **'Enter a valid email address'**
  String get validationValidEmail;

  /// No description provided for @fieldPassword.
  ///
  /// In en, this message translates to:
  /// **'Password'**
  String get fieldPassword;

  /// No description provided for @validationPasswordMin.
  ///
  /// In en, this message translates to:
  /// **'Password must be at least 6 characters'**
  String get validationPasswordMin;

  /// No description provided for @btnSignIn.
  ///
  /// In en, this message translates to:
  /// **'Sign In'**
  String get btnSignIn;

  /// No description provided for @loginNewHere.
  ///
  /// In en, this message translates to:
  /// **'New here?'**
  String get loginNewHere;

  /// No description provided for @btnCreateAccountLink.
  ///
  /// In en, this message translates to:
  /// **'Create account'**
  String get btnCreateAccountLink;

  /// No description provided for @registerTitle.
  ///
  /// In en, this message translates to:
  /// **'Create your account'**
  String get registerTitle;

  /// No description provided for @registerSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Set your home currency to start tracking multi-currency finances.'**
  String get registerSubtitle;

  /// No description provided for @fieldFullName.
  ///
  /// In en, this message translates to:
  /// **'Full Name'**
  String get fieldFullName;

  /// No description provided for @validationEnterYourName.
  ///
  /// In en, this message translates to:
  /// **'Enter your name'**
  String get validationEnterYourName;

  /// No description provided for @validationUseMinChars.
  ///
  /// In en, this message translates to:
  /// **'Use at least 6 characters'**
  String get validationUseMinChars;

  /// No description provided for @btnCreateAccount.
  ///
  /// In en, this message translates to:
  /// **'Create Account'**
  String get btnCreateAccount;

  /// No description provided for @registerHaveAccount.
  ///
  /// In en, this message translates to:
  /// **'Already have an account?'**
  String get registerHaveAccount;

  /// No description provided for @btnSignInLink.
  ///
  /// In en, this message translates to:
  /// **'Sign in'**
  String get btnSignInLink;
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
      <String>['en', 'zh'].contains(locale.languageCode);

  @override
  bool shouldReload(_AppLocalizationsDelegate old) => false;
}

AppLocalizations lookupAppLocalizations(Locale locale) {
  // Lookup logic when only language code is specified.
  switch (locale.languageCode) {
    case 'en':
      return AppLocalizationsEn();
    case 'zh':
      return AppLocalizationsZh();
  }

  throw FlutterError(
    'AppLocalizations.delegate failed to load unsupported locale "$locale". This is likely '
    'an issue with the localizations generation tool. Please file an issue '
    'on GitHub with a reproducible sample app and the gen-l10n configuration '
    'that was used.',
  );
}
