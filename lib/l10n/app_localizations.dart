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
  /// **'Personal Finance'**
  String get appTitle;

  /// No description provided for @navHome.
  ///
  /// In en, this message translates to:
  /// **'Home'**
  String get navHome;

  /// No description provided for @navGroups.
  ///
  /// In en, this message translates to:
  /// **'Groups'**
  String get navGroups;

  /// No description provided for @navActivity.
  ///
  /// In en, this message translates to:
  /// **'Activity'**
  String get navActivity;

  /// No description provided for @navProfile.
  ///
  /// In en, this message translates to:
  /// **'Profile'**
  String get navProfile;

  /// No description provided for @quickAddTooltip.
  ///
  /// In en, this message translates to:
  /// **'Add Expense'**
  String get quickAddTooltip;

  /// No description provided for @commonClose.
  ///
  /// In en, this message translates to:
  /// **'Close'**
  String get commonClose;

  /// No description provided for @commonCancel.
  ///
  /// In en, this message translates to:
  /// **'Cancel'**
  String get commonCancel;

  /// No description provided for @commonSave.
  ///
  /// In en, this message translates to:
  /// **'Save'**
  String get commonSave;

  /// No description provided for @commonEdit.
  ///
  /// In en, this message translates to:
  /// **'Edit'**
  String get commonEdit;

  /// No description provided for @commonDelete.
  ///
  /// In en, this message translates to:
  /// **'Delete'**
  String get commonDelete;

  /// No description provided for @commonAdd.
  ///
  /// In en, this message translates to:
  /// **'Add'**
  String get commonAdd;

  /// No description provided for @commonReset.
  ///
  /// In en, this message translates to:
  /// **'Reset'**
  String get commonReset;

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

  /// No description provided for @commonCategory.
  ///
  /// In en, this message translates to:
  /// **'Category'**
  String get commonCategory;

  /// No description provided for @commonPaymentMethod.
  ///
  /// In en, this message translates to:
  /// **'Payment Method'**
  String get commonPaymentMethod;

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

  /// No description provided for @commonUntitledExpense.
  ///
  /// In en, this message translates to:
  /// **'Untitled expense'**
  String get commonUntitledExpense;

  /// No description provided for @commonSystemDefault.
  ///
  /// In en, this message translates to:
  /// **'System Default'**
  String get commonSystemDefault;

  /// No description provided for @commonCustom.
  ///
  /// In en, this message translates to:
  /// **'Custom'**
  String get commonCustom;

  /// No description provided for @commonCopy.
  ///
  /// In en, this message translates to:
  /// **'Copy'**
  String get commonCopy;

  /// No description provided for @commonCopied.
  ///
  /// In en, this message translates to:
  /// **'Copied to clipboard'**
  String get commonCopied;

  /// No description provided for @catFoodBeverage.
  ///
  /// In en, this message translates to:
  /// **'Food & Beverage'**
  String get catFoodBeverage;

  /// No description provided for @catItem.
  ///
  /// In en, this message translates to:
  /// **'Item'**
  String get catItem;

  /// No description provided for @catGame.
  ///
  /// In en, this message translates to:
  /// **'Game'**
  String get catGame;

  /// No description provided for @catNetworkFee.
  ///
  /// In en, this message translates to:
  /// **'Network Fee'**
  String get catNetworkFee;

  /// No description provided for @catTransport.
  ///
  /// In en, this message translates to:
  /// **'Transport'**
  String get catTransport;

  /// No description provided for @catBills.
  ///
  /// In en, this message translates to:
  /// **'Bills'**
  String get catBills;

  /// No description provided for @catOther.
  ///
  /// In en, this message translates to:
  /// **'Other'**
  String get catOther;

  /// No description provided for @pmCash.
  ///
  /// In en, this message translates to:
  /// **'Cash'**
  String get pmCash;

  /// No description provided for @pmTng.
  ///
  /// In en, this message translates to:
  /// **'TNG'**
  String get pmTng;

  /// No description provided for @pmDebitCard.
  ///
  /// In en, this message translates to:
  /// **'Debit Card'**
  String get pmDebitCard;

  /// No description provided for @pmCreditCard.
  ///
  /// In en, this message translates to:
  /// **'Credit Card'**
  String get pmCreditCard;

  /// No description provided for @pmOther.
  ///
  /// In en, this message translates to:
  /// **'Other'**
  String get pmOther;

  /// No description provided for @homeGreeting.
  ///
  /// In en, this message translates to:
  /// **'Hi, {name}'**
  String homeGreeting(String name);

  /// No description provided for @homeSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Monthly Daily Spending Review'**
  String get homeSubtitle;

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

  /// No description provided for @homePickMonthTitle.
  ///
  /// In en, this message translates to:
  /// **'Select Month'**
  String get homePickMonthTitle;

  /// No description provided for @homePickMonthTooltip.
  ///
  /// In en, this message translates to:
  /// **'Choose month and year'**
  String get homePickMonthTooltip;

  /// No description provided for @homeJumpToCurrentMonth.
  ///
  /// In en, this message translates to:
  /// **'Current'**
  String get homeJumpToCurrentMonth;

  /// No description provided for @homeBackToCurrentMonth.
  ///
  /// In en, this message translates to:
  /// **'Back to Current Month'**
  String get homeBackToCurrentMonth;

  /// No description provided for @homeViewingPastMonth.
  ///
  /// In en, this message translates to:
  /// **'Viewing past month'**
  String get homeViewingPastMonth;

  /// No description provided for @homeViewingFutureMonth.
  ///
  /// In en, this message translates to:
  /// **'Viewing future month'**
  String get homeViewingFutureMonth;

  /// No description provided for @homePrevPeriod.
  ///
  /// In en, this message translates to:
  /// **'Previous period'**
  String get homePrevPeriod;

  /// No description provided for @homeNextPeriod.
  ///
  /// In en, this message translates to:
  /// **'Next period'**
  String get homeNextPeriod;

  /// No description provided for @homePickDateTooltip.
  ///
  /// In en, this message translates to:
  /// **'Select date or range'**
  String get homePickDateTooltip;

  /// No description provided for @periodDay.
  ///
  /// In en, this message translates to:
  /// **'Day'**
  String get periodDay;

  /// No description provided for @periodWeek.
  ///
  /// In en, this message translates to:
  /// **'Week'**
  String get periodWeek;

  /// No description provided for @periodMonth.
  ///
  /// In en, this message translates to:
  /// **'Month'**
  String get periodMonth;

  /// No description provided for @periodRange.
  ///
  /// In en, this message translates to:
  /// **'Range'**
  String get periodRange;

  /// No description provided for @homeTotalSaved.
  ///
  /// In en, this message translates to:
  /// **'Total Saved'**
  String get homeTotalSaved;

  /// No description provided for @homeSavedRate.
  ///
  /// In en, this message translates to:
  /// **'{rate}% saved'**
  String homeSavedRate(String rate);

  /// No description provided for @homeMonthlyRevenue.
  ///
  /// In en, this message translates to:
  /// **'Monthly Revenue'**
  String get homeMonthlyRevenue;

  /// No description provided for @homeTotalSpending.
  ///
  /// In en, this message translates to:
  /// **'Total Spending'**
  String get homeTotalSpending;

  /// No description provided for @homeDefaultBadge.
  ///
  /// In en, this message translates to:
  /// **'Default'**
  String get homeDefaultBadge;

  /// No description provided for @homeCustomBadge.
  ///
  /// In en, this message translates to:
  /// **'Custom'**
  String get homeCustomBadge;

  /// No description provided for @homeDailyOnlyHint.
  ///
  /// In en, this message translates to:
  /// **'Daily spending only · Travel groups are tracked separately'**
  String get homeDailyOnlyHint;

  /// No description provided for @homeAllocationLabel.
  ///
  /// In en, this message translates to:
  /// **'Revenue allocation'**
  String get homeAllocationLabel;

  /// No description provided for @homeAllocationSpent.
  ///
  /// In en, this message translates to:
  /// **'{rate}% spent'**
  String homeAllocationSpent(String rate);

  /// No description provided for @homeCategoryBreakdown.
  ///
  /// In en, this message translates to:
  /// **'Spending by Category'**
  String get homeCategoryBreakdown;

  /// No description provided for @homeTapCategoryHint.
  ///
  /// In en, this message translates to:
  /// **'Tap a category for details'**
  String get homeTapCategoryHint;

  /// No description provided for @homeCategoryItemCount.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{1 item} other{{count} items}}'**
  String homeCategoryItemCount(int count);

  /// No description provided for @homeCategoryDetailSubtitle.
  ///
  /// In en, this message translates to:
  /// **'{month} · {count, plural, =1{1 expense} other{{count} expenses}}'**
  String homeCategoryDetailSubtitle(String month, int count);

  /// No description provided for @homeNoCategorySpendingTitle.
  ///
  /// In en, this message translates to:
  /// **'No daily spending this month'**
  String get homeNoCategorySpendingTitle;

  /// No description provided for @homeNoCategorySpendingSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Tap + to record an everyday expense and see your category breakdown.'**
  String get homeNoCategorySpendingSubtitle;

  /// No description provided for @homeRecentDailyActivity.
  ///
  /// In en, this message translates to:
  /// **'Recent Daily Activity'**
  String get homeRecentDailyActivity;

  /// No description provided for @homeSeeAll.
  ///
  /// In en, this message translates to:
  /// **'See all'**
  String get homeSeeAll;

  /// No description provided for @homeAddExpense.
  ///
  /// In en, this message translates to:
  /// **'Add Expense'**
  String get homeAddExpense;

  /// No description provided for @revenueEditMonthTitle.
  ///
  /// In en, this message translates to:
  /// **'Monthly Revenue ({month})'**
  String revenueEditMonthTitle(String month);

  /// No description provided for @revenueAmountLabel.
  ///
  /// In en, this message translates to:
  /// **'Revenue Amount ({currency})'**
  String revenueAmountLabel(String currency);

  /// No description provided for @revenueNoteLabel.
  ///
  /// In en, this message translates to:
  /// **'Note (optional)'**
  String get revenueNoteLabel;

  /// No description provided for @revenueNoteHint.
  ///
  /// In en, this message translates to:
  /// **'e.g., Includes year-end bonus'**
  String get revenueNoteHint;

  /// No description provided for @revenueResetToDefault.
  ///
  /// In en, this message translates to:
  /// **'Use Default ({amount})'**
  String revenueResetToDefault(String amount);

  /// No description provided for @revenueUpdatedSnack.
  ///
  /// In en, this message translates to:
  /// **'Monthly revenue updated'**
  String get revenueUpdatedSnack;

  /// No description provided for @revenueRevertedSnack.
  ///
  /// In en, this message translates to:
  /// **'Reverted to default monthly revenue'**
  String get revenueRevertedSnack;

  /// No description provided for @validationNonNegativeAmount.
  ///
  /// In en, this message translates to:
  /// **'Enter an amount >= 0'**
  String get validationNonNegativeAmount;

  /// No description provided for @txTitle.
  ///
  /// In en, this message translates to:
  /// **'Daily Activity'**
  String get txTitle;

  /// No description provided for @txSearchHint.
  ///
  /// In en, this message translates to:
  /// **'Search name, notes, categories, payment methods...'**
  String get txSearchHint;

  /// No description provided for @txFilterAll.
  ///
  /// In en, this message translates to:
  /// **'All'**
  String get txFilterAll;

  /// No description provided for @txFilterByCategory.
  ///
  /// In en, this message translates to:
  /// **'Category'**
  String get txFilterByCategory;

  /// No description provided for @txFilterByPaymentMethod.
  ///
  /// In en, this message translates to:
  /// **'Payment'**
  String get txFilterByPaymentMethod;

  /// No description provided for @txEmptyTitle.
  ///
  /// In en, this message translates to:
  /// **'No matching daily expenses'**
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

  /// No description provided for @txDeletedSnack.
  ///
  /// In en, this message translates to:
  /// **'Expense deleted'**
  String get txDeletedSnack;

  /// No description provided for @commonAllCategories.
  ///
  /// In en, this message translates to:
  /// **'All Categories'**
  String get commonAllCategories;

  /// No description provided for @commonAllPaymentMethods.
  ///
  /// In en, this message translates to:
  /// **'All Methods'**
  String get commonAllPaymentMethods;

  /// No description provided for @deleteExpenseConfirmTitle.
  ///
  /// In en, this message translates to:
  /// **'Delete expense?'**
  String get deleteExpenseConfirmTitle;

  /// No description provided for @deleteExpenseConfirmBody.
  ///
  /// In en, this message translates to:
  /// **'This spending record will be removed.'**
  String get deleteExpenseConfirmBody;

  /// No description provided for @txDetailTitle.
  ///
  /// In en, this message translates to:
  /// **'Expense Details'**
  String get txDetailTitle;

  /// No description provided for @txDetailScopeLabel.
  ///
  /// In en, this message translates to:
  /// **'Ledger Scope'**
  String get txDetailScopeLabel;

  /// No description provided for @txDetailDateLabel.
  ///
  /// In en, this message translates to:
  /// **'Date'**
  String get txDetailDateLabel;

  /// No description provided for @txDetailNoteLabel.
  ///
  /// In en, this message translates to:
  /// **'Note'**
  String get txDetailNoteLabel;

  /// No description provided for @txDetailNoNote.
  ///
  /// In en, this message translates to:
  /// **'No note added'**
  String get txDetailNoNote;

  /// No description provided for @txDetailLockedRateLabel.
  ///
  /// In en, this message translates to:
  /// **'Locked Exchange Rate'**
  String get txDetailLockedRateLabel;

  /// No description provided for @txDetailGroupAmountLabel.
  ///
  /// In en, this message translates to:
  /// **'Group Currency Amount'**
  String get txDetailGroupAmountLabel;

  /// No description provided for @txDetailNotFoundTitle.
  ///
  /// In en, this message translates to:
  /// **'Expense not found'**
  String get txDetailNotFoundTitle;

  /// No description provided for @txDetailNotFoundSubtitle.
  ///
  /// In en, this message translates to:
  /// **'This expense record may have been deleted.'**
  String get txDetailNotFoundSubtitle;

  /// No description provided for @quickAddTitle.
  ///
  /// In en, this message translates to:
  /// **'Add Expense'**
  String get quickAddTitle;

  /// No description provided for @quickAddEditTitle.
  ///
  /// In en, this message translates to:
  /// **'Edit Expense'**
  String get quickAddEditTitle;

  /// No description provided for @scopeDailyUse.
  ///
  /// In en, this message translates to:
  /// **'Daily Spending'**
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
  /// **'Home Currency Equivalent'**
  String get quickAddFxPreview;

  /// No description provided for @quickAddExchangeRateTo.
  ///
  /// In en, this message translates to:
  /// **'Exchange Rate (1 {from} → {to})'**
  String quickAddExchangeRateTo(String from, String to);

  /// No description provided for @quickAddDateLabel.
  ///
  /// In en, this message translates to:
  /// **'Date: {date}'**
  String quickAddDateLabel(String date);

  /// No description provided for @fieldExpenseTitleLabel.
  ///
  /// In en, this message translates to:
  /// **'Expense Name'**
  String get fieldExpenseTitleLabel;

  /// No description provided for @fieldExpenseTitleHint.
  ///
  /// In en, this message translates to:
  /// **'e.g., Chicken rice, Grab ride, TNB bill'**
  String get fieldExpenseTitleHint;

  /// No description provided for @fieldNoteLabel.
  ///
  /// In en, this message translates to:
  /// **'Note (optional)'**
  String get fieldNoteLabel;

  /// No description provided for @fieldNoteHint.
  ///
  /// In en, this message translates to:
  /// **'e.g., Extra details or receipt note'**
  String get fieldNoteHint;

  /// No description provided for @btnSaveExpense.
  ///
  /// In en, this message translates to:
  /// **'Save Expense'**
  String get btnSaveExpense;

  /// No description provided for @btnUpdateExpense.
  ///
  /// In en, this message translates to:
  /// **'Update Expense'**
  String get btnUpdateExpense;

  /// No description provided for @snackSelectGroupFirst.
  ///
  /// In en, this message translates to:
  /// **'Create or join a travel/event group first.'**
  String get snackSelectGroupFirst;

  /// No description provided for @snackExpenseSaved.
  ///
  /// In en, this message translates to:
  /// **'Expense saved'**
  String get snackExpenseSaved;

  /// No description provided for @snackExpenseUpdated.
  ///
  /// In en, this message translates to:
  /// **'Expense updated'**
  String get snackExpenseUpdated;

  /// No description provided for @groupsTitle.
  ///
  /// In en, this message translates to:
  /// **'Travel & Event Groups'**
  String get groupsTitle;

  /// No description provided for @groupsSeparateNote.
  ///
  /// In en, this message translates to:
  /// **'Strictly separate from Daily Spending & Monthly View'**
  String get groupsSeparateNote;

  /// No description provided for @groupsNewButton.
  ///
  /// In en, this message translates to:
  /// **'New'**
  String get groupsNewButton;

  /// No description provided for @groupsJoinButton.
  ///
  /// In en, this message translates to:
  /// **'Join'**
  String get groupsJoinButton;

  /// No description provided for @groupsConverterTooltip.
  ///
  /// In en, this message translates to:
  /// **'Currency Converter'**
  String get groupsConverterTooltip;

  /// No description provided for @groupsCreateSheetTitle.
  ///
  /// In en, this message translates to:
  /// **'New Travel / Event Group'**
  String get groupsCreateSheetTitle;

  /// No description provided for @groupsEditSheetTitle.
  ///
  /// In en, this message translates to:
  /// **'Edit Travel / Event Group'**
  String get groupsEditSheetTitle;

  /// No description provided for @fieldGroupName.
  ///
  /// In en, this message translates to:
  /// **'Group Name'**
  String get fieldGroupName;

  /// No description provided for @fieldGroupNameHint.
  ///
  /// In en, this message translates to:
  /// **'e.g., Singapore Trip 2026'**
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
  /// **'Starting Budget'**
  String get fieldStartingBudget;

  /// No description provided for @groupsSetBudgetTitle.
  ///
  /// In en, this message translates to:
  /// **'Set a starting budget'**
  String get groupsSetBudgetTitle;

  /// No description provided for @groupsSetBudgetOnSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Track remaining money and budget progress'**
  String get groupsSetBudgetOnSubtitle;

  /// No description provided for @groupsSetBudgetOffSubtitle.
  ///
  /// In en, this message translates to:
  /// **'No budget limit — track total spending only'**
  String get groupsSetBudgetOffSubtitle;

  /// No description provided for @groupsNoBudgetBadge.
  ///
  /// In en, this message translates to:
  /// **'No budget'**
  String get groupsNoBudgetBadge;

  /// No description provided for @groupsBudgetHintOptional.
  ///
  /// In en, this message translates to:
  /// **'0 for no budget'**
  String get groupsBudgetHintOptional;

  /// No description provided for @validationBudgetPositive.
  ///
  /// In en, this message translates to:
  /// **'Enter budget > 0'**
  String get validationBudgetPositive;

  /// No description provided for @btnCreateGroup.
  ///
  /// In en, this message translates to:
  /// **'Create Group'**
  String get btnCreateGroup;

  /// No description provided for @btnUpdateGroup.
  ///
  /// In en, this message translates to:
  /// **'Update Group'**
  String get btnUpdateGroup;

  /// No description provided for @groupsCreatedSnack.
  ///
  /// In en, this message translates to:
  /// **'Group created'**
  String get groupsCreatedSnack;

  /// No description provided for @groupsUpdatedSnack.
  ///
  /// In en, this message translates to:
  /// **'Group updated'**
  String get groupsUpdatedSnack;

  /// No description provided for @groupsDeletedSnack.
  ///
  /// In en, this message translates to:
  /// **'Group deleted'**
  String get groupsDeletedSnack;

  /// No description provided for @groupsMoreOptionsTooltip.
  ///
  /// In en, this message translates to:
  /// **'More options for {name}'**
  String groupsMoreOptionsTooltip(String name);

  /// No description provided for @groupsHideAction.
  ///
  /// In en, this message translates to:
  /// **'Hide group'**
  String get groupsHideAction;

  /// No description provided for @groupsShowAction.
  ///
  /// In en, this message translates to:
  /// **'Show group'**
  String get groupsShowAction;

  /// No description provided for @deleteGroupConfirmTitle.
  ///
  /// In en, this message translates to:
  /// **'Delete \"{name}\"?'**
  String deleteGroupConfirmTitle(String name);

  /// No description provided for @deleteGroupConfirmBody.
  ///
  /// In en, this message translates to:
  /// **'This will delete the group and its {count, plural, =0{0 expenses} =1{1 expense} other{{count} expenses}}. Daily spending and Monthly View are not affected.'**
  String deleteGroupConfirmBody(int count);

  /// No description provided for @groupsEmptyTitle.
  ///
  /// In en, this message translates to:
  /// **'No travel or event groups yet'**
  String get groupsEmptyTitle;

  /// No description provided for @groupsEmptySubtitle.
  ///
  /// In en, this message translates to:
  /// **'Create a personal or shared group with a starting budget, or join with an invitation number.'**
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

  /// No description provided for @groupsHomeSpentLabel.
  ///
  /// In en, this message translates to:
  /// **'Actual spent: {amount}'**
  String groupsHomeSpentLabel(String amount);

  /// No description provided for @groupsSortLatestUpdated.
  ///
  /// In en, this message translates to:
  /// **'Latest Updated'**
  String get groupsSortLatestUpdated;

  /// No description provided for @groupsSortLastTouched.
  ///
  /// In en, this message translates to:
  /// **'Last Opened'**
  String get groupsSortLastTouched;

  /// No description provided for @groupsSortCustomOrder.
  ///
  /// In en, this message translates to:
  /// **'Custom Order'**
  String get groupsSortCustomOrder;

  /// No description provided for @groupsManageButton.
  ///
  /// In en, this message translates to:
  /// **'Manage'**
  String get groupsManageButton;

  /// No description provided for @groupsManageWithHidden.
  ///
  /// In en, this message translates to:
  /// **'Manage ({count} hidden)'**
  String groupsManageWithHidden(int count);

  /// No description provided for @groupsManageSheetTitle.
  ///
  /// In en, this message translates to:
  /// **'Sort & Visibility'**
  String get groupsManageSheetTitle;

  /// No description provided for @groupsManageSheetSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Choose how groups are ordered, filter by type, or hide trips you do not want to view right now.'**
  String get groupsManageSheetSubtitle;

  /// No description provided for @groupsFilterTypeLabel.
  ///
  /// In en, this message translates to:
  /// **'Group Type'**
  String get groupsFilterTypeLabel;

  /// No description provided for @groupsShowHiddenTitle.
  ///
  /// In en, this message translates to:
  /// **'Show hidden groups'**
  String get groupsShowHiddenTitle;

  /// No description provided for @groupsShowHiddenSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Preview hidden trips dimmed in the list'**
  String get groupsShowHiddenSubtitle;

  /// No description provided for @groupsSequenceVisibilityTitle.
  ///
  /// In en, this message translates to:
  /// **'Sequence & Visibility'**
  String get groupsSequenceVisibilityTitle;

  /// No description provided for @groupsSequenceVisibilityHint.
  ///
  /// In en, this message translates to:
  /// **'Drag or use arrows for Custom Order · Toggle switch to show or hide'**
  String get groupsSequenceVisibilityHint;

  /// No description provided for @groupsHiddenBadge.
  ///
  /// In en, this message translates to:
  /// **'Hidden'**
  String get groupsHiddenBadge;

  /// No description provided for @groupsVisibleLabel.
  ///
  /// In en, this message translates to:
  /// **'Visible'**
  String get groupsVisibleLabel;

  /// No description provided for @groupsFilteredEmptyTitle.
  ///
  /// In en, this message translates to:
  /// **'No matching groups shown'**
  String get groupsFilteredEmptyTitle;

  /// No description provided for @groupsFilteredEmptySubtitle.
  ///
  /// In en, this message translates to:
  /// **'All groups are hidden or filtered out. Adjust visibility or show all groups to view them again.'**
  String get groupsFilteredEmptySubtitle;

  /// No description provided for @groupsFilteredEmptyAction.
  ///
  /// In en, this message translates to:
  /// **'Manage Visibility'**
  String get groupsFilteredEmptyAction;

  /// No description provided for @groupsShowAllAction.
  ///
  /// In en, this message translates to:
  /// **'Show All Groups'**
  String get groupsShowAllAction;

  /// No description provided for @groupsMoveUpTooltip.
  ///
  /// In en, this message translates to:
  /// **'Move {name} up'**
  String groupsMoveUpTooltip(String name);

  /// No description provided for @groupsMoveDownTooltip.
  ///
  /// In en, this message translates to:
  /// **'Move {name} down'**
  String groupsMoveDownTooltip(String name);

  /// No description provided for @groupsVisibilityToggleLabel.
  ///
  /// In en, this message translates to:
  /// **'Show {name}'**
  String groupsVisibilityToggleLabel(String name);

  /// No description provided for @joinGroupTitle.
  ///
  /// In en, this message translates to:
  /// **'Join Shared Group'**
  String get joinGroupTitle;

  /// No description provided for @joinGroupSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Enter the 6-digit invitation number shared by the group owner.'**
  String get joinGroupSubtitle;

  /// No description provided for @joinGroupCodeLabel.
  ///
  /// In en, this message translates to:
  /// **'Invitation Number'**
  String get joinGroupCodeLabel;

  /// No description provided for @joinGroupCodeHint.
  ///
  /// In en, this message translates to:
  /// **'e.g., 739204'**
  String get joinGroupCodeHint;

  /// No description provided for @joinGroupCodeInvalid.
  ///
  /// In en, this message translates to:
  /// **'Enter a valid invitation number'**
  String get joinGroupCodeInvalid;

  /// No description provided for @joinGroupAction.
  ///
  /// In en, this message translates to:
  /// **'Join Group'**
  String get joinGroupAction;

  /// No description provided for @joinGroupSuccess.
  ///
  /// In en, this message translates to:
  /// **'Joined shared group'**
  String get joinGroupSuccess;

  /// No description provided for @joinGroupAlreadyMember.
  ///
  /// In en, this message translates to:
  /// **'You are already a member of this group.'**
  String get joinGroupAlreadyMember;

  /// No description provided for @joinGroupNotFound.
  ///
  /// In en, this message translates to:
  /// **'No shared group found for that invitation number.'**
  String get joinGroupNotFound;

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

  /// No description provided for @groupDetailOverBudgetPill.
  ///
  /// In en, this message translates to:
  /// **'Over budget'**
  String get groupDetailOverBudgetPill;

  /// No description provided for @groupDetailStartingMoney.
  ///
  /// In en, this message translates to:
  /// **'Starting Budget'**
  String get groupDetailStartingMoney;

  /// No description provided for @groupDetailTotalSpent.
  ///
  /// In en, this message translates to:
  /// **'Total Spent'**
  String get groupDetailTotalSpent;

  /// No description provided for @groupDetailHomeCurrencySummary.
  ///
  /// In en, this message translates to:
  /// **'Home Currency ({currency})'**
  String groupDetailHomeCurrencySummary(String currency);

  /// No description provided for @groupDetailInviteNumber.
  ///
  /// In en, this message translates to:
  /// **'Invitation Number'**
  String get groupDetailInviteNumber;

  /// No description provided for @groupDetailInviteHint.
  ///
  /// In en, this message translates to:
  /// **'Share this number so others can join'**
  String get groupDetailInviteHint;

  /// No description provided for @groupDetailRegenerateCode.
  ///
  /// In en, this message translates to:
  /// **'New Code'**
  String get groupDetailRegenerateCode;

  /// No description provided for @groupDetailCodeRegenerated.
  ///
  /// In en, this message translates to:
  /// **'Invitation number regenerated'**
  String get groupDetailCodeRegenerated;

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
  /// **'Tap \"Add Expense\" to record your first travel cost.'**
  String get groupDetailNoExpensesSubtitle;

  /// No description provided for @converterTitle.
  ///
  /// In en, this message translates to:
  /// **'Travel Currency Converter'**
  String get converterTitle;

  /// No description provided for @converterSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Quickly check how much foreign spending costs in your home currency.'**
  String get converterSubtitle;

  /// No description provided for @converterFrom.
  ///
  /// In en, this message translates to:
  /// **'From'**
  String get converterFrom;

  /// No description provided for @converterTo.
  ///
  /// In en, this message translates to:
  /// **'To'**
  String get converterTo;

  /// No description provided for @converterSwapTooltip.
  ///
  /// In en, this message translates to:
  /// **'Swap currencies'**
  String get converterSwapTooltip;

  /// No description provided for @converterRateLabel.
  ///
  /// In en, this message translates to:
  /// **'Rate (1 {from} → {to})'**
  String converterRateLabel(String from, String to);

  /// No description provided for @converterResultLabel.
  ///
  /// In en, this message translates to:
  /// **'Converted Amount'**
  String get converterResultLabel;

  /// No description provided for @categoriesTitle.
  ///
  /// In en, this message translates to:
  /// **'Spending Categories'**
  String get categoriesTitle;

  /// No description provided for @categoriesNewButton.
  ///
  /// In en, this message translates to:
  /// **'New'**
  String get categoriesNewButton;

  /// No description provided for @categoriesCreateTitle.
  ///
  /// In en, this message translates to:
  /// **'New Category'**
  String get categoriesCreateTitle;

  /// No description provided for @categoriesEditTitle.
  ///
  /// In en, this message translates to:
  /// **'Edit Category'**
  String get categoriesEditTitle;

  /// No description provided for @categoriesNameLabel.
  ///
  /// In en, this message translates to:
  /// **'Category Name'**
  String get categoriesNameLabel;

  /// No description provided for @categoriesNameHint.
  ///
  /// In en, this message translates to:
  /// **'e.g., Pet Supplies'**
  String get categoriesNameHint;

  /// No description provided for @categoriesNameRequired.
  ///
  /// In en, this message translates to:
  /// **'Enter a category name'**
  String get categoriesNameRequired;

  /// No description provided for @categoriesIconLabel.
  ///
  /// In en, this message translates to:
  /// **'Icon'**
  String get categoriesIconLabel;

  /// No description provided for @categoriesColorLabel.
  ///
  /// In en, this message translates to:
  /// **'Color'**
  String get categoriesColorLabel;

  /// No description provided for @categoriesSystemSection.
  ///
  /// In en, this message translates to:
  /// **'System Defaults'**
  String get categoriesSystemSection;

  /// No description provided for @categoriesCustomSection.
  ///
  /// In en, this message translates to:
  /// **'Your Custom Categories'**
  String get categoriesCustomSection;

  /// No description provided for @categoriesCustomEmpty.
  ///
  /// In en, this message translates to:
  /// **'No custom categories yet. Tap + New to add your own.'**
  String get categoriesCustomEmpty;

  /// No description provided for @categoriesSavedSnack.
  ///
  /// In en, this message translates to:
  /// **'Category saved'**
  String get categoriesSavedSnack;

  /// No description provided for @categoriesDeletedSnack.
  ///
  /// In en, this message translates to:
  /// **'Category deleted (existing expenses moved to Other)'**
  String get categoriesDeletedSnack;

  /// No description provided for @paymentMethodsTitle.
  ///
  /// In en, this message translates to:
  /// **'Payment Methods'**
  String get paymentMethodsTitle;

  /// No description provided for @paymentMethodsSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Selection tags only · No wallet balances or transfers'**
  String get paymentMethodsSubtitle;

  /// No description provided for @paymentMethodsNewButton.
  ///
  /// In en, this message translates to:
  /// **'New'**
  String get paymentMethodsNewButton;

  /// No description provided for @paymentMethodsCreateTitle.
  ///
  /// In en, this message translates to:
  /// **'New Payment Method'**
  String get paymentMethodsCreateTitle;

  /// No description provided for @paymentMethodsEditTitle.
  ///
  /// In en, this message translates to:
  /// **'Edit Payment Method'**
  String get paymentMethodsEditTitle;

  /// No description provided for @paymentMethodsNameLabel.
  ///
  /// In en, this message translates to:
  /// **'Method Name'**
  String get paymentMethodsNameLabel;

  /// No description provided for @paymentMethodsNameHint.
  ///
  /// In en, this message translates to:
  /// **'e.g., GrabPay or Maybank QR'**
  String get paymentMethodsNameHint;

  /// No description provided for @paymentMethodsNameRequired.
  ///
  /// In en, this message translates to:
  /// **'Enter a payment method name'**
  String get paymentMethodsNameRequired;

  /// No description provided for @paymentMethodsSystemSection.
  ///
  /// In en, this message translates to:
  /// **'System Defaults'**
  String get paymentMethodsSystemSection;

  /// No description provided for @paymentMethodsCustomSection.
  ///
  /// In en, this message translates to:
  /// **'Your Custom Methods'**
  String get paymentMethodsCustomSection;

  /// No description provided for @paymentMethodsCustomEmpty.
  ///
  /// In en, this message translates to:
  /// **'No custom payment methods yet. Tap + New to add your own.'**
  String get paymentMethodsCustomEmpty;

  /// No description provided for @paymentMethodsSavedSnack.
  ///
  /// In en, this message translates to:
  /// **'Payment method saved'**
  String get paymentMethodsSavedSnack;

  /// No description provided for @paymentMethodsDeletedSnack.
  ///
  /// In en, this message translates to:
  /// **'Payment method deleted (existing expenses moved to Other)'**
  String get paymentMethodsDeletedSnack;

  /// No description provided for @profileManagementSection.
  ///
  /// In en, this message translates to:
  /// **'Finance Setup'**
  String get profileManagementSection;

  /// No description provided for @profileDefaultRevenue.
  ///
  /// In en, this message translates to:
  /// **'Default Monthly Revenue'**
  String get profileDefaultRevenue;

  /// No description provided for @profileDefaultRevenueSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Used automatically when a month has no custom revenue'**
  String get profileDefaultRevenueSubtitle;

  /// No description provided for @profileEditDefaultRevenueTitle.
  ///
  /// In en, this message translates to:
  /// **'Default Monthly Revenue'**
  String get profileEditDefaultRevenueTitle;

  /// No description provided for @profileDefaultRevenueSaved.
  ///
  /// In en, this message translates to:
  /// **'Default monthly revenue updated'**
  String get profileDefaultRevenueSaved;

  /// No description provided for @profileCategoriesSubtitle.
  ///
  /// In en, this message translates to:
  /// **'{count} categories (defaults + custom)'**
  String profileCategoriesSubtitle(int count);

  /// No description provided for @profilePaymentMethodsSubtitle.
  ///
  /// In en, this message translates to:
  /// **'{count} methods · Selection only'**
  String profilePaymentMethodsSubtitle(int count);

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

  /// No description provided for @settingsAppSection.
  ///
  /// In en, this message translates to:
  /// **'App'**
  String get settingsAppSection;

  /// No description provided for @settingsCheckUpdates.
  ///
  /// In en, this message translates to:
  /// **'Check for Updates'**
  String get settingsCheckUpdates;

  /// No description provided for @settingsCurrentVersion.
  ///
  /// In en, this message translates to:
  /// **'Version {version} ({build})'**
  String settingsCurrentVersion(String version, int build);

  /// No description provided for @settingsCheckingUpdates.
  ///
  /// In en, this message translates to:
  /// **'Checking for updates...'**
  String get settingsCheckingUpdates;

  /// No description provided for @settingsUpToDate.
  ///
  /// In en, this message translates to:
  /// **'Latest version · v{version}'**
  String settingsUpToDate(String version);

  /// No description provided for @settingsUpToDateSnack.
  ///
  /// In en, this message translates to:
  /// **'You are already on the latest version (v{version}).'**
  String settingsUpToDateSnack(String version);

  /// No description provided for @settingsLatestBadge.
  ///
  /// In en, this message translates to:
  /// **'Latest'**
  String get settingsLatestBadge;

  /// No description provided for @settingsCheckAction.
  ///
  /// In en, this message translates to:
  /// **'Check'**
  String get settingsCheckAction;

  /// No description provided for @settingsUpdateAvailableSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Version {version} is available'**
  String settingsUpdateAvailableSubtitle(String version);

  /// No description provided for @settingsUpdateAction.
  ///
  /// In en, this message translates to:
  /// **'Update'**
  String get settingsUpdateAction;

  /// No description provided for @settingsDownloadAndInstall.
  ///
  /// In en, this message translates to:
  /// **'Download & Install'**
  String get settingsDownloadAndInstall;

  /// No description provided for @settingsDownloadingUpdate.
  ///
  /// In en, this message translates to:
  /// **'Downloading v{version} · {percent}%'**
  String settingsDownloadingUpdate(String version, int percent);

  /// No description provided for @settingsDownloadingIndeterminate.
  ///
  /// In en, this message translates to:
  /// **'Downloading v{version}...'**
  String settingsDownloadingIndeterminate(String version);

  /// No description provided for @settingsReadyToInstallSubtitle.
  ///
  /// In en, this message translates to:
  /// **'v{version} downloaded · Tap to install'**
  String settingsReadyToInstallSubtitle(String version);

  /// No description provided for @settingsInstallAction.
  ///
  /// In en, this message translates to:
  /// **'Install'**
  String get settingsInstallAction;

  /// No description provided for @settingsInstallPermissionSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Allow installing updates in Settings, then tap Install'**
  String get settingsInstallPermissionSubtitle;

  /// No description provided for @settingsInstallPermissionSnack.
  ///
  /// In en, this message translates to:
  /// **'Enable \"Allow from this source\" in Settings, then return and tap Install.'**
  String get settingsInstallPermissionSnack;

  /// No description provided for @settingsDownloadFailedSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Download failed · Tap to retry'**
  String get settingsDownloadFailedSubtitle;

  /// No description provided for @settingsInstallFailedSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Unable to open installer · Tap to retry'**
  String get settingsInstallFailedSubtitle;

  /// No description provided for @settingsUpdateFailedSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Unable to check right now · Tap to retry'**
  String get settingsUpdateFailedSubtitle;

  /// No description provided for @settingsRetryAction.
  ///
  /// In en, this message translates to:
  /// **'Retry'**
  String get settingsRetryAction;

  /// No description provided for @settingsUpdateDialogTitle.
  ///
  /// In en, this message translates to:
  /// **'Update Available'**
  String get settingsUpdateDialogTitle;

  /// No description provided for @settingsUpdateDialogBody.
  ///
  /// In en, this message translates to:
  /// **'A newer version (v{latest}) is available. You are currently using v{current}.'**
  String settingsUpdateDialogBody(String latest, String current);

  /// No description provided for @settingsUpdateApkSize.
  ///
  /// In en, this message translates to:
  /// **'Download size: {size}'**
  String settingsUpdateApkSize(String size);

  /// No description provided for @settingsUpdateLater.
  ///
  /// In en, this message translates to:
  /// **'Later'**
  String get settingsUpdateLater;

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

  /// No description provided for @btnForgotPassword.
  ///
  /// In en, this message translates to:
  /// **'Forgot password?'**
  String get btnForgotPassword;

  /// No description provided for @forgotPasswordTitle.
  ///
  /// In en, this message translates to:
  /// **'Reset password'**
  String get forgotPasswordTitle;

  /// No description provided for @forgotPasswordSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Enter your account email and we will send a 6-digit verification code.'**
  String get forgotPasswordSubtitle;

  /// No description provided for @resetPasswordTitle.
  ///
  /// In en, this message translates to:
  /// **'Verify and set new password'**
  String get resetPasswordTitle;

  /// No description provided for @resetPasswordSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Enter the 6-digit code sent to your email and choose a new password.'**
  String get resetPasswordSubtitle;

  /// No description provided for @btnSendResetCode.
  ///
  /// In en, this message translates to:
  /// **'Send Verification Code'**
  String get btnSendResetCode;

  /// No description provided for @forgotPasswordCodeSentBanner.
  ///
  /// In en, this message translates to:
  /// **'Verification code sent to {email}. Valid for {minutes} minutes.'**
  String forgotPasswordCodeSentBanner(String email, int minutes);

  /// No description provided for @forgotPasswordCodeSentSnack.
  ///
  /// In en, this message translates to:
  /// **'If an account exists for that email, a 6-digit verification code has been sent.'**
  String get forgotPasswordCodeSentSnack;

  /// No description provided for @btnChangeEmail.
  ///
  /// In en, this message translates to:
  /// **'Change email'**
  String get btnChangeEmail;

  /// No description provided for @fieldVerificationCode.
  ///
  /// In en, this message translates to:
  /// **'6-Digit Verification Code'**
  String get fieldVerificationCode;

  /// No description provided for @validationVerificationCode.
  ///
  /// In en, this message translates to:
  /// **'Enter the 6-digit verification code'**
  String get validationVerificationCode;

  /// No description provided for @fieldNewPassword.
  ///
  /// In en, this message translates to:
  /// **'New Password'**
  String get fieldNewPassword;

  /// No description provided for @fieldConfirmPassword.
  ///
  /// In en, this message translates to:
  /// **'Confirm New Password'**
  String get fieldConfirmPassword;

  /// No description provided for @validationPasswordsDoNotMatch.
  ///
  /// In en, this message translates to:
  /// **'Passwords do not match'**
  String get validationPasswordsDoNotMatch;

  /// No description provided for @btnResetPassword.
  ///
  /// In en, this message translates to:
  /// **'Reset Password'**
  String get btnResetPassword;

  /// No description provided for @btnResendCode.
  ///
  /// In en, this message translates to:
  /// **'Resend code'**
  String get btnResendCode;

  /// No description provided for @btnResendCodeIn.
  ///
  /// In en, this message translates to:
  /// **'Resend code in {seconds}s'**
  String btnResendCodeIn(int seconds);

  /// No description provided for @btnBackToSignIn.
  ///
  /// In en, this message translates to:
  /// **'Back to Sign In'**
  String get btnBackToSignIn;

  /// No description provided for @resetPasswordSuccessSnack.
  ///
  /// In en, this message translates to:
  /// **'Password updated. Sign in with your new password.'**
  String get resetPasswordSuccessSnack;

  /// No description provided for @forgotPasswordFailedFallback.
  ///
  /// In en, this message translates to:
  /// **'Unable to send verification code. Please try again.'**
  String get forgotPasswordFailedFallback;

  /// No description provided for @resetPasswordFailedFallback.
  ///
  /// In en, this message translates to:
  /// **'Unable to reset password. Please try again.'**
  String get resetPasswordFailedFallback;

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
  /// **'Set your home currency and monthly revenue to start tracking.'**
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

  /// No description provided for @showPasswordTooltip.
  ///
  /// In en, this message translates to:
  /// **'Show password'**
  String get showPasswordTooltip;

  /// No description provided for @hidePasswordTooltip.
  ///
  /// In en, this message translates to:
  /// **'Hide password'**
  String get hidePasswordTooltip;

  /// No description provided for @clearSearchTooltip.
  ///
  /// In en, this message translates to:
  /// **'Clear search'**
  String get clearSearchTooltip;

  /// No description provided for @pickerSelectCategory.
  ///
  /// In en, this message translates to:
  /// **'Select Category'**
  String get pickerSelectCategory;

  /// No description provided for @pickerSearchCategoriesHint.
  ///
  /// In en, this message translates to:
  /// **'Search categories...'**
  String get pickerSearchCategoriesHint;

  /// No description provided for @pickerSelectPaymentMethod.
  ///
  /// In en, this message translates to:
  /// **'Select Payment Method'**
  String get pickerSelectPaymentMethod;

  /// No description provided for @pickerSearchPaymentMethodsHint.
  ///
  /// In en, this message translates to:
  /// **'Search payment methods...'**
  String get pickerSearchPaymentMethodsHint;

  /// No description provided for @pickerSelectCurrency.
  ///
  /// In en, this message translates to:
  /// **'Select Currency'**
  String get pickerSelectCurrency;

  /// No description provided for @pickerSearchCurrenciesHint.
  ///
  /// In en, this message translates to:
  /// **'Search currency code or name...'**
  String get pickerSearchCurrenciesHint;

  /// No description provided for @pickerNoMatches.
  ///
  /// In en, this message translates to:
  /// **'No matching options found'**
  String get pickerNoMatches;

  /// No description provided for @pickerApply.
  ///
  /// In en, this message translates to:
  /// **'Apply'**
  String get pickerApply;

  /// No description provided for @pickerApplyCount.
  ///
  /// In en, this message translates to:
  /// **'Apply ({count})'**
  String pickerApplyCount(int count);

  /// No description provided for @pickerClearAll.
  ///
  /// In en, this message translates to:
  /// **'All (Clear)'**
  String get pickerClearAll;

  /// No description provided for @txFilterCategoriesCount.
  ///
  /// In en, this message translates to:
  /// **'{count} Categories'**
  String txFilterCategoriesCount(int count);

  /// No description provided for @txFilterPaymentMethodsCount.
  ///
  /// In en, this message translates to:
  /// **'{count} Payments'**
  String txFilterPaymentMethodsCount(int count);

  /// No description provided for @listShowingCount.
  ///
  /// In en, this message translates to:
  /// **'Showing {shown} of {total}'**
  String listShowingCount(int shown, int total);

  /// No description provided for @listLoadMore.
  ///
  /// In en, this message translates to:
  /// **'Load more (+{count})'**
  String listLoadMore(int count);

  /// No description provided for @fieldGroupHomeCurrency.
  ///
  /// In en, this message translates to:
  /// **'Home / Compare Currency'**
  String get fieldGroupHomeCurrency;

  /// No description provided for @groupDetailSearchHint.
  ///
  /// In en, this message translates to:
  /// **'Search group notes, categories, payments...'**
  String get groupDetailSearchHint;

  /// No description provided for @groupDetailFilteredEmptyTitle.
  ///
  /// In en, this message translates to:
  /// **'No matching group expenses'**
  String get groupDetailFilteredEmptyTitle;

  /// No description provided for @groupDetailFilteredEmptySubtitle.
  ///
  /// In en, this message translates to:
  /// **'Try a different date range, category, or payment filter.'**
  String get groupDetailFilteredEmptySubtitle;

  /// No description provided for @registerEmailExistsError.
  ///
  /// In en, this message translates to:
  /// **'An account with this email already exists. Try signing in instead.'**
  String get registerEmailExistsError;

  /// No description provided for @loginFailedFallback.
  ///
  /// In en, this message translates to:
  /// **'Sign in failed. Please check your email and password.'**
  String get loginFailedFallback;

  /// No description provided for @registerFailedFallback.
  ///
  /// In en, this message translates to:
  /// **'Registration failed. Please try again.'**
  String get registerFailedFallback;

  /// No description provided for @profileSpendingWarning.
  ///
  /// In en, this message translates to:
  /// **'Spending Warning Alert'**
  String get profileSpendingWarning;

  /// No description provided for @spendingWarningOff.
  ///
  /// In en, this message translates to:
  /// **'Off'**
  String get spendingWarningOff;

  /// No description provided for @spendingWarningPercentSummary.
  ///
  /// In en, this message translates to:
  /// **'Alert above {percent}% of monthly revenue'**
  String spendingWarningPercentSummary(String percent);

  /// No description provided for @spendingWarningAmountSummary.
  ///
  /// In en, this message translates to:
  /// **'Alert above {amount}'**
  String spendingWarningAmountSummary(String amount);

  /// No description provided for @spendingWarningSheetTitle.
  ///
  /// In en, this message translates to:
  /// **'Monthly Spending Warning'**
  String get spendingWarningSheetTitle;

  /// No description provided for @spendingWarningSheetSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Turn the Home progress bar red when daily spending exceeds your chosen limit.'**
  String get spendingWarningSheetSubtitle;

  /// No description provided for @spendingWarningModeOff.
  ///
  /// In en, this message translates to:
  /// **'Off'**
  String get spendingWarningModeOff;

  /// No description provided for @spendingWarningModePercent.
  ///
  /// In en, this message translates to:
  /// **'% of Revenue'**
  String get spendingWarningModePercent;

  /// No description provided for @spendingWarningModeAmount.
  ///
  /// In en, this message translates to:
  /// **'Fixed Amount'**
  String get spendingWarningModeAmount;

  /// No description provided for @spendingWarningPercentLabel.
  ///
  /// In en, this message translates to:
  /// **'Warning Percentage (%)'**
  String get spendingWarningPercentLabel;

  /// No description provided for @spendingWarningAmountLabel.
  ///
  /// In en, this message translates to:
  /// **'Warning Amount ({currency})'**
  String spendingWarningAmountLabel(String currency);

  /// No description provided for @validationPercentRange.
  ///
  /// In en, this message translates to:
  /// **'Enter a percentage between 1 and 100'**
  String get validationPercentRange;

  /// No description provided for @spendingWarningSavedSnack.
  ///
  /// In en, this message translates to:
  /// **'Spending warning alert updated'**
  String get spendingWarningSavedSnack;

  /// No description provided for @homeWarningBadgePercent.
  ///
  /// In en, this message translates to:
  /// **'Warning · >{percent}%'**
  String homeWarningBadgePercent(String percent);

  /// No description provided for @homeWarningBadgeAmount.
  ///
  /// In en, this message translates to:
  /// **'Warning · >{amount}'**
  String homeWarningBadgeAmount(String amount);

  /// No description provided for @fixedExpensesTitle.
  ///
  /// In en, this message translates to:
  /// **'Fixed Monthly Spending'**
  String get fixedExpensesTitle;

  /// No description provided for @profileFixedExpensesSubtitle.
  ///
  /// In en, this message translates to:
  /// **'{count} active monthly items'**
  String profileFixedExpensesSubtitle(int count);

  /// No description provided for @fixedExpensesSummaryLabel.
  ///
  /// In en, this message translates to:
  /// **'Active Monthly Fixed Total'**
  String get fixedExpensesSummaryLabel;

  /// No description provided for @fixedExpensesAddTitle.
  ///
  /// In en, this message translates to:
  /// **'Add Fixed Spending'**
  String get fixedExpensesAddTitle;

  /// No description provided for @fixedExpensesEditTitle.
  ///
  /// In en, this message translates to:
  /// **'Edit Fixed Spending'**
  String get fixedExpensesEditTitle;

  /// No description provided for @fixedExpensesPresetsLabel.
  ///
  /// In en, this message translates to:
  /// **'Quick Presets (optional)'**
  String get fixedExpensesPresetsLabel;

  /// No description provided for @fixedPresetRent.
  ///
  /// In en, this message translates to:
  /// **'Rent'**
  String get fixedPresetRent;

  /// No description provided for @fixedPresetMobile.
  ///
  /// In en, this message translates to:
  /// **'Mobile Fee'**
  String get fixedPresetMobile;

  /// No description provided for @fixedPresetElectric.
  ///
  /// In en, this message translates to:
  /// **'Electric Bill'**
  String get fixedPresetElectric;

  /// No description provided for @fixedPresetWater.
  ///
  /// In en, this message translates to:
  /// **'Water Bill'**
  String get fixedPresetWater;

  /// No description provided for @fixedPresetInternet.
  ///
  /// In en, this message translates to:
  /// **'Internet'**
  String get fixedPresetInternet;

  /// No description provided for @fixedPresetInstallment.
  ///
  /// In en, this message translates to:
  /// **'Installment'**
  String get fixedPresetInstallment;

  /// No description provided for @fixedExpensesDayOfMonth.
  ///
  /// In en, this message translates to:
  /// **'Billing Day (1-31)'**
  String get fixedExpensesDayOfMonth;

  /// No description provided for @fixedExpensesDayBadge.
  ///
  /// In en, this message translates to:
  /// **'Day {day} monthly'**
  String fixedExpensesDayBadge(int day);

  /// No description provided for @fixedExpensesActiveToggle.
  ///
  /// In en, this message translates to:
  /// **'Auto-add every month'**
  String get fixedExpensesActiveToggle;

  /// No description provided for @fixedExpensesPausedBadge.
  ///
  /// In en, this message translates to:
  /// **'Paused'**
  String get fixedExpensesPausedBadge;

  /// No description provided for @fixedExpensesEmptyTitle.
  ///
  /// In en, this message translates to:
  /// **'No fixed monthly spending yet'**
  String get fixedExpensesEmptyTitle;

  /// No description provided for @fixedExpensesEmptySubtitle.
  ///
  /// In en, this message translates to:
  /// **'Add recurring bills like rent, mobile, electric, water, or installments to auto-record every month.'**
  String get fixedExpensesEmptySubtitle;

  /// No description provided for @fixedExpensesCreatedSnack.
  ///
  /// In en, this message translates to:
  /// **'Fixed spending added and applied to this month'**
  String get fixedExpensesCreatedSnack;

  /// No description provided for @fixedExpensesUpdatedSnack.
  ///
  /// In en, this message translates to:
  /// **'Fixed spending updated'**
  String get fixedExpensesUpdatedSnack;

  /// No description provided for @fixedExpensesDeletedSnack.
  ///
  /// In en, this message translates to:
  /// **'Fixed spending removed (past records kept)'**
  String get fixedExpensesDeletedSnack;

  /// No description provided for @fixedExpensesDeleteTitle.
  ///
  /// In en, this message translates to:
  /// **'Delete \"{title}\"?'**
  String fixedExpensesDeleteTitle(String title);

  /// No description provided for @fixedExpensesDeleteBody.
  ///
  /// In en, this message translates to:
  /// **'This stops future monthly auto-entries. Expenses already recorded in past months will stay intact.'**
  String get fixedExpensesDeleteBody;

  /// No description provided for @validationDayOfMonth.
  ///
  /// In en, this message translates to:
  /// **'Enter a day between 1 and 31'**
  String get validationDayOfMonth;

  /// No description provided for @quickAddTypeExpense.
  ///
  /// In en, this message translates to:
  /// **'Expense'**
  String get quickAddTypeExpense;

  /// No description provided for @quickAddTypeIncome.
  ///
  /// In en, this message translates to:
  /// **'Income'**
  String get quickAddTypeIncome;

  /// No description provided for @incomeAddTitle.
  ///
  /// In en, this message translates to:
  /// **'Add Income'**
  String get incomeAddTitle;

  /// No description provided for @incomeEditTitle.
  ///
  /// In en, this message translates to:
  /// **'Edit Income'**
  String get incomeEditTitle;

  /// No description provided for @incomeTitleLabel.
  ///
  /// In en, this message translates to:
  /// **'Income Name'**
  String get incomeTitleLabel;

  /// No description provided for @incomeTitleHint.
  ///
  /// In en, this message translates to:
  /// **'e.g., Freelance design, Weekend part-time'**
  String get incomeTitleHint;

  /// No description provided for @incomeSourceLabel.
  ///
  /// In en, this message translates to:
  /// **'Source (optional)'**
  String get incomeSourceLabel;

  /// No description provided for @incomePresetPartTime.
  ///
  /// In en, this message translates to:
  /// **'Part-time'**
  String get incomePresetPartTime;

  /// No description provided for @incomePresetFreelance.
  ///
  /// In en, this message translates to:
  /// **'Freelance'**
  String get incomePresetFreelance;

  /// No description provided for @incomePresetBonus.
  ///
  /// In en, this message translates to:
  /// **'Bonus'**
  String get incomePresetBonus;

  /// No description provided for @incomePresetAllowance.
  ///
  /// In en, this message translates to:
  /// **'Allowance'**
  String get incomePresetAllowance;

  /// No description provided for @incomePresetInvestment.
  ///
  /// In en, this message translates to:
  /// **'Investment'**
  String get incomePresetInvestment;

  /// No description provided for @incomePresetOther.
  ///
  /// In en, this message translates to:
  /// **'Other'**
  String get incomePresetOther;

  /// No description provided for @btnSaveIncome.
  ///
  /// In en, this message translates to:
  /// **'Save Income'**
  String get btnSaveIncome;

  /// No description provided for @btnUpdateIncome.
  ///
  /// In en, this message translates to:
  /// **'Update Income'**
  String get btnUpdateIncome;

  /// No description provided for @snackIncomeSaved.
  ///
  /// In en, this message translates to:
  /// **'Income saved'**
  String get snackIncomeSaved;

  /// No description provided for @snackIncomeUpdated.
  ///
  /// In en, this message translates to:
  /// **'Income updated'**
  String get snackIncomeUpdated;

  /// No description provided for @snackIncomeDeleted.
  ///
  /// In en, this message translates to:
  /// **'Income deleted'**
  String get snackIncomeDeleted;

  /// No description provided for @deleteIncomeConfirmTitle.
  ///
  /// In en, this message translates to:
  /// **'Delete income?'**
  String get deleteIncomeConfirmTitle;

  /// No description provided for @deleteIncomeConfirmBody.
  ///
  /// In en, this message translates to:
  /// **'This income record will be removed from monthly revenue.'**
  String get deleteIncomeConfirmBody;

  /// No description provided for @homeExtraIncomeTag.
  ///
  /// In en, this message translates to:
  /// **'+{amount} extra'**
  String homeExtraIncomeTag(String amount);

  /// No description provided for @revenueBaseSectionTitle.
  ///
  /// In en, this message translates to:
  /// **'Base Monthly Revenue'**
  String get revenueBaseSectionTitle;

  /// No description provided for @revenueExtraIncomesSection.
  ///
  /// In en, this message translates to:
  /// **'Extra Income ({count})'**
  String revenueExtraIncomesSection(int count);

  /// No description provided for @revenueExtraIncomesEmpty.
  ///
  /// In en, this message translates to:
  /// **'No part-time or freelance income logged this month.'**
  String get revenueExtraIncomesEmpty;

  /// No description provided for @revenueTotalSummary.
  ///
  /// In en, this message translates to:
  /// **'Total Revenue: {total}'**
  String revenueTotalSummary(String total);

  /// No description provided for @txFilterTypeAll.
  ///
  /// In en, this message translates to:
  /// **'All'**
  String get txFilterTypeAll;

  /// No description provided for @txFilterTypeExpenses.
  ///
  /// In en, this message translates to:
  /// **'Expenses'**
  String get txFilterTypeExpenses;

  /// No description provided for @txFilterTypeIncomes.
  ///
  /// In en, this message translates to:
  /// **'Income'**
  String get txFilterTypeIncomes;

  /// No description provided for @incomeBadgeLabel.
  ///
  /// In en, this message translates to:
  /// **'Income'**
  String get incomeBadgeLabel;

  /// No description provided for @splitPayTypeLabel.
  ///
  /// In en, this message translates to:
  /// **'Payment Type'**
  String get splitPayTypeLabel;

  /// No description provided for @splitModeSharePay.
  ///
  /// In en, this message translates to:
  /// **'Share Pay'**
  String get splitModeSharePay;

  /// No description provided for @splitModeSelfPay.
  ///
  /// In en, this message translates to:
  /// **'Self Pay'**
  String get splitModeSelfPay;

  /// No description provided for @splitSelfPayHint.
  ///
  /// In en, this message translates to:
  /// **'Paid solely by you. Other members owe 0, while this still counts in group total.'**
  String get splitSelfPayHint;

  /// No description provided for @splitMethodEqual.
  ///
  /// In en, this message translates to:
  /// **'Split Equally'**
  String get splitMethodEqual;

  /// No description provided for @splitMethodCustom.
  ///
  /// In en, this message translates to:
  /// **'Custom Amounts'**
  String get splitMethodCustom;

  /// No description provided for @splitSelectMembersLabel.
  ///
  /// In en, this message translates to:
  /// **'Split Between Members'**
  String get splitSelectMembersLabel;

  /// No description provided for @splitEqualPerPerson.
  ///
  /// In en, this message translates to:
  /// **'{amount} / person · {count} of {total} members'**
  String splitEqualPerPerson(String amount, int count, int total);

  /// No description provided for @splitCustomHelper.
  ///
  /// In en, this message translates to:
  /// **'Enter each share in {currency} (Total: {total})'**
  String splitCustomHelper(String currency, String total);

  /// No description provided for @splitCustomSplitEvenly.
  ///
  /// In en, this message translates to:
  /// **'Split evenly'**
  String get splitCustomSplitEvenly;

  /// No description provided for @splitCustomMatched.
  ///
  /// In en, this message translates to:
  /// **'Matched ({total})'**
  String splitCustomMatched(String total);

  /// No description provided for @splitCustomRemaining.
  ///
  /// In en, this message translates to:
  /// **'Remaining to allocate: {amount}'**
  String splitCustomRemaining(String amount);

  /// No description provided for @splitCustomOver.
  ///
  /// In en, this message translates to:
  /// **'Over total by: {amount}'**
  String splitCustomOver(String amount);

  /// No description provided for @splitValidationSelectMember.
  ///
  /// In en, this message translates to:
  /// **'Select at least 1 member to share this expense'**
  String get splitValidationSelectMember;

  /// No description provided for @splitValidationMustMatchTotal.
  ///
  /// In en, this message translates to:
  /// **'Custom shares must equal the group total ({total})'**
  String splitValidationMustMatchTotal(String total);

  /// No description provided for @groupDetailSharedSpent.
  ///
  /// In en, this message translates to:
  /// **'Shared Pay'**
  String get groupDetailSharedSpent;

  /// No description provided for @groupDetailSelfSpent.
  ///
  /// In en, this message translates to:
  /// **'Self Pay'**
  String get groupDetailSelfSpent;

  /// No description provided for @groupDetailSuggestedSettlement.
  ///
  /// In en, this message translates to:
  /// **'Suggested Settlement'**
  String get groupDetailSuggestedSettlement;

  /// No description provided for @groupDetailTransferLine.
  ///
  /// In en, this message translates to:
  /// **'{from} pays {to}'**
  String groupDetailTransferLine(String from, String to);

  /// No description provided for @groupExpenseShareCountBadge.
  ///
  /// In en, this message translates to:
  /// **'Share · {count}'**
  String groupExpenseShareCountBadge(int count);

  /// No description provided for @groupExpensePaidBy.
  ///
  /// In en, this message translates to:
  /// **'Paid by {name}'**
  String groupExpensePaidBy(String name);

  /// No description provided for @txDetailPaymentTypeLabel.
  ///
  /// In en, this message translates to:
  /// **'Split Type'**
  String get txDetailPaymentTypeLabel;

  /// No description provided for @txDetailPaidByLabel.
  ///
  /// In en, this message translates to:
  /// **'Paid By'**
  String get txDetailPaidByLabel;

  /// No description provided for @txDetailSplitBreakdownTitle.
  ///
  /// In en, this message translates to:
  /// **'Member Split Breakdown'**
  String get txDetailSplitBreakdownTitle;

  /// No description provided for @txDetailSelfPaySummary.
  ///
  /// In en, this message translates to:
  /// **'Paid 100% by payer · 0 owed by other members'**
  String get txDetailSelfPaySummary;

  /// No description provided for @scanReceiptButton.
  ///
  /// In en, this message translates to:
  /// **'Scan Receipt'**
  String get scanReceiptButton;

  /// No description provided for @scanReceiptSheetTitle.
  ///
  /// In en, this message translates to:
  /// **'Scan Receipt'**
  String get scanReceiptSheetTitle;

  /// No description provided for @scanReceiptCamera.
  ///
  /// In en, this message translates to:
  /// **'Take Photo (Camera)'**
  String get scanReceiptCamera;

  /// No description provided for @scanReceiptGallery.
  ///
  /// In en, this message translates to:
  /// **'Choose from Gallery'**
  String get scanReceiptGallery;

  /// No description provided for @scanReceiptScanning.
  ///
  /// In en, this message translates to:
  /// **'Reading receipt...'**
  String get scanReceiptScanning;

  /// No description provided for @scanReceiptFilledSnack.
  ///
  /// In en, this message translates to:
  /// **'Receipt scanned — please verify the filled fields'**
  String get scanReceiptFilledSnack;

  /// No description provided for @scanReceiptNoMatchSnack.
  ///
  /// In en, this message translates to:
  /// **'Could not detect an amount. Please enter it manually.'**
  String get scanReceiptNoMatchSnack;

  /// No description provided for @scanReceiptFailedSnack.
  ///
  /// In en, this message translates to:
  /// **'Unable to scan receipt right now'**
  String get scanReceiptFailedSnack;

  /// No description provided for @scanReceiptCandidatesLabel.
  ///
  /// In en, this message translates to:
  /// **'Detected amounts (tap to switch)'**
  String get scanReceiptCandidatesLabel;

  /// No description provided for @groupSplitSettledBadge.
  ///
  /// In en, this message translates to:
  /// **'Settled'**
  String get groupSplitSettledBadge;

  /// No description provided for @groupSplitMarkSettled.
  ///
  /// In en, this message translates to:
  /// **'Mark Paid'**
  String get groupSplitMarkSettled;

  /// No description provided for @groupSplitMarkUnsettled.
  ///
  /// In en, this message translates to:
  /// **'Undo'**
  String get groupSplitMarkUnsettled;

  /// No description provided for @groupSplitSettledSnack.
  ///
  /// In en, this message translates to:
  /// **'Split settlement updated'**
  String get groupSplitSettledSnack;

  /// No description provided for @groupLeaveAction.
  ///
  /// In en, this message translates to:
  /// **'Leave Group'**
  String get groupLeaveAction;

  /// No description provided for @groupLeaveConfirmTitle.
  ///
  /// In en, this message translates to:
  /// **'Leave \"{name}\"?'**
  String groupLeaveConfirmTitle(String name);

  /// No description provided for @groupLeaveConfirmBody.
  ///
  /// In en, this message translates to:
  /// **'You will no longer see this shared group or its expenses. You can rejoin later using the invitation number.'**
  String get groupLeaveConfirmBody;

  /// No description provided for @groupLeftSnack.
  ///
  /// In en, this message translates to:
  /// **'Left group'**
  String get groupLeftSnack;

  /// No description provided for @groupRemoveMemberTooltip.
  ///
  /// In en, this message translates to:
  /// **'Remove {name}'**
  String groupRemoveMemberTooltip(String name);

  /// No description provided for @groupRemoveMemberConfirmTitle.
  ///
  /// In en, this message translates to:
  /// **'Remove {name}?'**
  String groupRemoveMemberConfirmTitle(String name);

  /// No description provided for @groupRemoveMemberConfirmBody.
  ///
  /// In en, this message translates to:
  /// **'Remove this member from the shared group? Existing expense history will remain intact.'**
  String get groupRemoveMemberConfirmBody;

  /// No description provided for @groupMemberRemovedSnack.
  ///
  /// In en, this message translates to:
  /// **'Member removed'**
  String get groupMemberRemovedSnack;

  /// No description provided for @groupFilterByPayer.
  ///
  /// In en, this message translates to:
  /// **'Paid By'**
  String get groupFilterByPayer;

  /// No description provided for @groupFilterSelectPayerTitle.
  ///
  /// In en, this message translates to:
  /// **'Filter by Payer'**
  String get groupFilterSelectPayerTitle;

  /// No description provided for @groupFilterSearchPayerHint.
  ///
  /// In en, this message translates to:
  /// **'Search member name...'**
  String get groupFilterSearchPayerHint;

  /// No description provided for @homeSixMonthTrendTitle.
  ///
  /// In en, this message translates to:
  /// **'6-Month Trend'**
  String get homeSixMonthTrendTitle;

  /// No description provided for @homeTrendRevenueLegend.
  ///
  /// In en, this message translates to:
  /// **'Revenue'**
  String get homeTrendRevenueLegend;

  /// No description provided for @homeTrendSpendingLegend.
  ///
  /// In en, this message translates to:
  /// **'Spending'**
  String get homeTrendSpendingLegend;

  /// No description provided for @homeTrendTapHint.
  ///
  /// In en, this message translates to:
  /// **'Tap a month to view'**
  String get homeTrendTapHint;

  /// No description provided for @exportCsvTooltip.
  ///
  /// In en, this message translates to:
  /// **'Export CSV'**
  String get exportCsvTooltip;

  /// No description provided for @exportCsvAction.
  ///
  /// In en, this message translates to:
  /// **'Export CSV'**
  String get exportCsvAction;

  /// No description provided for @exportCsvEmptySnack.
  ///
  /// In en, this message translates to:
  /// **'No records to export in this view'**
  String get exportCsvEmptySnack;

  /// No description provided for @exportCsvSuccessSnack.
  ///
  /// In en, this message translates to:
  /// **'CSV ready to share'**
  String get exportCsvSuccessSnack;

  /// No description provided for @exportCsvFailedSnack.
  ///
  /// In en, this message translates to:
  /// **'Unable to export CSV right now'**
  String get exportCsvFailedSnack;

  /// No description provided for @profileEditNameTooltip.
  ///
  /// In en, this message translates to:
  /// **'Edit display name'**
  String get profileEditNameTooltip;

  /// No description provided for @profileEditNameTitle.
  ///
  /// In en, this message translates to:
  /// **'Edit Display Name'**
  String get profileEditNameTitle;

  /// No description provided for @profileDisplayNameUpdatedSnack.
  ///
  /// In en, this message translates to:
  /// **'Display name updated'**
  String get profileDisplayNameUpdatedSnack;

  /// No description provided for @profileSecuritySection.
  ///
  /// In en, this message translates to:
  /// **'Account & Security'**
  String get profileSecuritySection;

  /// No description provided for @profileChangePassword.
  ///
  /// In en, this message translates to:
  /// **'Change Password'**
  String get profileChangePassword;

  /// No description provided for @profileChangePasswordSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Update your account sign-in password'**
  String get profileChangePasswordSubtitle;

  /// No description provided for @changePasswordTitle.
  ///
  /// In en, this message translates to:
  /// **'Change Password'**
  String get changePasswordTitle;

  /// No description provided for @changePasswordCurrentLabel.
  ///
  /// In en, this message translates to:
  /// **'Current Password'**
  String get changePasswordCurrentLabel;

  /// No description provided for @changePasswordNewLabel.
  ///
  /// In en, this message translates to:
  /// **'New Password'**
  String get changePasswordNewLabel;

  /// No description provided for @changePasswordConfirmLabel.
  ///
  /// In en, this message translates to:
  /// **'Confirm New Password'**
  String get changePasswordConfirmLabel;

  /// No description provided for @changePasswordMinLengthError.
  ///
  /// In en, this message translates to:
  /// **'Password must be at least 8 characters'**
  String get changePasswordMinLengthError;

  /// No description provided for @changePasswordMismatchError.
  ///
  /// In en, this message translates to:
  /// **'New passwords do not match'**
  String get changePasswordMismatchError;

  /// No description provided for @changePasswordSuccessSnack.
  ///
  /// In en, this message translates to:
  /// **'Password updated successfully'**
  String get changePasswordSuccessSnack;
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
