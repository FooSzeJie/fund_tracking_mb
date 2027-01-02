// ignore: unused_import
import 'package:intl/intl.dart' as intl;

import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for English (`en`).
class AppLocalizationsEn extends AppLocalizations {
  AppLocalizationsEn([String locale = 'en']) : super(locale);

  @override
  String get appTitle => 'Personal Finance';

  @override
  String get navHome => 'Home';

  @override
  String get navGroups => 'Groups';

  @override
  String get navActivity => 'Activity';

  @override
  String get navProfile => 'Profile';

  @override
  String get quickAddTooltip => 'Add Expense';

  @override
  String get commonClose => 'Close';

  @override
  String get commonCancel => 'Cancel';

  @override
  String get commonSave => 'Save';

  @override
  String get commonEdit => 'Edit';

  @override
  String get commonDelete => 'Delete';

  @override
  String get commonAdd => 'Add';

  @override
  String get commonReset => 'Reset';

  @override
  String get commonCurrency => 'Currency';

  @override
  String get commonAmount => 'Amount';

  @override
  String get commonCategory => 'Category';

  @override
  String get commonPaymentMethod => 'Payment Method';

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
  String get commonUntitledExpense => 'Untitled expense';

  @override
  String get commonSystemDefault => 'System Default';

  @override
  String get commonCustom => 'Custom';

  @override
  String get commonCopy => 'Copy';

  @override
  String get commonCopied => 'Copied to clipboard';

  @override
  String get catFoodBeverage => 'Food & Beverage';

  @override
  String get catItem => 'Item';

  @override
  String get catGame => 'Game';

  @override
  String get catNetworkFee => 'Network Fee';

  @override
  String get catTransport => 'Transport';

  @override
  String get catBills => 'Bills';

  @override
  String get catOther => 'Other';

  @override
  String get pmCash => 'Cash';

  @override
  String get pmTng => 'TNG';

  @override
  String get pmDebitCard => 'Debit Card';

  @override
  String get pmCreditCard => 'Credit Card';

  @override
  String get pmOther => 'Other';

  @override
  String homeGreeting(String name) {
    return 'Hi, $name';
  }

  @override
  String get homeSubtitle => 'Monthly Daily Spending Review';

  @override
  String get homePrevMonth => 'Previous month';

  @override
  String get homeNextMonth => 'Next month';

  @override
  String get homePickMonthTitle => 'Select Month';

  @override
  String get homePickMonthTooltip => 'Choose month and year';

  @override
  String get homeJumpToCurrentMonth => 'Current';

  @override
  String get homeBackToCurrentMonth => 'Back to Current Month';

  @override
  String get homeViewingPastMonth => 'Viewing past month';

  @override
  String get homeViewingFutureMonth => 'Viewing future month';

  @override
  String get homePrevPeriod => 'Previous period';

  @override
  String get homeNextPeriod => 'Next period';

  @override
  String get homePickDateTooltip => 'Select date or range';

  @override
  String get periodDay => 'Day';

  @override
  String get periodWeek => 'Week';

  @override
  String get periodMonth => 'Month';

  @override
  String get periodRange => 'Range';

  @override
  String get homeTotalSaved => 'Total Saved';

  @override
  String homeSavedRate(String rate) {
    return '$rate% saved';
  }

  @override
  String get homeMonthlyRevenue => 'Monthly Revenue';

  @override
  String get homeTotalSpending => 'Total Spending';

  @override
  String get homeDefaultBadge => 'Default';

  @override
  String get homeCustomBadge => 'Custom';

  @override
  String get homeDailyOnlyHint =>
      'Daily spending only · Travel groups are tracked separately';

  @override
  String get homeAllocationLabel => 'Revenue allocation';

  @override
  String homeAllocationSpent(String rate) {
    return '$rate% spent';
  }

  @override
  String get homeCategoryBreakdown => 'Spending by Category';

  @override
  String get homeTapCategoryHint => 'Tap a category for details';

  @override
  String homeCategoryItemCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count items',
      one: '1 item',
    );
    return '$_temp0';
  }

  @override
  String homeCategoryDetailSubtitle(String month, int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count expenses',
      one: '1 expense',
    );
    return '$month · $_temp0';
  }

  @override
  String get homeNoCategorySpendingTitle => 'No daily spending this month';

  @override
  String get homeNoCategorySpendingSubtitle =>
      'Tap + to record an everyday expense and see your category breakdown.';

  @override
  String get homeRecentDailyActivity => 'Recent Daily Activity';

  @override
  String get homeSeeAll => 'See all';

  @override
  String get homeAddExpense => 'Add Expense';

  @override
  String revenueEditMonthTitle(String month) {
    return 'Monthly Revenue ($month)';
  }

  @override
  String revenueAmountLabel(String currency) {
    return 'Revenue Amount ($currency)';
  }

  @override
  String get revenueNoteLabel => 'Note (optional)';

  @override
  String get revenueNoteHint => 'e.g., Includes year-end bonus';

  @override
  String revenueResetToDefault(String amount) {
    return 'Use Default ($amount)';
  }

  @override
  String get revenueUpdatedSnack => 'Monthly revenue updated';

  @override
  String get revenueRevertedSnack => 'Reverted to default monthly revenue';

  @override
  String get validationNonNegativeAmount => 'Enter an amount >= 0';

  @override
  String get txTitle => 'Daily Activity';

  @override
  String get txSearchHint =>
      'Search name, notes, categories, payment methods...';

  @override
  String get txFilterAll => 'All';

  @override
  String get txFilterByCategory => 'Category';

  @override
  String get txFilterByPaymentMethod => 'Payment';

  @override
  String get txEmptyTitle => 'No matching daily expenses';

  @override
  String get txEmptySubtitle =>
      'Try clearing your search or selecting a different filter.';

  @override
  String get txResetFilters => 'Reset filters';

  @override
  String get txDeletedSnack => 'Expense deleted';

  @override
  String get commonAllCategories => 'All Categories';

  @override
  String get commonAllPaymentMethods => 'All Methods';

  @override
  String get deleteExpenseConfirmTitle => 'Delete expense?';

  @override
  String get deleteExpenseConfirmBody =>
      'This spending record will be removed.';

  @override
  String get txDetailTitle => 'Expense Details';

  @override
  String get txDetailScopeLabel => 'Ledger Scope';

  @override
  String get txDetailDateLabel => 'Date';

  @override
  String get txDetailNoteLabel => 'Note';

  @override
  String get txDetailNoNote => 'No note added';

  @override
  String get txDetailLockedRateLabel => 'Locked Exchange Rate';

  @override
  String get txDetailGroupAmountLabel => 'Group Currency Amount';

  @override
  String get txDetailNotFoundTitle => 'Expense not found';

  @override
  String get txDetailNotFoundSubtitle =>
      'This expense record may have been deleted.';

  @override
  String get quickAddTitle => 'Add Expense';

  @override
  String get quickAddEditTitle => 'Edit Expense';

  @override
  String get scopeDailyUse => 'Daily Spending';

  @override
  String get scopeTravelGroup => 'Travel / Group';

  @override
  String get fieldTravelGroup => 'Travel / Event Group';

  @override
  String get validationAmountPositive => 'Enter an amount > 0';

  @override
  String get validationFxRatePositive => 'Enter a valid FX rate > 0';

  @override
  String get quickAddFxPreview => 'Home Currency Equivalent';

  @override
  String quickAddExchangeRateTo(String from, String to) {
    return 'Exchange Rate (1 $from → $to)';
  }

  @override
  String quickAddDateLabel(String date) {
    return 'Date: $date';
  }

  @override
  String get fieldExpenseTitleLabel => 'Expense Name';

  @override
  String get fieldExpenseTitleHint => 'e.g., Chicken rice, Grab ride, TNB bill';

  @override
  String get fieldNoteLabel => 'Note (optional)';

  @override
  String get fieldNoteHint => 'e.g., Extra details or receipt note';

  @override
  String get btnSaveExpense => 'Save Expense';

  @override
  String get btnUpdateExpense => 'Update Expense';

  @override
  String get snackSelectGroupFirst =>
      'Create or join a travel/event group first.';

  @override
  String get snackExpenseSaved => 'Expense saved';

  @override
  String get snackExpenseUpdated => 'Expense updated';

  @override
  String get groupsTitle => 'Travel & Event Groups';

  @override
  String get groupsSeparateNote =>
      'Strictly separate from Daily Spending & Monthly View';

  @override
  String get groupsNewButton => 'New';

  @override
  String get groupsJoinButton => 'Join';

  @override
  String get groupsConverterTooltip => 'Currency Converter';

  @override
  String get groupsCreateSheetTitle => 'New Travel / Event Group';

  @override
  String get groupsEditSheetTitle => 'Edit Travel / Event Group';

  @override
  String get fieldGroupName => 'Group Name';

  @override
  String get fieldGroupNameHint => 'e.g., Singapore Trip 2026';

  @override
  String get validationGroupName => 'Enter a group name';

  @override
  String get fieldDescriptionOptional => 'Description (optional)';

  @override
  String get fieldDescriptionHint => 'Flights, hotels, and dining';

  @override
  String get fieldStartingBudget => 'Starting Budget';

  @override
  String get groupsSetBudgetTitle => 'Set a starting budget';

  @override
  String get groupsSetBudgetOnSubtitle =>
      'Track remaining money and budget progress';

  @override
  String get groupsSetBudgetOffSubtitle =>
      'No budget limit — track total spending only';

  @override
  String get groupsNoBudgetBadge => 'No budget';

  @override
  String get groupsBudgetHintOptional => '0 for no budget';

  @override
  String get validationBudgetPositive => 'Enter budget > 0';

  @override
  String get btnCreateGroup => 'Create Group';

  @override
  String get btnUpdateGroup => 'Update Group';

  @override
  String get groupsCreatedSnack => 'Group created';

  @override
  String get groupsUpdatedSnack => 'Group updated';

  @override
  String get groupsDeletedSnack => 'Group deleted';

  @override
  String groupsMoreOptionsTooltip(String name) {
    return 'More options for $name';
  }

  @override
  String get groupsHideAction => 'Hide group';

  @override
  String get groupsShowAction => 'Show group';

  @override
  String deleteGroupConfirmTitle(String name) {
    return 'Delete \"$name\"?';
  }

  @override
  String deleteGroupConfirmBody(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count expenses',
      one: '1 expense',
      zero: '0 expenses',
    );
    return 'This will delete the group and its $_temp0. Daily spending and Monthly View are not affected.';
  }

  @override
  String get groupsEmptyTitle => 'No travel or event groups yet';

  @override
  String get groupsEmptySubtitle =>
      'Create a personal or shared group with a starting budget, or join with an invitation number.';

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
  String groupsHomeSpentLabel(String amount) {
    return 'Actual spent: $amount';
  }

  @override
  String get groupsSortLatestUpdated => 'Latest Updated';

  @override
  String get groupsSortLastTouched => 'Last Opened';

  @override
  String get groupsSortCustomOrder => 'Custom Order';

  @override
  String get groupsManageButton => 'Manage';

  @override
  String groupsManageWithHidden(int count) {
    return 'Manage ($count hidden)';
  }

  @override
  String get groupsManageSheetTitle => 'Sort & Visibility';

  @override
  String get groupsManageSheetSubtitle =>
      'Choose how groups are ordered, filter by type, or hide trips you do not want to view right now.';

  @override
  String get groupsFilterTypeLabel => 'Group Type';

  @override
  String get groupsShowHiddenTitle => 'Show hidden groups';

  @override
  String get groupsShowHiddenSubtitle =>
      'Preview hidden trips dimmed in the list';

  @override
  String get groupsSequenceVisibilityTitle => 'Sequence & Visibility';

  @override
  String get groupsSequenceVisibilityHint =>
      'Drag or use arrows for Custom Order · Toggle switch to show or hide';

  @override
  String get groupsHiddenBadge => 'Hidden';

  @override
  String get groupsVisibleLabel => 'Visible';

  @override
  String get groupsFilteredEmptyTitle => 'No matching groups shown';

  @override
  String get groupsFilteredEmptySubtitle =>
      'All groups are hidden or filtered out. Adjust visibility or show all groups to view them again.';

  @override
  String get groupsFilteredEmptyAction => 'Manage Visibility';

  @override
  String get groupsShowAllAction => 'Show All Groups';

  @override
  String groupsMoveUpTooltip(String name) {
    return 'Move $name up';
  }

  @override
  String groupsMoveDownTooltip(String name) {
    return 'Move $name down';
  }

  @override
  String groupsVisibilityToggleLabel(String name) {
    return 'Show $name';
  }

  @override
  String get joinGroupTitle => 'Join Shared Group';

  @override
  String get joinGroupSubtitle =>
      'Enter the 6-digit invitation number shared by the group owner.';

  @override
  String get joinGroupCodeLabel => 'Invitation Number';

  @override
  String get joinGroupCodeHint => 'e.g., 739204';

  @override
  String get joinGroupCodeInvalid => 'Enter a valid invitation number';

  @override
  String get joinGroupAction => 'Join Group';

  @override
  String get joinGroupSuccess => 'Joined shared group';

  @override
  String get joinGroupAlreadyMember =>
      'You are already a member of this group.';

  @override
  String get joinGroupNotFound =>
      'No shared group found for that invitation number.';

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
  String get groupDetailOverBudgetPill => 'Over budget';

  @override
  String get groupDetailStartingMoney => 'Starting Budget';

  @override
  String get groupDetailTotalSpent => 'Total Spent';

  @override
  String groupDetailHomeCurrencySummary(String currency) {
    return 'Home Currency ($currency)';
  }

  @override
  String get groupDetailInviteNumber => 'Invitation Number';

  @override
  String get groupDetailInviteHint => 'Share this number so others can join';

  @override
  String get groupDetailRegenerateCode => 'New Code';

  @override
  String get groupDetailCodeRegenerated => 'Invitation number regenerated';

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
      'Tap \"Add Expense\" to record your first travel cost.';

  @override
  String get converterTitle => 'Travel Currency Converter';

  @override
  String get converterSubtitle =>
      'Quickly check how much foreign spending costs in your home currency.';

  @override
  String get converterFrom => 'From';

  @override
  String get converterTo => 'To';

  @override
  String get converterSwapTooltip => 'Swap currencies';

  @override
  String converterRateLabel(String from, String to) {
    return 'Rate (1 $from → $to)';
  }

  @override
  String get converterResultLabel => 'Converted Amount';

  @override
  String get categoriesTitle => 'Spending Categories';

  @override
  String get categoriesNewButton => 'New';

  @override
  String get categoriesCreateTitle => 'New Category';

  @override
  String get categoriesEditTitle => 'Edit Category';

  @override
  String get categoriesNameLabel => 'Category Name';

  @override
  String get categoriesNameHint => 'e.g., Pet Supplies';

  @override
  String get categoriesNameRequired => 'Enter a category name';

  @override
  String get categoriesIconLabel => 'Icon';

  @override
  String get categoriesColorLabel => 'Color';

  @override
  String get categoriesSystemSection => 'System Defaults';

  @override
  String get categoriesCustomSection => 'Your Custom Categories';

  @override
  String get categoriesCustomEmpty =>
      'No custom categories yet. Tap + New to add your own.';

  @override
  String get categoriesSavedSnack => 'Category saved';

  @override
  String get categoriesDeletedSnack =>
      'Category deleted (existing expenses moved to Other)';

  @override
  String get paymentMethodsTitle => 'Payment Methods';

  @override
  String get paymentMethodsSubtitle =>
      'Selection tags only · No wallet balances or transfers';

  @override
  String get paymentMethodsNewButton => 'New';

  @override
  String get paymentMethodsCreateTitle => 'New Payment Method';

  @override
  String get paymentMethodsEditTitle => 'Edit Payment Method';

  @override
  String get paymentMethodsNameLabel => 'Method Name';

  @override
  String get paymentMethodsNameHint => 'e.g., GrabPay or Maybank QR';

  @override
  String get paymentMethodsNameRequired => 'Enter a payment method name';

  @override
  String get paymentMethodsSystemSection => 'System Defaults';

  @override
  String get paymentMethodsCustomSection => 'Your Custom Methods';

  @override
  String get paymentMethodsCustomEmpty =>
      'No custom payment methods yet. Tap + New to add your own.';

  @override
  String get paymentMethodsSavedSnack => 'Payment method saved';

  @override
  String get paymentMethodsDeletedSnack =>
      'Payment method deleted (existing expenses moved to Other)';

  @override
  String get profileManagementSection => 'Finance Setup';

  @override
  String get profileDefaultRevenue => 'Default Monthly Revenue';

  @override
  String get profileDefaultRevenueSubtitle =>
      'Used automatically when a month has no custom revenue';

  @override
  String get profileEditDefaultRevenueTitle => 'Default Monthly Revenue';

  @override
  String get profileDefaultRevenueSaved => 'Default monthly revenue updated';

  @override
  String profileCategoriesSubtitle(int count) {
    return '$count categories (defaults + custom)';
  }

  @override
  String profilePaymentMethodsSubtitle(int count) {
    return '$count methods · Selection only';
  }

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
  String get settingsAppSection => 'App';

  @override
  String get settingsCheckUpdates => 'Check for Updates';

  @override
  String settingsCurrentVersion(String version, int build) {
    return 'Version $version ($build)';
  }

  @override
  String get settingsCheckingUpdates => 'Checking for updates...';

  @override
  String settingsUpToDate(String version) {
    return 'Latest version · v$version';
  }

  @override
  String settingsUpToDateSnack(String version) {
    return 'You are already on the latest version (v$version).';
  }

  @override
  String get settingsLatestBadge => 'Latest';

  @override
  String get settingsCheckAction => 'Check';

  @override
  String settingsUpdateAvailableSubtitle(String version) {
    return 'Version $version is available';
  }

  @override
  String get settingsUpdateAction => 'Update';

  @override
  String get settingsDownloadAndInstall => 'Download & Install';

  @override
  String settingsDownloadingUpdate(String version, int percent) {
    return 'Downloading v$version · $percent%';
  }

  @override
  String settingsDownloadingIndeterminate(String version) {
    return 'Downloading v$version...';
  }

  @override
  String settingsReadyToInstallSubtitle(String version) {
    return 'v$version downloaded · Tap to install';
  }

  @override
  String get settingsInstallAction => 'Install';

  @override
  String get settingsInstallPermissionSubtitle =>
      'Allow installing updates in Settings, then tap Install';

  @override
  String get settingsInstallPermissionSnack =>
      'Enable \"Allow from this source\" in Settings, then return and tap Install.';

  @override
  String get settingsDownloadFailedSubtitle => 'Download failed · Tap to retry';

  @override
  String get settingsInstallFailedSubtitle =>
      'Unable to open installer · Tap to retry';

  @override
  String get settingsUpdateFailedSubtitle =>
      'Unable to check right now · Tap to retry';

  @override
  String get settingsRetryAction => 'Retry';

  @override
  String get settingsUpdateDialogTitle => 'Update Available';

  @override
  String settingsUpdateDialogBody(String latest, String current) {
    return 'A newer version (v$latest) is available. You are currently using v$current.';
  }

  @override
  String settingsUpdateApkSize(String size) {
    return 'Download size: $size';
  }

  @override
  String get settingsUpdateLater => 'Later';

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
  String get btnForgotPassword => 'Forgot password?';

  @override
  String get forgotPasswordTitle => 'Reset password';

  @override
  String get forgotPasswordSubtitle =>
      'Enter your account email and we will send a 6-digit verification code.';

  @override
  String get resetPasswordTitle => 'Verify and set new password';

  @override
  String get resetPasswordSubtitle =>
      'Enter the 6-digit code sent to your email and choose a new password.';

  @override
  String get btnSendResetCode => 'Send Verification Code';

  @override
  String forgotPasswordCodeSentBanner(String email, int minutes) {
    return 'Verification code sent to $email. Valid for $minutes minutes.';
  }

  @override
  String get forgotPasswordCodeSentSnack =>
      'If an account exists for that email, a 6-digit verification code has been sent.';

  @override
  String get btnChangeEmail => 'Change email';

  @override
  String get fieldVerificationCode => '6-Digit Verification Code';

  @override
  String get validationVerificationCode =>
      'Enter the 6-digit verification code';

  @override
  String get fieldNewPassword => 'New Password';

  @override
  String get fieldConfirmPassword => 'Confirm New Password';

  @override
  String get validationPasswordsDoNotMatch => 'Passwords do not match';

  @override
  String get btnResetPassword => 'Reset Password';

  @override
  String get btnResendCode => 'Resend code';

  @override
  String btnResendCodeIn(int seconds) {
    return 'Resend code in ${seconds}s';
  }

  @override
  String get btnBackToSignIn => 'Back to Sign In';

  @override
  String get resetPasswordSuccessSnack =>
      'Password updated. Sign in with your new password.';

  @override
  String get forgotPasswordFailedFallback =>
      'Unable to send verification code. Please try again.';

  @override
  String get resetPasswordFailedFallback =>
      'Unable to reset password. Please try again.';

  @override
  String get loginNewHere => 'New here?';

  @override
  String get btnCreateAccountLink => 'Create account';

  @override
  String get registerTitle => 'Create your account';

  @override
  String get registerSubtitle =>
      'Set your home currency and monthly revenue to start tracking.';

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

  @override
  String get showPasswordTooltip => 'Show password';

  @override
  String get hidePasswordTooltip => 'Hide password';

  @override
  String get clearSearchTooltip => 'Clear search';

  @override
  String get pickerSelectCategory => 'Select Category';

  @override
  String get pickerSearchCategoriesHint => 'Search categories...';

  @override
  String get pickerSelectPaymentMethod => 'Select Payment Method';

  @override
  String get pickerSearchPaymentMethodsHint => 'Search payment methods...';

  @override
  String get pickerSelectCurrency => 'Select Currency';

  @override
  String get pickerSearchCurrenciesHint => 'Search currency code or name...';

  @override
  String get pickerNoMatches => 'No matching options found';

  @override
  String get pickerApply => 'Apply';

  @override
  String pickerApplyCount(int count) {
    return 'Apply ($count)';
  }

  @override
  String get pickerClearAll => 'All (Clear)';

  @override
  String txFilterCategoriesCount(int count) {
    return '$count Categories';
  }

  @override
  String txFilterPaymentMethodsCount(int count) {
    return '$count Payments';
  }

  @override
  String listShowingCount(int shown, int total) {
    return 'Showing $shown of $total';
  }

  @override
  String listLoadMore(int count) {
    return 'Load more (+$count)';
  }

  @override
  String get fieldGroupHomeCurrency => 'Home / Compare Currency';

  @override
  String get groupDetailSearchHint =>
      'Search group notes, categories, payments...';

  @override
  String get groupDetailFilteredEmptyTitle => 'No matching group expenses';

  @override
  String get groupDetailFilteredEmptySubtitle =>
      'Try a different date range, category, or payment filter.';

  @override
  String get registerEmailExistsError =>
      'An account with this email already exists. Try signing in instead.';

  @override
  String get loginFailedFallback =>
      'Sign in failed. Please check your email and password.';

  @override
  String get registerFailedFallback => 'Registration failed. Please try again.';

  @override
  String get profileSpendingWarning => 'Spending Warning Alert';

  @override
  String get spendingWarningOff => 'Off';

  @override
  String spendingWarningPercentSummary(String percent) {
    return 'Alert above $percent% of monthly revenue';
  }

  @override
  String spendingWarningAmountSummary(String amount) {
    return 'Alert above $amount';
  }

  @override
  String get spendingWarningSheetTitle => 'Monthly Spending Warning';

  @override
  String get spendingWarningSheetSubtitle =>
      'Turn the Home progress bar red when daily spending exceeds your chosen limit.';

  @override
  String get spendingWarningModeOff => 'Off';

  @override
  String get spendingWarningModePercent => '% of Revenue';

  @override
  String get spendingWarningModeAmount => 'Fixed Amount';

  @override
  String get spendingWarningPercentLabel => 'Warning Percentage (%)';

  @override
  String spendingWarningAmountLabel(String currency) {
    return 'Warning Amount ($currency)';
  }

  @override
  String get validationPercentRange => 'Enter a percentage between 1 and 100';

  @override
  String get spendingWarningSavedSnack => 'Spending warning alert updated';

  @override
  String homeWarningBadgePercent(String percent) {
    return 'Warning · >$percent%';
  }

  @override
  String homeWarningBadgeAmount(String amount) {
    return 'Warning · >$amount';
  }

  @override
  String get fixedExpensesTitle => 'Fixed Monthly Spending';

  @override
  String profileFixedExpensesSubtitle(int count) {
    return '$count active monthly items';
  }

  @override
  String get fixedExpensesSummaryLabel => 'Active Monthly Fixed Total';

  @override
  String get fixedExpensesAddTitle => 'Add Fixed Spending';

  @override
  String get fixedExpensesEditTitle => 'Edit Fixed Spending';

  @override
  String get fixedExpensesPresetsLabel => 'Quick Presets (optional)';

  @override
  String get fixedPresetRent => 'Rent';

  @override
  String get fixedPresetMobile => 'Mobile Fee';

  @override
  String get fixedPresetElectric => 'Electric Bill';

  @override
  String get fixedPresetWater => 'Water Bill';

  @override
  String get fixedPresetInternet => 'Internet';

  @override
  String get fixedPresetInstallment => 'Installment';

  @override
  String get fixedExpensesDayOfMonth => 'Billing Day (1-31)';

  @override
  String fixedExpensesDayBadge(int day) {
    return 'Day $day monthly';
  }

  @override
  String get fixedExpensesActiveToggle => 'Auto-add every month';

  @override
  String get fixedExpensesPausedBadge => 'Paused';

  @override
  String get fixedExpensesEmptyTitle => 'No fixed monthly spending yet';

  @override
  String get fixedExpensesEmptySubtitle =>
      'Add recurring bills like rent, mobile, electric, water, or installments to auto-record every month.';

  @override
  String get fixedExpensesCreatedSnack =>
      'Fixed spending added and applied to this month';

  @override
  String get fixedExpensesUpdatedSnack => 'Fixed spending updated';

  @override
  String get fixedExpensesDeletedSnack =>
      'Fixed spending removed (past records kept)';

  @override
  String fixedExpensesDeleteTitle(String title) {
    return 'Delete \"$title\"?';
  }

  @override
  String get fixedExpensesDeleteBody =>
      'This stops future monthly auto-entries. Expenses already recorded in past months will stay intact.';

  @override
  String get validationDayOfMonth => 'Enter a day between 1 and 31';

  @override
  String get quickAddTypeExpense => 'Expense';

  @override
  String get quickAddTypeIncome => 'Income';

  @override
  String get incomeAddTitle => 'Add Income';

  @override
  String get incomeEditTitle => 'Edit Income';

  @override
  String get incomeTitleLabel => 'Income Name';

  @override
  String get incomeTitleHint => 'e.g., Freelance design, Weekend part-time';

  @override
  String get incomeSourceLabel => 'Source (optional)';

  @override
  String get incomePresetPartTime => 'Part-time';

  @override
  String get incomePresetFreelance => 'Freelance';

  @override
  String get incomePresetBonus => 'Bonus';

  @override
  String get incomePresetAllowance => 'Allowance';

  @override
  String get incomePresetInvestment => 'Investment';

  @override
  String get incomePresetOther => 'Other';

  @override
  String get btnSaveIncome => 'Save Income';

  @override
  String get btnUpdateIncome => 'Update Income';

  @override
  String get snackIncomeSaved => 'Income saved';

  @override
  String get snackIncomeUpdated => 'Income updated';

  @override
  String get snackIncomeDeleted => 'Income deleted';

  @override
  String get deleteIncomeConfirmTitle => 'Delete income?';

  @override
  String get deleteIncomeConfirmBody =>
      'This income record will be removed from monthly revenue.';

  @override
  String homeExtraIncomeTag(String amount) {
    return '+$amount extra';
  }

  @override
  String get revenueBaseSectionTitle => 'Base Monthly Revenue';

  @override
  String revenueExtraIncomesSection(int count) {
    return 'Extra Income ($count)';
  }

  @override
  String get revenueExtraIncomesEmpty =>
      'No part-time or freelance income logged this month.';

  @override
  String revenueTotalSummary(String total) {
    return 'Total Revenue: $total';
  }

  @override
  String get txFilterTypeAll => 'All';

  @override
  String get txFilterTypeExpenses => 'Expenses';

  @override
  String get txFilterTypeIncomes => 'Income';

  @override
  String get incomeBadgeLabel => 'Income';

  @override
  String get splitPayTypeLabel => 'Payment Type';

  @override
  String get splitModeSharePay => 'Share Pay';

  @override
  String get splitModeSelfPay => 'Self Pay';

  @override
  String get splitSelfPayHint =>
      'Paid solely by you. Other members owe 0, while this still counts in group total.';

  @override
  String get splitMethodEqual => 'Split Equally';

  @override
  String get splitMethodCustom => 'Custom Amounts';

  @override
  String get splitSelectMembersLabel => 'Split Between Members';

  @override
  String splitEqualPerPerson(String amount, int count, int total) {
    return '$amount / person · $count of $total members';
  }

  @override
  String splitCustomHelper(String currency, String total) {
    return 'Enter each share in $currency (Total: $total)';
  }

  @override
  String get splitCustomSplitEvenly => 'Split evenly';

  @override
  String splitCustomMatched(String total) {
    return 'Matched ($total)';
  }

  @override
  String splitCustomRemaining(String amount) {
    return 'Remaining to allocate: $amount';
  }

  @override
  String splitCustomOver(String amount) {
    return 'Over total by: $amount';
  }

  @override
  String get splitValidationSelectMember =>
      'Select at least 1 member to share this expense';

  @override
  String splitValidationMustMatchTotal(String total) {
    return 'Custom shares must equal the group total ($total)';
  }

  @override
  String get groupDetailSharedSpent => 'Shared Pay';

  @override
  String get groupDetailSelfSpent => 'Self Pay';

  @override
  String get groupDetailSuggestedSettlement => 'Suggested Settlement';

  @override
  String groupDetailTransferLine(String from, String to) {
    return '$from pays $to';
  }

  @override
  String groupExpenseShareCountBadge(int count) {
    return 'Share · $count';
  }

  @override
  String groupExpensePaidBy(String name) {
    return 'Paid by $name';
  }

  @override
  String get txDetailPaymentTypeLabel => 'Split Type';

  @override
  String get txDetailPaidByLabel => 'Paid By';

  @override
  String get txDetailSplitBreakdownTitle => 'Member Split Breakdown';

  @override
  String get txDetailSelfPaySummary =>
      'Paid 100% by payer · 0 owed by other members';

  @override
  String get scanReceiptButton => 'Scan Receipt';

  @override
  String get scanReceiptSheetTitle => 'Scan Receipt';

  @override
  String get scanReceiptCamera => 'Take Photo (Camera)';

  @override
  String get scanReceiptGallery => 'Choose from Gallery';

  @override
  String get scanReceiptScanning => 'Reading receipt...';

  @override
  String get scanReceiptFilledSnack =>
      'Receipt scanned — please verify the filled fields';

  @override
  String get scanReceiptNoMatchSnack =>
      'Could not detect an amount. Please enter it manually.';

  @override
  String get scanReceiptFailedSnack => 'Unable to scan receipt right now';

  @override
  String get scanReceiptCandidatesLabel => 'Detected amounts (tap to switch)';

  @override
  String get groupSplitSettledBadge => 'Settled';

  @override
  String get groupSplitMarkSettled => 'Mark Paid';

  @override
  String get groupSplitMarkUnsettled => 'Undo';

  @override
  String get groupSplitSettledSnack => 'Split settlement updated';

  @override
  String get groupLeaveAction => 'Leave Group';

  @override
  String groupLeaveConfirmTitle(String name) {
    return 'Leave \"$name\"?';
  }

  @override
  String get groupLeaveConfirmBody =>
      'You will no longer see this shared group or its expenses. You can rejoin later using the invitation number.';

  @override
  String get groupLeftSnack => 'Left group';

  @override
  String groupRemoveMemberTooltip(String name) {
    return 'Remove $name';
  }

  @override
  String groupRemoveMemberConfirmTitle(String name) {
    return 'Remove $name?';
  }

  @override
  String get groupRemoveMemberConfirmBody =>
      'Remove this member from the shared group? Existing expense history will remain intact.';

  @override
  String get groupMemberRemovedSnack => 'Member removed';

  @override
  String get groupFilterByPayer => 'Paid By';

  @override
  String get groupFilterSelectPayerTitle => 'Filter by Payer';

  @override
  String get groupFilterSearchPayerHint => 'Search member name...';

  @override
  String get homeSixMonthTrendTitle => '6-Month Trend';

  @override
  String get homeTrendRevenueLegend => 'Revenue';

  @override
  String get homeTrendSpendingLegend => 'Spending';

  @override
  String get homeTrendTapHint => 'Tap a month to view';

  @override
  String get exportCsvTooltip => 'Export CSV';

  @override
  String get exportCsvAction => 'Export CSV';

  @override
  String get exportCsvEmptySnack => 'No records to export in this view';

  @override
  String get exportCsvSuccessSnack => 'CSV ready to share';

  @override
  String get exportCsvFailedSnack => 'Unable to export CSV right now';

  @override
  String get profileEditNameTooltip => 'Edit display name';

  @override
  String get profileEditNameTitle => 'Edit Display Name';

  @override
  String get profileDisplayNameUpdatedSnack => 'Display name updated';

  @override
  String get profileSecuritySection => 'Account & Security';

  @override
  String get profileChangePassword => 'Change Password';

  @override
  String get profileChangePasswordSubtitle =>
      'Update your account sign-in password';

  @override
  String get changePasswordTitle => 'Change Password';

  @override
  String get changePasswordCurrentLabel => 'Current Password';

  @override
  String get changePasswordNewLabel => 'New Password';

  @override
  String get changePasswordConfirmLabel => 'Confirm New Password';

  @override
  String get changePasswordMinLengthError =>
      'Password must be at least 8 characters';

  @override
  String get changePasswordMismatchError => 'New passwords do not match';

  @override
  String get changePasswordSuccessSnack => 'Password updated successfully';
}
