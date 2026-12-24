// ignore: unused_import
import 'package:intl/intl.dart' as intl;

import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for English (`en`).
class AppLocalizationsEn extends AppLocalizations {
  AppLocalizationsEn([String locale = 'en']) : super(locale);

  @override
  String get appTitle => 'Personal Finance Tracking';

  @override
  String get navHome => 'Home';

  @override
  String get navActivity => 'Activity';

  @override
  String get navGroups => 'Groups';

  @override
  String get navProfile => 'Profile';

  @override
  String get quickAddTooltip => 'Quick Add Transaction';

  @override
  String get commonClose => 'Close';

  @override
  String get commonCurrency => 'Currency';

  @override
  String get commonAmount => 'Amount';

  @override
  String get commonGeneral => 'General';

  @override
  String get commonCategory => 'Category';

  @override
  String get commonGroup => 'Group';

  @override
  String get commonPersonal => 'Personal';

  @override
  String get commonShared => 'Shared';

  @override
  String get commonToday => 'Today';

  @override
  String get commonYesterday => 'Yesterday';

  @override
  String get commonUntitledTransaction => 'Untitled transaction';

  @override
  String get catFood => 'Food & Dining';

  @override
  String get catTransport => 'Transport';

  @override
  String get catShopping => 'Shopping';

  @override
  String get catBills => 'Bills & Utilities';

  @override
  String get catTravel => 'Travel & Stay';

  @override
  String get catSalary => 'Salary';

  @override
  String get catFreelance => 'Freelance';

  @override
  String homeGreeting(String name) {
    return 'Hi, $name';
  }

  @override
  String get homeSubtitle => 'Personal Finance Overview';

  @override
  String get homeActiveGroupsSection => 'Active Travel & Event Groups';

  @override
  String get homeAllGroups => 'All groups';

  @override
  String get homeNoGroupsTitle => 'No travel or event groups yet';

  @override
  String get homeNoGroupsSubtitle =>
      'Create a group to set a budget and track live remaining money.';

  @override
  String get homeGoToGroups => 'Go to Groups';

  @override
  String get homeOverBudget => 'Over budget';

  @override
  String get homeRemaining => 'Remaining';

  @override
  String homeOfBudget(String amount) {
    return 'of $amount';
  }

  @override
  String get homeRecentActivity => 'Recent Activity';

  @override
  String get homeSeeAll => 'See all';

  @override
  String get homeNoTxTitle => 'No transactions yet';

  @override
  String get homeNoTxSubtitle =>
      'Tap + to record your first daily expense or revenue.';

  @override
  String get homeAddTransaction => 'Add Transaction';

  @override
  String get homePrevMonth => 'Previous month';

  @override
  String get homeNextMonth => 'Next month';

  @override
  String get homeNetSavings => 'Net Savings';

  @override
  String homeSavedRate(String rate) {
    return '$rate% saved';
  }

  @override
  String get homeRevenue => 'Revenue';

  @override
  String get homeSpending => 'Spending';

  @override
  String get homeIncludeGroupSpending => 'Include Travel / Group spending';

  @override
  String get txTitle => 'Transactions';

  @override
  String get txSearchHint => 'Search notes, categories, groups, currency...';

  @override
  String get txFilterAll => 'All';

  @override
  String get txFilterDaily => 'Daily';

  @override
  String get txFilterGroup => 'Travel / Group';

  @override
  String get txFilterIncome => 'Income';

  @override
  String get txEmptyTitle => 'No matching transactions';

  @override
  String get txEmptySubtitle =>
      'Try clearing your search or selecting a different filter.';

  @override
  String get txResetFilters => 'Reset filters';

  @override
  String get quickAddTitle => 'New Entry';

  @override
  String get txTypeExpense => 'Expense';

  @override
  String get txTypeIncome => 'Income';

  @override
  String get scopeDailyUse => 'Daily Use';

  @override
  String get scopeTravelGroup => 'Travel / Group';

  @override
  String get fieldTravelGroup => 'Travel / Event Group';

  @override
  String get validationAmountPositive => 'Enter an amount > 0';

  @override
  String get validationFxRatePositive => 'Enter a valid FX rate > 0';

  @override
  String get quickAddFxPreview => 'Locked FX Rate Preview';

  @override
  String quickAddExchangeRateTo(String currency) {
    return 'Exchange Rate → $currency';
  }

  @override
  String quickAddDateLabel(String date) {
    return 'Date: $date';
  }

  @override
  String get fieldNoteLabel => 'Note / Description';

  @override
  String get fieldNoteHint => 'e.g., Dinner at Shibuya or Monthly salary';

  @override
  String get btnSaveTransaction => 'Save Transaction';

  @override
  String get snackSelectGroupFirst =>
      'Create or select a travel/event group first.';

  @override
  String get snackTransactionSaved => 'Transaction saved';

  @override
  String get groupsTitle => 'Travel & Event Groups';

  @override
  String get groupsNewButton => 'New Group';

  @override
  String get groupsCreateSheetTitle => 'New Travel / Event Group';

  @override
  String get fieldGroupName => 'Group Name';

  @override
  String get fieldGroupNameHint => 'e.g., Korea Autumn Trip';

  @override
  String get validationGroupName => 'Enter a group name';

  @override
  String get fieldDescriptionOptional => 'Description (optional)';

  @override
  String get fieldDescriptionHint => 'Flights, hotels, and dining';

  @override
  String get fieldStartingBudget => 'Starting Money (Budget)';

  @override
  String get validationBudgetPositive => 'Enter budget > 0';

  @override
  String get groupsIncludeMonthlyTitle => 'Include in Monthly Review';

  @override
  String get groupsIncludeMonthlySubtitle =>
      'Count group expenses toward monthly total spending';

  @override
  String get btnCreateGroup => 'Create Group';

  @override
  String get groupsEmptyTitle => 'No groups yet';

  @override
  String get groupsEmptySubtitle =>
      'Key in a starting budget for a trip or event to track live remaining money.';

  @override
  String groupsSharedCount(int count) {
    return 'Shared · $count';
  }

  @override
  String get groupsOverBudgetTitle => 'Over Budget';

  @override
  String get groupsRemainingMoney => 'Remaining Money';

  @override
  String groupsPercentUsed(int percent) {
    return '$percent% used';
  }

  @override
  String get groupDetailNotFoundTitle => 'Group not found';

  @override
  String get groupDetailNotFoundSubtitle =>
      'This travel or event group may have been removed.';

  @override
  String get groupDetailAddExpense => 'Add Expense';

  @override
  String get groupDetailOverBudgetBy => 'Over Budget By';

  @override
  String get groupDetailStartingMoney => 'Starting Money';

  @override
  String get groupDetailTotalSpent => 'Total Spent';

  @override
  String get groupDetailSplitSummary => 'Shared Split Summary';

  @override
  String groupDetailMemberPaidShare(String paid, String share) {
    return 'Paid $paid · Share $share';
  }

  @override
  String get groupDetailGetsBack => 'Gets back';

  @override
  String get groupDetailOwes => 'Owes';

  @override
  String groupDetailExpensesCount(int count) {
    return 'Group Expenses ($count)';
  }

  @override
  String get groupDetailNoExpensesTitle => 'No expenses in this group yet';

  @override
  String get groupDetailNoExpensesSubtitle =>
      'Tap \"Add Expense\" to record your first cost.';

  @override
  String get settingsMonthlyBudgets => 'Monthly Category Budgets';

  @override
  String get settingsPreferences => 'Preferences';

  @override
  String get settingsBaseCurrency => 'Home / Base Currency';

  @override
  String get settingsLanguage => 'Language';

  @override
  String get languageEnglish => 'English';

  @override
  String get languageChinese => '中文';

  @override
  String get settingsAppearance => 'Appearance';

  @override
  String get themeSystem => 'System';

  @override
  String get themeLight => 'Light';

  @override
  String get themeDark => 'Dark';

  @override
  String get btnSignOut => 'Sign Out';

  @override
  String get loginWelcomeBack => 'Welcome back';

  @override
  String get loginSubtitle =>
      'Track everyday spending, monthly savings, and travel groups.';

  @override
  String get fieldEmail => 'Email';

  @override
  String get validationValidEmail => 'Enter a valid email address';

  @override
  String get fieldPassword => 'Password';

  @override
  String get validationPasswordMin => 'Password must be at least 6 characters';

  @override
  String get btnSignIn => 'Sign In';

  @override
  String get loginNewHere => 'New here?';

  @override
  String get btnCreateAccountLink => 'Create account';

  @override
  String get registerTitle => 'Create your account';

  @override
  String get registerSubtitle =>
      'Set your home currency to start tracking multi-currency finances.';

  @override
  String get fieldFullName => 'Full Name';

  @override
  String get validationEnterYourName => 'Enter your name';

  @override
  String get validationUseMinChars => 'Use at least 6 characters';

  @override
  String get btnCreateAccount => 'Create Account';

  @override
  String get registerHaveAccount => 'Already have an account?';

  @override
  String get btnSignInLink => 'Sign in';
}
