import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../network/api_client.dart';
import '../network/finance_api_service.dart';
import '../storage/auth_session_storage.dart';
import '../utils/currency_formatter.dart';
import '../utils/icon_color_mapper.dart';

/// Strictly separates everyday spending (feeds Monthly View) from Travel/Event Groups.
enum ExpenseScope { daily, group }

/// Controls how a shared-group expense participates in member splits.
enum ExpenseSplitMode { shared, self }

ExpenseSplitMode expenseSplitModeFromApi(String raw) {
  return raw.trim().toUpperCase() == 'SELF'
      ? ExpenseSplitMode.self
      : ExpenseSplitMode.shared;
}

String expenseSplitModeToApi(ExpenseSplitMode mode) {
  return mode == ExpenseSplitMode.self ? 'SELF' : 'SHARED';
}

enum GroupMode { personal, shared }

enum GroupSortMode { latestUpdated, lastTouched, customOrder }

enum GroupModeFilter { all, personal, shared }

enum JoinGroupResult { joined, alreadyMember, notFound }

enum SpendingWarningMode { none, percent, amount }

SpendingWarningMode spendingWarningModeFromApi(String raw) {
  switch (raw.trim().toUpperCase()) {
    case 'PERCENT':
      return SpendingWarningMode.percent;
    case 'AMOUNT':
      return SpendingWarningMode.amount;
    default:
      return SpendingWarningMode.none;
  }
}

String spendingWarningModeToApi(SpendingWarningMode mode) {
  switch (mode) {
    case SpendingWarningMode.percent:
      return 'PERCENT';
    case SpendingWarningMode.amount:
      return 'AMOUNT';
    case SpendingWarningMode.none:
      return 'NONE';
  }
}

class IncomeItem {
  const IncomeItem({
    required this.id,
    required this.title,
    required this.source,
    required this.amount,
    required this.currency,
    required this.exchangeRate,
    required this.baseAmount,
    required this.date,
    this.note = '',
  });

  final String id;
  final String title;
  final String source;
  final double amount;
  final String currency;
  final double exchangeRate;
  final double baseAmount;
  final DateTime date;
  final String note;

  factory IncomeItem.fromDto(IncomeDto dto) {
    return IncomeItem(
      id: dto.id,
      title: dto.title,
      source: dto.source,
      amount: dto.amount,
      currency: dto.currency,
      exchangeRate: dto.exchangeRate,
      baseAmount: dto.baseAmount,
      date: dto.incomeDate,
      note: dto.note,
    );
  }
}

class FixedExpenseItem {
  const FixedExpenseItem({
    required this.id,
    required this.categoryId,
    required this.paymentMethodId,
    required this.title,
    required this.amount,
    required this.currency,
    required this.dayOfMonth,
    required this.active,
    this.note = '',
  });

  final String id;
  final String categoryId;
  final String paymentMethodId;
  final String title;
  final double amount;
  final String currency;
  final int dayOfMonth;
  final bool active;
  final String note;

  factory FixedExpenseItem.fromDto(FixedExpenseDto dto) {
    return FixedExpenseItem(
      id: dto.id,
      categoryId: dto.categoryId,
      paymentMethodId: dto.paymentMethodId,
      title: dto.title,
      amount: dto.amount,
      currency: dto.currency,
      dayOfMonth: dto.dayOfMonth,
      active: dto.active,
      note: dto.note,
    );
  }
}

class MonthlyRevenueEntry {
  const MonthlyRevenueEntry({
    required this.yearMonth,
    required this.amount,
    this.note = '',
  });

  final String yearMonth;
  final double amount;
  final String note;
}

class CategoryItem {
  const CategoryItem({
    required this.id,
    required this.name,
    required this.icon,
    required this.color,
    this.isSystem = false,
  });

  final String id;
  final String name;
  final IconData icon;
  final Color color;
  final bool isSystem;

  factory CategoryItem.fromDto(CategoryDto dto) {
    return CategoryItem(
      id: dto.id,
      name: dto.name,
      icon: IconColorMapper.iconFromKey(dto.iconKey),
      color: IconColorMapper.colorFromHex(dto.colorHex),
      isSystem: dto.isSystem,
    );
  }

  CategoryItem copyWith({
    String? name,
    IconData? icon,
    Color? color,
  }) {
    return CategoryItem(
      id: id,
      name: name ?? this.name,
      icon: icon ?? this.icon,
      color: color ?? this.color,
      isSystem: isSystem,
    );
  }
}

/// Selection-only payment tag attached to expenses (no wallet balances or transfers).
class PaymentMethodItem {
  const PaymentMethodItem({
    required this.id,
    required this.name,
    required this.icon,
    this.isSystem = false,
  });

  final String id;
  final String name;
  final IconData icon;
  final bool isSystem;

  factory PaymentMethodItem.fromDto(PaymentMethodDto dto) {
    return PaymentMethodItem(
      id: dto.id,
      name: dto.name,
      icon: IconColorMapper.iconFromKey(
        dto.iconKey,
        fallback: Icons.account_balance_wallet_outlined,
      ),
      isSystem: dto.isSystem,
    );
  }

  PaymentMethodItem copyWith({
    String? name,
    IconData? icon,
  }) {
    return PaymentMethodItem(
      id: id,
      name: name ?? this.name,
      icon: icon ?? this.icon,
      isSystem: isSystem,
    );
  }
}

class GroupMemberSplit {
  const GroupMemberSplit({
    this.userId = '',
    required this.name,
    required this.paid,
    required this.share,
    double? netBalance,
  }) : _netBalanceOverride = netBalance;

  final String userId;
  final String name;
  final double paid;
  final double share;
  final double? _netBalanceOverride;

  double get netBalance => _netBalanceOverride ?? (paid - share);
}

class GroupSettlementTransfer {
  const GroupSettlementTransfer({
    required this.fromUserId,
    required this.fromDisplayName,
    required this.toUserId,
    required this.toDisplayName,
    required this.amount,
  });

  final String fromUserId;
  final String fromDisplayName;
  final String toUserId;
  final String toDisplayName;
  final double amount;
}

class ExpenseSplitEntry {
  const ExpenseSplitEntry({
    this.id = '',
    required this.userId,
    required this.displayName,
    required this.shareAmount,
    this.isSettled = false,
  });

  final String id;
  final String userId;
  final String displayName;
  final double shareAmount;
  final bool isSettled;

  factory ExpenseSplitEntry.fromDto(ExpenseSplitDto dto) {
    return ExpenseSplitEntry(
      id: dto.id,
      userId: dto.userId,
      displayName: dto.displayName,
      shareAmount: dto.shareAmount,
      isSettled: dto.isSettled,
    );
  }
}

class TravelGroup {
  const TravelGroup({
    required this.id,
    required this.name,
    required this.description,
    required this.mode,
    this.inviteCode,
    required this.currency,
    this.homeCurrency,
    required this.budgetAmount,
    required this.startDate,
    required this.endDate,
    this.members = const [],
    this.transfers = const [],
    this.memberCount = 1,
    this.isOwner = true,
    required this.updatedAt,
    required this.lastTouchedAt,
    this.sortOrder = 0,
    this.isVisible = true,
  });

  final String id;
  final String name;
  final String description;
  final GroupMode mode;
  final String? inviteCode;
  final String currency;
  final String? homeCurrency;
  final double budgetAmount;
  final DateTime startDate;
  final DateTime endDate;
  final List<GroupMemberSplit> members;
  final List<GroupSettlementTransfer> transfers;
  final int memberCount;
  final bool isOwner;
  final DateTime updatedAt;
  final DateTime lastTouchedAt;
  final int sortOrder;
  final bool isVisible;

  TravelGroup copyWith({
    String? name,
    String? description,
    GroupMode? mode,
    String? inviteCode,
    bool clearInviteCode = false,
    String? currency,
    String? homeCurrency,
    double? budgetAmount,
    DateTime? startDate,
    DateTime? endDate,
    List<GroupMemberSplit>? members,
    List<GroupSettlementTransfer>? transfers,
    int? memberCount,
    bool? isOwner,
    DateTime? updatedAt,
    DateTime? lastTouchedAt,
    int? sortOrder,
    bool? isVisible,
  }) {
    return TravelGroup(
      id: id,
      name: name ?? this.name,
      description: description ?? this.description,
      mode: mode ?? this.mode,
      inviteCode: clearInviteCode ? null : (inviteCode ?? this.inviteCode),
      currency: currency ?? this.currency,
      homeCurrency: homeCurrency ?? this.homeCurrency,
      budgetAmount: budgetAmount ?? this.budgetAmount,
      startDate: startDate ?? this.startDate,
      endDate: endDate ?? this.endDate,
      members: members ?? this.members,
      transfers: transfers ?? this.transfers,
      memberCount: memberCount ?? this.memberCount,
      isOwner: isOwner ?? this.isOwner,
      updatedAt: updatedAt ?? this.updatedAt,
      lastTouchedAt: lastTouchedAt ?? this.lastTouchedAt,
      sortOrder: sortOrder ?? this.sortOrder,
      isVisible: isVisible ?? this.isVisible,
    );
  }
}

/// Unified spending record for Daily Spending (`daily`) and Travel Group Spending (`group`).
/// Persists original `amount` + `currency`, locked `exchangeRate`, and home `baseAmount`
/// from the backend so historical totals never drift.
class ExpenseItem {
  const ExpenseItem({
    required this.id,
    required this.scope,
    required this.amount,
    required this.currency,
    required this.exchangeRate,
    required this.baseAmount,
    this.groupAmount,
    required this.categoryId,
    required this.paymentMethodId,
    this.groupId,
    this.paidByUserId = '',
    this.paidByDisplayName = '',
    this.splitMode = ExpenseSplitMode.shared,
    this.splits = const [],
    required this.date,
    this.title = '',
    required this.note,
    this.categorySnapshot,
    this.paymentMethodSnapshot,
  });

  final String id;
  final ExpenseScope scope;
  final double amount;
  final String currency;
  final double exchangeRate;
  final double baseAmount;
  final double? groupAmount;
  final String categoryId;
  final String paymentMethodId;
  final String? groupId;
  final String paidByUserId;
  final String paidByDisplayName;
  final ExpenseSplitMode splitMode;
  final List<ExpenseSplitEntry> splits;
  final DateTime date;
  final String title;
  final String note;
  final CategoryItem? categorySnapshot;
  final PaymentMethodItem? paymentMethodSnapshot;

  factory ExpenseItem.fromDto(ExpenseDto dto) {
    return ExpenseItem(
      id: dto.id,
      scope: dto.usageMode == 'GROUP' ? ExpenseScope.group : ExpenseScope.daily,
      amount: dto.amount,
      currency: dto.currency,
      exchangeRate: dto.exchangeRate,
      baseAmount: dto.baseAmount,
      groupAmount: dto.groupAmount,
      categoryId: dto.categoryId,
      paymentMethodId: dto.paymentMethodId,
      groupId: dto.groupId,
      paidByUserId: dto.paidByUserId,
      paidByDisplayName: dto.paidByDisplayName,
      splitMode: expenseSplitModeFromApi(dto.splitMode),
      splits: dto.splits.map(ExpenseSplitEntry.fromDto).toList(),
      date: dto.expenseDate,
      title: dto.title,
      note: dto.note,
      categorySnapshot: dto.categoryName.isNotEmpty
          ? CategoryItem(
              id: dto.categoryId,
              name: dto.categoryName,
              icon: IconColorMapper.iconFromKey(dto.categoryIconKey),
              color: IconColorMapper.colorFromHex(dto.categoryColorHex),
            )
          : null,
      paymentMethodSnapshot: dto.paymentMethodName.isNotEmpty
          ? PaymentMethodItem(
              id: dto.paymentMethodId,
              name: dto.paymentMethodName,
              icon: IconColorMapper.iconFromKey(
                dto.paymentMethodIconKey,
                fallback: Icons.account_balance_wallet_outlined,
              ),
            )
          : null,
    );
  }
}

class CategoryBreakdownEntry {
  const CategoryBreakdownEntry({
    required this.category,
    required this.totalAmount,
    required this.expenseCount,
    required this.percentage,
  });

  final CategoryItem category;
  final double totalAmount;
  final int expenseCount;
  final double percentage;
}

class MonthlyTrendPoint {
  const MonthlyTrendPoint({
    required this.yearMonth,
    required this.monthDate,
    required this.revenue,
    required this.spending,
    required this.saved,
    required this.savingsRate,
  });

  final String yearMonth;
  final DateTime monthDate;
  final double revenue;
  final double spending;
  final double saved;
  final double savingsRate;
}

class FinanceUiState {
  const FinanceUiState({
    required this.isAuthenticated,
    this.userId,
    required this.userName,
    required this.userEmail,
    this.accessToken,
    this.refreshToken,
    required this.baseCurrency,
    required this.defaultMonthlyRevenue,
    required this.monthlyRevenues,
    required this.themeMode,
    required this.locale,
    required this.selectedMonth,
    required this.categories,
    required this.paymentMethods,
    required this.groups,
    required this.expenses,
    this.incomes = const [],
    this.fixedExpenses = const [],
    this.spendingWarningMode = SpendingWarningMode.none,
    this.spendingWarningValue,
    this.exchangeRatesBase = 'MYR',
    this.exchangeRates = const {},
    this.isSyncing = false,
    this.syncError,
    this.groupSortMode = GroupSortMode.latestUpdated,
    this.groupModeFilter = GroupModeFilter.all,
    this.showHiddenGroups = false,
  });

  final bool isAuthenticated;
  final String? userId;
  final String userName;
  final String userEmail;
  final String? accessToken;
  final String? refreshToken;
  final String baseCurrency;
  final double defaultMonthlyRevenue;
  final Map<String, MonthlyRevenueEntry> monthlyRevenues;
  final ThemeMode themeMode;
  final Locale locale;
  final DateTime selectedMonth;
  final List<CategoryItem> categories;
  final List<PaymentMethodItem> paymentMethods;
  final List<TravelGroup> groups;
  final List<ExpenseItem> expenses;
  final List<IncomeItem> incomes;
  final List<FixedExpenseItem> fixedExpenses;
  final SpendingWarningMode spendingWarningMode;
  final double? spendingWarningValue;
  final String exchangeRatesBase;
  final Map<String, double> exchangeRates;
  final bool isSyncing;
  final String? syncError;
  final GroupSortMode groupSortMode;
  final GroupModeFilter groupModeFilter;
  final bool showHiddenGroups;

  FinanceUiState copyWith({
    bool? isAuthenticated,
    String? userId,
    bool clearUserId = false,
    String? userName,
    String? userEmail,
    String? accessToken,
    String? refreshToken,
    bool clearTokens = false,
    String? baseCurrency,
    double? defaultMonthlyRevenue,
    Map<String, MonthlyRevenueEntry>? monthlyRevenues,
    ThemeMode? themeMode,
    Locale? locale,
    DateTime? selectedMonth,
    List<CategoryItem>? categories,
    List<PaymentMethodItem>? paymentMethods,
    List<TravelGroup>? groups,
    List<ExpenseItem>? expenses,
    List<IncomeItem>? incomes,
    List<FixedExpenseItem>? fixedExpenses,
    SpendingWarningMode? spendingWarningMode,
    double? spendingWarningValue,
    bool clearSpendingWarningValue = false,
    String? exchangeRatesBase,
    Map<String, double>? exchangeRates,
    bool? isSyncing,
    String? syncError,
    bool clearSyncError = false,
    GroupSortMode? groupSortMode,
    GroupModeFilter? groupModeFilter,
    bool? showHiddenGroups,
  }) {
    return FinanceUiState(
      isAuthenticated: isAuthenticated ?? this.isAuthenticated,
      userId: clearUserId ? null : (userId ?? this.userId),
      userName: userName ?? this.userName,
      userEmail: userEmail ?? this.userEmail,
      accessToken: clearTokens ? null : (accessToken ?? this.accessToken),
      refreshToken: clearTokens ? null : (refreshToken ?? this.refreshToken),
      baseCurrency: baseCurrency ?? this.baseCurrency,
      defaultMonthlyRevenue:
          defaultMonthlyRevenue ?? this.defaultMonthlyRevenue,
      monthlyRevenues: monthlyRevenues ?? this.monthlyRevenues,
      themeMode: themeMode ?? this.themeMode,
      locale: locale ?? this.locale,
      selectedMonth: selectedMonth ?? this.selectedMonth,
      categories: categories ?? this.categories,
      paymentMethods: paymentMethods ?? this.paymentMethods,
      groups: groups ?? this.groups,
      expenses: expenses ?? this.expenses,
      incomes: incomes ?? this.incomes,
      fixedExpenses: fixedExpenses ?? this.fixedExpenses,
      spendingWarningMode: spendingWarningMode ?? this.spendingWarningMode,
      spendingWarningValue: clearSpendingWarningValue
          ? null
          : (spendingWarningValue ?? this.spendingWarningValue),
      exchangeRatesBase: exchangeRatesBase ?? this.exchangeRatesBase,
      exchangeRates: exchangeRates ?? this.exchangeRates,
      isSyncing: isSyncing ?? this.isSyncing,
      syncError: clearSyncError ? null : (syncError ?? this.syncError),
      groupSortMode: groupSortMode ?? this.groupSortMode,
      groupModeFilter: groupModeFilter ?? this.groupModeFilter,
      showHiddenGroups: showHiddenGroups ?? this.showHiddenGroups,
    );
  }

  static String yearMonthKey(DateTime date) =>
      '${date.year}-${date.month.toString().padLeft(2, '0')}';

  String get selectedMonthKey => yearMonthKey(selectedMonth);

  MonthlyRevenueEntry? get selectedMonthRevenueOverride =>
      monthlyRevenues[selectedMonthKey];

  bool get isDefaultRevenueForSelectedMonth =>
      selectedMonthRevenueOverride == null;

  /// Base monthly revenue: per-month override if present, else user default (can be 0).
  double get baseMonthlyRevenue =>
      selectedMonthRevenueOverride?.amount ?? defaultMonthlyRevenue;

  /// All extra / irregular income records sorted newest date first.
  List<IncomeItem> get allIncomes {
    return List<IncomeItem>.from(incomes)
      ..sort((a, b) => b.date.compareTo(a.date));
  }

  /// Extra incomes recorded in the currently selected Home month.
  List<IncomeItem> get incomesInSelectedMonth {
    return incomes
        .where(
          (i) =>
              i.date.year == selectedMonth.year &&
              i.date.month == selectedMonth.month,
        )
        .toList()
      ..sort((a, b) => b.date.compareTo(a.date));
  }

  /// Sum of extra / part-time / freelance income for the selected month in base currency.
  double get monthlyExtraIncome {
    return incomesInSelectedMonth.fold(0.0, (sum, i) => sum + i.baseAmount);
  }

  /// Effective total monthly revenue: base monthly revenue + extra incomes for the month.
  double get monthlyRevenue => baseMonthlyRevenue + monthlyExtraIncome;

  /// Dynamic currency list fed by backend `/api/v1/exchange/rates`, falling back
  /// to core defaults while offline or before login.
  List<String> get availableCurrencies {
    if (exchangeRates.isEmpty) {
      return CurrencyFormatter.mergeCurrencies(
        CurrencyFormatter.supportedCurrencies,
        ensureIncluded: [baseCurrency],
      );
    }
    return CurrencyFormatter.mergeCurrencies(
      [...exchangeRates.keys, exchangeRatesBase],
      ensureIncluded: [baseCurrency],
    );
  }

  /// Computes conversion rate `1 fromCurrency -> X toCurrency` from backend FX rates.
  double rateBetween(String fromCurrency, String toCurrency) {
    final from = fromCurrency.trim().toUpperCase();
    final to = toCurrency.trim().toUpperCase();
    if (from == to) return 1.0;

    // `exchangeRates` stores: 1 exchangeRatesBase = rate[currency]
    final baseToFrom =
        from == exchangeRatesBase ? 1.0 : exchangeRates[from];
    final baseToTo = to == exchangeRatesBase ? 1.0 : exchangeRates[to];
    if (baseToFrom != null && baseToTo != null && baseToFrom > 0) {
      return double.parse((baseToTo / baseToFrom).toStringAsFixed(6));
    }
    return 1.0;
  }

  /// Strictly DAILY expenses in the selected month (Travel/Group expenses excluded).
  List<ExpenseItem> get dailyExpensesInSelectedMonth {
    return expenses
        .where(
          (e) =>
              e.scope == ExpenseScope.daily &&
              e.date.year == selectedMonth.year &&
              e.date.month == selectedMonth.month,
        )
        .toList()
      ..sort((a, b) => b.date.compareTo(a.date));
  }

  /// All DAILY expenses across all months (used by Daily Activity tab).
  List<ExpenseItem> get allDailyExpenses {
    return expenses.where((e) => e.scope == ExpenseScope.daily).toList()
      ..sort((a, b) => b.date.compareTo(a.date));
  }

  double get monthlyDailySpending {
    return dailyExpensesInSelectedMonth.fold(
      0.0,
      (sum, e) => sum + e.baseAmount,
    );
  }

  double get monthlyTotalSaved => monthlyRevenue - monthlyDailySpending;

  double get monthlySavingsRate {
    if (monthlyRevenue <= 0) return 0;
    return ((monthlyTotalSaved / monthlyRevenue) * 100).clamp(-999, 100);
  }

  /// Whether the user's configured monthly spending warning threshold is exceeded
  /// for the currently selected month.
  bool get isSpendingWarningTriggered {
    final val = spendingWarningValue;
    if (val == null || val <= 0) return false;
    switch (spendingWarningMode) {
      case SpendingWarningMode.none:
        return false;
      case SpendingWarningMode.percent:
        if (monthlyRevenue <= 0) return monthlyDailySpending > 0;
        final pct = (monthlyDailySpending / monthlyRevenue) * 100;
        return pct >= val;
      case SpendingWarningMode.amount:
        return monthlyDailySpending >= val;
    }
  }

  double get activeFixedExpensesMonthlyTotal {
    return fixedExpenses.where((f) => f.active).fold(
          0.0,
          (sum, f) => sum + (f.amount * rateBetween(f.currency, baseCurrency)),
        );
  }

  /// Aggregated daily spending by category for the selected month, sorted highest first.
  List<CategoryBreakdownEntry> get dailyCategoryBreakdown {
    final total = monthlyDailySpending;
    final totalsByCat = <String, double>{};
    final countsByCat = <String, int>{};
    final snapshotByCat = <String, CategoryItem>{};

    for (final e in dailyExpensesInSelectedMonth) {
      totalsByCat[e.categoryId] = (totalsByCat[e.categoryId] ?? 0) + e.baseAmount;
      countsByCat[e.categoryId] = (countsByCat[e.categoryId] ?? 0) + 1;
      if (e.categorySnapshot != null) {
        snapshotByCat.putIfAbsent(e.categoryId, () => e.categorySnapshot!);
      }
    }

    final entries = <CategoryBreakdownEntry>[];
    for (final entry in totalsByCat.entries) {
      final cat = categoryById(entry.key) ??
          snapshotByCat[entry.key] ??
          const CategoryItem(
            id: 'other',
            name: 'Other',
            icon: Icons.category_outlined,
            color: Color(0xFF6B7280),
            isSystem: true,
          );
      final pct = total <= 0 ? 0.0 : (entry.value / total) * 100;
      entries.add(
        CategoryBreakdownEntry(
          category: cat,
          totalAmount: entry.value,
          expenseCount: countsByCat[entry.key] ?? 0,
          percentage: pct,
        ),
      );
    }

    entries.sort((a, b) => b.totalAmount.compareTo(a.totalAmount));
    return entries;
  }

  List<ExpenseItem> dailyExpensesForCategoryInMonth(String categoryId) {
    return dailyExpensesInSelectedMonth
        .where((e) => e.categoryId == categoryId)
        .toList();
  }

  List<ExpenseItem> expensesForGroup(String groupId) {
    return expenses
        .where((e) => e.scope == ExpenseScope.group && e.groupId == groupId)
        .toList()
      ..sort((a, b) => b.date.compareTo(a.date));
  }

  /// Computes the 6-month spending, revenue, and savings trend ending at [selectedMonth].
  List<MonthlyTrendPoint> get sixMonthTrends {
    final points = <MonthlyTrendPoint>[];
    for (var i = 5; i >= 0; i--) {
      final monthDate = DateTime(selectedMonth.year, selectedMonth.month - i, 1);
      final ym = yearMonthKey(monthDate);
      final baseRev = monthlyRevenues[ym]?.amount ?? defaultMonthlyRevenue;
      final extraInc = incomes
          .where((inc) => yearMonthKey(inc.date) == ym)
          .fold<double>(0.0, (sum, inc) => sum + inc.baseAmount);
      final rev = baseRev + extraInc;
      final spent = expenses
          .where(
            (e) =>
                e.scope == ExpenseScope.daily &&
                e.date.year == monthDate.year &&
                e.date.month == monthDate.month,
          )
          .fold<double>(0.0, (sum, e) => sum + e.baseAmount);
      final saved = rev - spent;
      final rate = rev > 0 ? (saved / rev) * 100.0 : 0.0;
      points.add(
        MonthlyTrendPoint(
          yearMonth: ym,
          monthDate: monthDate,
          revenue: rev,
          spending: spent,
          saved: saved,
          savingsRate: rate,
        ),
      );
    }
    return points;
  }

  /// Total spent in a group denominated in the group's own currency (e.g., SGD / JPY).
  double spentForGroup(TravelGroup group) {
    return expensesForGroup(group.id).fold(0.0, (sum, e) {
      final inGroupCurrency =
          e.groupAmount ?? (e.amount * rateBetween(e.currency, group.currency));
      return sum + inGroupCurrency;
    });
  }

  /// Portion of a shared group's spending marked as Share Pay.
  double sharedSpentForGroup(TravelGroup group) {
    return expensesForGroup(group.id)
        .where((e) => e.splitMode != ExpenseSplitMode.self)
        .fold(0.0, (sum, e) {
          final inGroupCurrency = e.groupAmount ??
              (e.amount * rateBetween(e.currency, group.currency));
          return sum + inGroupCurrency;
        });
  }

  /// Portion of a shared group's spending marked as Self Pay.
  double selfPaySpentForGroup(TravelGroup group) {
    return expensesForGroup(group.id)
        .where((e) => e.splitMode == ExpenseSplitMode.self)
        .fold(0.0, (sum, e) {
          final inGroupCurrency = e.groupAmount ??
              (e.amount * rateBetween(e.currency, group.currency));
          return sum + inGroupCurrency;
        });
  }

  /// Effective home/comparison currency for a group (custom override if set,
  /// otherwise falls back to the user's profile baseCurrency).
  String effectiveHomeCurrencyForGroup(TravelGroup group) {
    final custom = group.homeCurrency?.trim().toUpperCase();
    if (custom != null && custom.isNotEmpty) return custom;
    return baseCurrency;
  }

  /// Converts a single group expense into the group's effective home currency.
  /// Preserves the locked `baseAmount` when the group's home currency matches
  /// the user's profile baseCurrency so historical totals never drift.
  double expenseAmountInGroupHomeCurrency(
    ExpenseItem expense,
    TravelGroup group,
  ) {
    final targetHome = effectiveHomeCurrencyForGroup(group);
    if (targetHome == baseCurrency) {
      return expense.baseAmount;
    }
    if (expense.currency == targetHome) {
      return expense.amount;
    }
    return expense.amount * rateBetween(expense.currency, targetHome);
  }

  /// Total spent in a group denominated in the group's effective home currency.
  double spentForGroupInHomeCurrency(TravelGroup group) {
    return expensesForGroup(group.id).fold(
      0.0,
      (sum, e) => sum + expenseAmountInGroupHomeCurrency(e, group),
    );
  }

  /// Group starting budget estimated in the group's effective home currency.
  double budgetForGroupInHomeCurrency(TravelGroup group) {
    final targetHome = effectiveHomeCurrencyForGroup(group);
    return group.budgetAmount * rateBetween(group.currency, targetHome);
  }

  CategoryItem? categoryById(String id) {
    for (final c in categories) {
      if (c.id == id) return c;
    }
    for (final e in expenses) {
      if (e.categoryId == id && e.categorySnapshot != null) {
        return e.categorySnapshot;
      }
    }
    return null;
  }

  PaymentMethodItem? paymentMethodById(String id) {
    for (final pm in paymentMethods) {
      if (pm.id == id) return pm;
    }
    for (final e in expenses) {
      if (e.paymentMethodId == id && e.paymentMethodSnapshot != null) {
        return e.paymentMethodSnapshot;
      }
    }
    return null;
  }

  TravelGroup? groupById(String id) {
    for (final g in groups) {
      if (g.id == id) return g;
    }
    return null;
  }

  ExpenseItem? expenseById(String id) {
    for (final e in expenses) {
      if (e.id == id) return e;
    }
    return null;
  }

  /// Number of groups currently marked hidden ("no view").
  int get hiddenGroupsCount => groups.where((g) => !g.isVisible).length;

  /// All groups ordered by the user's manual sequence (used in the Organize sheet).
  List<TravelGroup> get groupsInCustomOrder {
    final ordered = List<TravelGroup>.from(groups);
    ordered.sort((a, b) {
      final orderCmp = a.sortOrder.compareTo(b.sortOrder);
      if (orderCmp != 0) return orderCmp;
      return b.updatedAt.compareTo(a.updatedAt);
    });
    return ordered;
  }

  /// Groups filtered by visibility + mode and sorted by the active sort setting.
  List<TravelGroup> get visibleSortedGroups {
    final filtered = groups.where((g) {
      if (!showHiddenGroups && !g.isVisible) return false;
      return switch (groupModeFilter) {
        GroupModeFilter.all => true,
        GroupModeFilter.personal => g.mode == GroupMode.personal,
        GroupModeFilter.shared => g.mode == GroupMode.shared,
      };
    }).toList();

    filtered.sort((a, b) {
      final primary = switch (groupSortMode) {
        GroupSortMode.latestUpdated => b.updatedAt.compareTo(a.updatedAt),
        GroupSortMode.lastTouched => b.lastTouchedAt.compareTo(a.lastTouchedAt),
        GroupSortMode.customOrder => a.sortOrder.compareTo(b.sortOrder),
      };
      if (primary != 0) return primary;
      return a.sortOrder.compareTo(b.sortOrder);
    });
    return filtered;
  }
}

/// Device-local UI metadata per group (`sortOrder`, `isVisible`, `lastTouchedAt`)
/// preserved across backend reloads.
class _GroupUiMeta {
  const _GroupUiMeta({
    required this.sortOrder,
    required this.isVisible,
    required this.lastTouchedAt,
  });

  final int sortOrder;
  final bool isVisible;
  final DateTime lastTouchedAt;
}

/// Live Riverpod state notifier backed by the Spring Boot `/api/v1` REST API.
/// Contains zero mock/demo data.
class FinanceUiNotifier extends Notifier<FinanceUiState> {
  static const int _maxCachedExpenses = 250;

  final Map<String, _GroupUiMeta> _groupUiMeta = {};
  final Set<String> _loadedRevenueMonths = {};
  final Set<String> _appliedFixedExpenseMonths = {};
  StreamSubscription<void>? _sessionExpiredSub;

  FinanceApiClient get _api => ref.read(financeApiClientProvider);

  DateTime _nextTimestamp() {
    var candidate = DateTime.now();
    for (final g in state.groups) {
      if (!candidate.isAfter(g.updatedAt)) {
        candidate = g.updatedAt.add(const Duration(microseconds: 1));
      }
      if (!candidate.isAfter(g.lastTouchedAt)) {
        candidate = g.lastTouchedAt.add(const Duration(microseconds: 1));
      }
    }
    return candidate;
  }

  @override
  FinanceUiState build() {
    final now = DateTime.now();
    final bootstrap = ref.watch(appBootstrapDataProvider);
    final storedSession = bootstrap?.session;
    final storedPrefs = bootstrap?.preferences;
    final storedSnapshot = bootstrap?.snapshot;

    _sessionExpiredSub?.cancel();
    _sessionExpiredSub =
        ref.read(sessionExpiredEventsProvider).stream.listen((_) {
      _handleSessionExpired();
    });
    ref.onDispose(() {
      _sessionExpiredSub?.cancel();
    });

    final hasValidSession = storedSession != null &&
        storedSession.isAuthenticated &&
        (storedSession.accessToken ?? '').isNotEmpty;

    final baseState = FinanceUiState(
      isAuthenticated: hasValidSession,
      userId: storedSession?.userId,
      userName: storedSession?.userName ?? '',
      userEmail: storedSession?.userEmail ?? '',
      accessToken: storedSession?.accessToken,
      refreshToken: storedSession?.refreshToken,
      baseCurrency: storedPrefs?.baseCurrency ?? 'MYR',
      defaultMonthlyRevenue: storedPrefs?.defaultMonthlyRevenue ?? 0.0,
      monthlyRevenues: const {},
      themeMode: storedPrefs?.themeMode ?? ThemeMode.system,
      locale: Locale(storedPrefs?.localeCode ?? 'en'),
      selectedMonth: DateTime(now.year, now.month, 1),
      categories: const [],
      paymentMethods: const [],
      groups: const [],
      expenses: const [],
    );

    final initialState = (hasValidSession &&
            storedSnapshot != null &&
            storedSession.userId != null &&
            storedSnapshot.userId == storedSession.userId)
        ? _hydrateFromSnapshot(baseState, storedSnapshot.data)
        : baseState;

    if (hasValidSession) {
      Future.microtask(refreshAllData);
    }

    return initialState;
  }

  void _handleSessionExpired() {
    _groupUiMeta.clear();
    _loadedRevenueMonths.clear();
    _appliedFixedExpenseMonths.clear();
    unawaited(ref.read(authSessionStorageProvider).clearSnapshot());
    state = state.copyWith(
      isAuthenticated: false,
      clearUserId: true,
      clearTokens: true,
      userName: '',
      userEmail: '',
      categories: const [],
      paymentMethods: const [],
      groups: const [],
      expenses: const [],
      fixedExpenses: const [],
      spendingWarningMode: SpendingWarningMode.none,
      clearSpendingWarningValue: true,
      monthlyRevenues: const {},
      exchangeRates: const {},
      isSyncing: false,
      clearSyncError: true,
    );
  }

  Future<void> _persistPreferences() {
    return ref.read(authSessionStorageProvider).savePreferences(
          StoredUserPreferences(
            themeMode: state.themeMode,
            localeCode: state.locale.languageCode,
            baseCurrency: state.baseCurrency,
            defaultMonthlyRevenue: state.defaultMonthlyRevenue,
          ),
        );
  }

  Future<void> _persistSnapshot() {
    final uid = state.userId;
    if (!state.isAuthenticated || uid == null || uid.isEmpty) {
      return Future<void>.value();
    }

    final sortedExpenses = List<ExpenseItem>.from(state.expenses)
      ..sort((a, b) => b.date.compareTo(a.date));
    final cappedExpenses = sortedExpenses.length > _maxCachedExpenses
        ? sortedExpenses.sublist(0, _maxCachedExpenses)
        : sortedExpenses;

    final data = <String, dynamic>{
      'baseCurrency': state.baseCurrency,
      'defaultMonthlyRevenue': state.defaultMonthlyRevenue,
      'spendingWarningMode':
          spendingWarningModeToApi(state.spendingWarningMode),
      'spendingWarningValue': state.spendingWarningValue,
      'exchangeRatesBase': state.exchangeRatesBase,
      'exchangeRates': state.exchangeRates,
      'categories': state.categories
          .map(
            (c) => {
              'id': c.id,
              'name': c.name,
              'iconKey': IconColorMapper.keyFromIcon(c.icon),
              'colorHex': IconColorMapper.hexFromColor(c.color),
              'isSystem': c.isSystem,
            },
          )
          .toList(),
      'paymentMethods': state.paymentMethods
          .map(
            (pm) => {
              'id': pm.id,
              'name': pm.name,
              'iconKey': IconColorMapper.keyFromIcon(
                pm.icon,
                fallback: 'wallet',
              ),
              'isSystem': pm.isSystem,
            },
          )
          .toList(),
      'groups': state.groups
          .map(
            (g) => {
              'id': g.id,
              'name': g.name,
              'description': g.description,
              'mode': g.mode == GroupMode.shared ? 'SHARED' : 'PERSONAL',
              'inviteCode': g.inviteCode,
              'currency': g.currency,
              'homeCurrency': g.homeCurrency,
              'budgetAmount': g.budgetAmount,
              'startDate': g.startDate.toIso8601String(),
              'endDate': g.endDate.toIso8601String(),
              'memberCount': g.memberCount,
              'isOwner': g.isOwner,
              'updatedAt': g.updatedAt.toIso8601String(),
              'lastTouchedAt': g.lastTouchedAt.toIso8601String(),
              'sortOrder': g.sortOrder,
              'isVisible': g.isVisible,
              'members': g.members
                  .map(
                    (m) => {
                      'userId': m.userId,
                      'name': m.name,
                      'paid': m.paid,
                      'share': m.share,
                      'netBalance': m.netBalance,
                    },
                  )
                  .toList(),
              'transfers': g.transfers
                  .map(
                    (t) => {
                      'fromUserId': t.fromUserId,
                      'fromDisplayName': t.fromDisplayName,
                      'toUserId': t.toUserId,
                      'toDisplayName': t.toDisplayName,
                      'amount': t.amount,
                    },
                  )
                  .toList(),
            },
          )
          .toList(),
      'expenses': cappedExpenses
          .map(
            (e) => {
              'id': e.id,
              'scope': e.scope == ExpenseScope.group ? 'GROUP' : 'DAILY',
              'amount': e.amount,
              'currency': e.currency,
              'exchangeRate': e.exchangeRate,
              'baseAmount': e.baseAmount,
              'groupAmount': e.groupAmount,
              'categoryId': e.categoryId,
              'paymentMethodId': e.paymentMethodId,
              'groupId': e.groupId,
              'paidByUserId': e.paidByUserId,
              'paidByDisplayName': e.paidByDisplayName,
              'splitMode': expenseSplitModeToApi(e.splitMode),
              'splits': e.splits
                  .map(
                    (s) => {
                      'id': s.id,
                      'userId': s.userId,
                      'displayName': s.displayName,
                      'shareAmount': s.shareAmount,
                      'isSettled': s.isSettled,
                    },
                  )
                  .toList(),
              'date': e.date.toIso8601String(),
              'title': e.title,
              'note': e.note,
            },
          )
          .toList(),
      'fixedExpenses': state.fixedExpenses
          .map(
            (f) => {
              'id': f.id,
              'categoryId': f.categoryId,
              'paymentMethodId': f.paymentMethodId,
              'title': f.title,
              'amount': f.amount,
              'currency': f.currency,
              'dayOfMonth': f.dayOfMonth,
              'active': f.active,
              'note': f.note,
            },
          )
          .toList(),
      'incomes': state.incomes
          .map(
            (i) => {
              'id': i.id,
              'title': i.title,
              'source': i.source,
              'amount': i.amount,
              'currency': i.currency,
              'exchangeRate': i.exchangeRate,
              'baseAmount': i.baseAmount,
              'date': i.date.toIso8601String(),
              'note': i.note,
            },
          )
          .toList(),
      'monthlyRevenues': {
        for (final entry in state.monthlyRevenues.entries)
          entry.key: {
            'yearMonth': entry.value.yearMonth,
            'amount': entry.value.amount,
            'note': entry.value.note,
          },
      },
    };

    return ref.read(authSessionStorageProvider).saveSnapshot(
          StoredFinanceSnapshot(userId: uid, data: data),
        );
  }

  FinanceUiState _hydrateFromSnapshot(
    FinanceUiState base,
    Map<String, dynamic> data,
  ) {
    try {
      final categories = (data['categories'] as List<dynamic>? ?? const [])
          .whereType<Map<String, dynamic>>()
          .map(
            (c) => CategoryItem(
              id: c['id'].toString(),
              name: (c['name'] as String? ?? '').trim(),
              icon: IconColorMapper.iconFromKey(c['iconKey'] as String?),
              color: IconColorMapper.colorFromHex(c['colorHex'] as String?),
              isSystem: c['isSystem'] as bool? ?? false,
            ),
          )
          .toList();

      final paymentMethods =
          (data['paymentMethods'] as List<dynamic>? ?? const [])
              .whereType<Map<String, dynamic>>()
              .map(
                (pm) => PaymentMethodItem(
                  id: pm['id'].toString(),
                  name: (pm['name'] as String? ?? '').trim(),
                  icon: IconColorMapper.iconFromKey(
                    pm['iconKey'] as String?,
                    fallback: Icons.account_balance_wallet_outlined,
                  ),
                  isSystem: pm['isSystem'] as bool? ?? false,
                ),
              )
              .toList();

      final now = DateTime.now();
      final groups = <TravelGroup>[];
      final rawGroups = data['groups'] as List<dynamic>? ?? const [];
      for (var i = 0; i < rawGroups.length; i++) {
        final g = rawGroups[i];
        if (g is! Map<String, dynamic>) continue;
        final id = g['id'].toString();
        final updatedAt =
            DateTime.tryParse(g['updatedAt']?.toString() ?? '') ?? now;
        final lastTouchedAt =
            DateTime.tryParse(g['lastTouchedAt']?.toString() ?? '') ??
                updatedAt;
        final sortOrder = (g['sortOrder'] as num?)?.toInt() ?? i;
        final isVisible = g['isVisible'] as bool? ?? true;
        _groupUiMeta[id] = _GroupUiMeta(
          sortOrder: sortOrder,
          isVisible: isVisible,
          lastTouchedAt: lastTouchedAt,
        );

        final members = (g['members'] as List<dynamic>? ?? const [])
            .whereType<Map<String, dynamic>>()
            .map(
              (m) => GroupMemberSplit(
                userId: m['userId']?.toString() ?? '',
                name: (m['name'] as String? ?? '').trim(),
                paid: (m['paid'] as num? ?? 0).toDouble(),
                share: (m['share'] as num? ?? 0).toDouble(),
                netBalance: (m['netBalance'] as num?)?.toDouble(),
              ),
            )
            .toList();

        final transfers = (g['transfers'] as List<dynamic>? ?? const [])
            .whereType<Map<String, dynamic>>()
            .map(
              (t) => GroupSettlementTransfer(
                fromUserId: t['fromUserId']?.toString() ?? '',
                fromDisplayName:
                    (t['fromDisplayName'] as String? ?? '').trim(),
                toUserId: t['toUserId']?.toString() ?? '',
                toDisplayName: (t['toDisplayName'] as String? ?? '').trim(),
                amount: (t['amount'] as num? ?? 0).toDouble(),
              ),
            )
            .toList();

        groups.add(
          TravelGroup(
            id: id,
            name: (g['name'] as String? ?? '').trim(),
            description: (g['description'] as String?) ?? '',
            mode: (g['mode'] as String? ?? 'PERSONAL').toUpperCase() == 'SHARED'
                ? GroupMode.shared
                : GroupMode.personal,
            inviteCode: g['inviteCode'] as String?,
            currency: (g['currency'] as String? ?? 'MYR').toUpperCase(),
            homeCurrency: (g['homeCurrency'] as String?)?.toUpperCase(),
            budgetAmount: (g['budgetAmount'] as num? ?? 0).toDouble(),
            startDate:
                DateTime.tryParse(g['startDate']?.toString() ?? '') ?? now,
            endDate: DateTime.tryParse(g['endDate']?.toString() ?? '') ?? now,
            members: members,
            transfers: transfers,
            memberCount: (g['memberCount'] as num? ?? 1).toInt(),
            isOwner: g['isOwner'] as bool? ?? true,
            updatedAt: updatedAt,
            lastTouchedAt: lastTouchedAt,
            sortOrder: sortOrder,
            isVisible: isVisible,
          ),
        );
      }

      final expenses = (data['expenses'] as List<dynamic>? ?? const [])
          .whereType<Map<String, dynamic>>()
          .map((e) {
            final parsedDate =
                DateTime.tryParse(e['date']?.toString() ?? '') ?? now;
            final rawSplits = e['splits'] as List<dynamic>? ?? const [];
            return ExpenseItem(
              id: e['id'].toString(),
              scope: (e['scope'] as String? ?? 'DAILY').toUpperCase() == 'GROUP'
                  ? ExpenseScope.group
                  : ExpenseScope.daily,
              amount: (e['amount'] as num? ?? 0).toDouble(),
              currency: (e['currency'] as String? ?? 'MYR').toUpperCase(),
              exchangeRate: (e['exchangeRate'] as num? ?? 1).toDouble(),
              baseAmount: (e['baseAmount'] as num? ?? 0).toDouble(),
              groupAmount: (e['groupAmount'] as num?)?.toDouble(),
              categoryId: e['categoryId']?.toString() ?? '',
              paymentMethodId: e['paymentMethodId']?.toString() ?? '',
              groupId: e['groupId']?.toString(),
              paidByUserId: e['paidByUserId']?.toString() ?? '',
              paidByDisplayName:
                  (e['paidByDisplayName'] as String? ?? '').trim(),
              splitMode: expenseSplitModeFromApi(
                e['splitMode'] as String? ?? 'SHARED',
              ),
              splits: rawSplits
                  .whereType<Map<String, dynamic>>()
                  .map(
                    (s) => ExpenseSplitEntry(
                      id: s['id']?.toString() ?? '',
                      userId: s['userId']?.toString() ?? '',
                      displayName: (s['displayName'] as String? ?? '').trim(),
                      shareAmount: (s['shareAmount'] as num? ?? 0).toDouble(),
                      isSettled: s['isSettled'] as bool? ?? false,
                    ),
                  )
                  .toList(),
              date: DateTime(parsedDate.year, parsedDate.month, parsedDate.day),
              title: (e['title'] as String? ?? '').trim(),
              note: (e['note'] as String?) ?? '',
            );
          })
          .toList();

      final fixedExpenses =
          (data['fixedExpenses'] as List<dynamic>? ?? const [])
              .whereType<Map<String, dynamic>>()
              .map(
                (f) => FixedExpenseItem(
                  id: f['id'].toString(),
                  categoryId: f['categoryId']?.toString() ?? '',
                  paymentMethodId: f['paymentMethodId']?.toString() ?? '',
                  title: (f['title'] as String? ?? '').trim(),
                  amount: (f['amount'] as num? ?? 0).toDouble(),
                  currency: (f['currency'] as String? ?? 'MYR').toUpperCase(),
                  dayOfMonth: (f['dayOfMonth'] as num? ?? 1).toInt(),
                  active: f['active'] as bool? ?? true,
                  note: (f['note'] as String?) ?? '',
                ),
              )
              .toList();

      final incomes = (data['incomes'] as List<dynamic>? ?? const [])
          .whereType<Map<String, dynamic>>()
          .map((i) {
            final parsedDate =
                DateTime.tryParse(i['date']?.toString() ?? '') ?? now;
            return IncomeItem(
              id: i['id'].toString(),
              title: (i['title'] as String? ?? '').trim(),
              source: (i['source'] as String? ?? '').trim(),
              amount: (i['amount'] as num? ?? 0).toDouble(),
              currency: (i['currency'] as String? ?? 'MYR').toUpperCase(),
              exchangeRate: (i['exchangeRate'] as num? ?? 1).toDouble(),
              baseAmount: (i['baseAmount'] as num? ?? 0).toDouble(),
              date: DateTime(parsedDate.year, parsedDate.month, parsedDate.day),
              note: (i['note'] as String?) ?? '',
            );
          })
          .toList();

      final revenues = <String, MonthlyRevenueEntry>{};
      final rawRevenues =
          data['monthlyRevenues'] as Map<String, dynamic>? ?? const {};
      for (final entry in rawRevenues.entries) {
        final val = entry.value;
        if (val is Map<String, dynamic>) {
          final ym = (val['yearMonth'] as String? ?? entry.key).trim();
          revenues[ym] = MonthlyRevenueEntry(
            yearMonth: ym,
            amount: (val['amount'] as num? ?? 0).toDouble(),
            note: (val['note'] as String?) ?? '',
          );
          _loadedRevenueMonths.add(ym);
        }
      }

      final rates = <String, double>{};
      final rawRates =
          data['exchangeRates'] as Map<String, dynamic>? ?? const {};
      for (final entry in rawRates.entries) {
        if (entry.value is num) {
          rates[entry.key.toUpperCase()] = (entry.value as num).toDouble();
        }
      }

      final warningMode = spendingWarningModeFromApi(
        data['spendingWarningMode'] as String? ?? 'NONE',
      );
      final warningVal = (data['spendingWarningValue'] as num?)?.toDouble();

      return base.copyWith(
        baseCurrency: (data['baseCurrency'] as String?)?.toUpperCase() ??
            base.baseCurrency,
        defaultMonthlyRevenue:
            (data['defaultMonthlyRevenue'] as num?)?.toDouble() ??
                base.defaultMonthlyRevenue,
        categories: categories,
        paymentMethods: paymentMethods,
        groups: groups,
        expenses: expenses,
        incomes: incomes,
        fixedExpenses: fixedExpenses,
        monthlyRevenues: revenues,
        spendingWarningMode: warningMode,
        spendingWarningValue: warningVal,
        clearSpendingWarningValue: warningVal == null,
        exchangeRatesBase:
            (data['exchangeRatesBase'] as String?)?.toUpperCase() ??
                base.exchangeRatesBase,
        exchangeRates: rates,
      );
    } catch (_) {
      return base;
    }
  }

  Future<void> _applyAuthSession(AuthSessionDto auth) async {
    final user = auth.user;
    if (state.userId != null && state.userId != user.id) {
      await ref.read(authSessionStorageProvider).clearSnapshot();
    }
    _appliedFixedExpenseMonths.clear();

    await ref.read(authSessionStorageProvider).saveSession(
          StoredAuthSession(
            isAuthenticated: true,
            userId: user.id,
            userName: user.displayName,
            userEmail: user.email,
            accessToken: auth.accessToken,
            refreshToken: auth.refreshToken,
          ),
        );

    state = state.copyWith(
      isAuthenticated: true,
      userId: user.id,
      userName: user.displayName,
      userEmail: user.email,
      accessToken: auth.accessToken,
      refreshToken: auth.refreshToken,
      baseCurrency: user.baseCurrency,
      defaultMonthlyRevenue: user.defaultMonthlyRevenue,
      themeMode: user.themeMode,
      locale: Locale(user.language),
      clearSyncError: true,
    );

    await _persistPreferences();
    unawaited(refreshAllData());
  }

  // ---------------------------------------------------------------------------
  // Authentication
  // ---------------------------------------------------------------------------

  Future<void> login({
    required String email,
    required String password,
  }) async {
    final auth = await _api.login(email: email, password: password);
    await _applyAuthSession(auth);
  }

  Future<void> register({
    required String displayName,
    required String email,
    required String password,
    required String baseCurrency,
    required double defaultMonthlyRevenue,
    String? idempotencyKey,
  }) async {
    final effectiveKey =
        (idempotencyKey != null && idempotencyKey.trim().isNotEmpty)
            ? idempotencyKey.trim()
            : null;

    Future<AuthSessionDto> sendRegister() => _api.register(
          email: email,
          password: password,
          displayName: displayName,
          baseCurrency: baseCurrency,
          defaultMonthlyRevenue: defaultMonthlyRevenue,
          themeMode: state.themeMode,
          language: state.locale.languageCode,
          idempotencyKey: effectiveKey,
        );

    AuthSessionDto auth;
    try {
      auth = await sendRegister();
    } on ApiException catch (e) {
      // Safe single retry when an Idempotency-Key is attached and the first
      // attempt timed out or dropped mid-flight (e.g., Cloud Run cold start
      // or mobile network switch). If the server already committed the user,
      // the idempotent replay returns a valid session instead of HTTP 409.
      if (effectiveKey != null && e.isTransientConnectionFailure) {
        await Future<void>.delayed(const Duration(milliseconds: 800));
        auth = await sendRegister();
      } else {
        rethrow;
      }
    }
    await _applyAuthSession(auth);
  }

  /// Revokes refresh token on the backend (best-effort) and clears local storage.
  Future<void> signOut() async {
    final refreshToken = state.refreshToken;
    try {
      if (state.isAuthenticated) {
        await _api.logout(refreshToken: refreshToken);
      }
    } catch (_) {
      // Clear local session even if backend is unreachable.
    }

    await ref.read(authSessionStorageProvider).clearSession();
    await ref.read(authSessionStorageProvider).clearSnapshot();
    _handleSessionExpired();
  }

  // ---------------------------------------------------------------------------
  // Full Backend Hydration & Pull-to-Refresh
  // ---------------------------------------------------------------------------

  Future<void> refreshAllData() async {
    if (!state.isAuthenticated) return;

    state = state.copyWith(isSyncing: true, clearSyncError: true);
    try {
      final selectedMonthKey = state.selectedMonthKey;
      final currentMonthKey = FinanceUiState.yearMonthKey(DateTime.now());

      // Fast path: 1 single GZIP-compressed HTTP request (/api/v1/bootstrap)
      // that also idempotently applies active fixed expenses server-side.
      final bootstrap = await _api.getBootstrap(
        month: selectedMonthKey,
        applyMonth: currentMonthKey,
      );

      late final UserProfileDto profile;
      late final List<CategoryDto> categories;
      late final List<PaymentMethodDto> methods;
      late final List<GroupDto> groupDtos;
      late final List<ExpenseItem> allExpenses;
      late final MonthlyRevenueDto monthRevenue;
      late final List<FixedExpenseDto> fixedExpenseDtos;
      late final List<IncomeDto> incomeDtos;
      late final ExchangeRatesDto? ratesDto;
      late final List<GroupSettlementDto?> groupSettlementsList;

      if (bootstrap != null) {
        _appliedFixedExpenseMonths.add(currentMonthKey);
        profile = bootstrap.profile;
        categories = bootstrap.categories;
        methods = bootstrap.paymentMethods;
        groupDtos = bootstrap.groups;
        allExpenses = [
          ...bootstrap.dailyExpenses.map(ExpenseItem.fromDto),
          ...bootstrap.groupExpenses.map(ExpenseItem.fromDto),
        ];
        monthRevenue = bootstrap.monthlyRevenue;
        fixedExpenseDtos = bootstrap.fixedExpenses;
        incomeDtos = bootstrap.incomes;
        ratesDto = bootstrap.exchangeRates;
        groupSettlementsList = groupDtos
            .map((g) => bootstrap.groupSettlements[g.id])
            .toList();
      } else {
        // Backward-compatible fallback for older backends without /bootstrap.
        final initialBaseCurrency = state.baseCurrency;

        if (!_appliedFixedExpenseMonths.contains(currentMonthKey)) {
          try {
            await _api.applyFixedExpenses(yearMonth: currentMonthKey);
            _appliedFixedExpenseMonths.add(currentMonthKey);
          } catch (_) {}
        }

        final (
          fetchedProfile,
          fetchedCategories,
          fetchedMethods,
          fetchedGroupDtos,
          dailyExpenses,
          fetchedMonthRevenue,
          fetchedFixedExpenses,
          fetchedIncomes,
          initialRatesDto,
        ) = await (
          _api.getMe(),
          _api.listCategories(),
          _api.listPaymentMethods(),
          _api.listGroups(),
          _fetchAllExpenses(usageMode: 'DAILY'),
          _api.getMonthlyRevenue(selectedMonthKey),
          _api
              .listFixedExpenses()
              .then<List<FixedExpenseDto>>((v) => v)
              .catchError((_) => const <FixedExpenseDto>[]),
          _api
              .listIncomes()
              .then<List<IncomeDto>>((v) => v)
              .catchError((_) => const <IncomeDto>[]),
          _api
              .getExchangeRates(base: initialBaseCurrency)
              .then<ExchangeRatesDto?>((v) => v)
              .catchError((_) => null),
        ).wait;

        final needRebaseRates = initialRatesDto == null ||
            fetchedProfile.baseCurrency != initialBaseCurrency;

        final (groupExpensesList, fetchedSettlements, rebasedRatesDto) =
            await (
          Future.wait(
            fetchedGroupDtos.map((g) async {
              if (g.totalSpent <= 0) return const <ExpenseDto>[];
              return _fetchAllExpenses(groupId: g.id);
            }),
          ),
          Future.wait(
            fetchedGroupDtos.map((g) async {
              if (g.mode != 'SHARED') return null;
              try {
                return await _api.getGroupSettlements(g.id);
              } catch (_) {
                return null;
              }
            }),
          ),
          needRebaseRates
              ? _api
                  .getExchangeRates(base: fetchedProfile.baseCurrency)
                  .then<ExchangeRatesDto?>((v) => v)
                  .catchError((_) => null)
              : Future<ExchangeRatesDto?>.value(initialRatesDto),
        ).wait;

        profile = fetchedProfile;
        categories = fetchedCategories;
        methods = fetchedMethods;
        groupDtos = fetchedGroupDtos;
        allExpenses = [
          ...dailyExpenses.map(ExpenseItem.fromDto),
          for (final list in groupExpensesList) ...list.map(ExpenseItem.fromDto),
        ];
        monthRevenue = fetchedMonthRevenue;
        fixedExpenseDtos = fetchedFixedExpenses;
        incomeDtos = fetchedIncomes;
        ratesDto = rebasedRatesDto ?? initialRatesDto;
        groupSettlementsList = fetchedSettlements;
      }

      final mappedGroups = <TravelGroup>[];
      for (var i = 0; i < groupDtos.length; i++) {
        final dto = groupDtos[i];
        final settlement = groupSettlementsList[i];
        mappedGroups.add(
          _mapGroupDto(
            dto,
            fallbackSortOrder: i,
            settlement: settlement,
            currentUserId: profile.id,
          ),
        );
      }

      final revenues = Map<String, MonthlyRevenueEntry>.from(state.monthlyRevenues);
      if (monthRevenue.isDefault) {
        revenues.remove(selectedMonthKey);
      } else {
        revenues[selectedMonthKey] = MonthlyRevenueEntry(
          yearMonth: monthRevenue.yearMonth,
          amount: monthRevenue.amount,
          note: monthRevenue.note,
        );
      }
      _loadedRevenueMonths.add(selectedMonthKey);

      if (!state.isAuthenticated) return;

      state = state.copyWith(
        userId: profile.id,
        userName: profile.displayName,
        userEmail: profile.email,
        baseCurrency: profile.baseCurrency,
        defaultMonthlyRevenue: profile.defaultMonthlyRevenue,
        themeMode: profile.themeMode,
        locale: Locale(profile.language),
        categories: categories.map(CategoryItem.fromDto).toList(),
        paymentMethods: methods.map(PaymentMethodItem.fromDto).toList(),
        groups: mappedGroups,
        expenses: allExpenses,
        incomes: incomeDtos.map(IncomeItem.fromDto).toList(),
        fixedExpenses: fixedExpenseDtos.map(FixedExpenseItem.fromDto).toList(),
        spendingWarningMode:
            spendingWarningModeFromApi(profile.spendingWarningMode),
        spendingWarningValue: profile.spendingWarningValue,
        clearSpendingWarningValue: profile.spendingWarningValue == null,
        monthlyRevenues: revenues,
        exchangeRatesBase: ratesDto?.base ?? profile.baseCurrency,
        exchangeRates: ratesDto?.rates ?? state.exchangeRates,
        isSyncing: false,
        clearSyncError: true,
      );

      await _persistPreferences();
      unawaited(_persistSnapshot());
    } on ApiException catch (e) {
      if (e.isUnauthorized) return;
      state = state.copyWith(isSyncing: false, syncError: e.message);
    } catch (e) {
      state = state.copyWith(isSyncing: false, syncError: e.toString());
    }
  }

  Future<List<ExpenseDto>> _fetchAllExpenses({
    String? usageMode,
    String? groupId,
  }) async {
    final results = <ExpenseDto>[];
    var page = 0;
    while (true) {
      final batch = await _api.listExpenses(
        usageMode: usageMode,
        groupId: groupId,
        page: page,
        size: 100,
      );
      results.addAll(batch.content);
      if (batch.last || batch.content.isEmpty || page >= 10) break;
      page++;
    }
    return results;
  }

  TravelGroup _mapGroupDto(
    GroupDto dto, {
    required int fallbackSortOrder,
    GroupSettlementDto? settlement,
    String? currentUserId,
  }) {
    final existingMeta = _groupUiMeta[dto.id];
    final sortOrder = existingMeta?.sortOrder ?? fallbackSortOrder;
    final isVisible = existingMeta?.isVisible ?? true;
    final lastTouchedAt = existingMeta?.lastTouchedAt ?? dto.updatedAt;

    _groupUiMeta[dto.id] = _GroupUiMeta(
      sortOrder: sortOrder,
      isVisible: isVisible,
      lastTouchedAt: lastTouchedAt,
    );

    final members = settlement != null
        ? settlement.memberBalances
            .map(
              (m) => GroupMemberSplit(
                userId: m.userId,
                name: m.userId == currentUserId
                    ? '${m.displayName} (You)'
                    : m.displayName,
                paid: m.totalPaid,
                share: m.totalShare,
                netBalance: m.netBalance,
              ),
            )
            .toList()
        : (state.groupById(dto.id)?.members ?? const <GroupMemberSplit>[]);

    final transfers = settlement != null
        ? settlement.transfers
            .map(
              (t) => GroupSettlementTransfer(
                fromUserId: t.fromUserId,
                fromDisplayName: t.fromUserId == currentUserId
                    ? '${t.fromDisplayName} (You)'
                    : t.fromDisplayName,
                toUserId: t.toUserId,
                toDisplayName: t.toUserId == currentUserId
                    ? '${t.toDisplayName} (You)'
                    : t.toDisplayName,
                amount: t.amount,
              ),
            )
            .toList()
        : (state.groupById(dto.id)?.transfers ??
            const <GroupSettlementTransfer>[]);

    return TravelGroup(
      id: dto.id,
      name: dto.name,
      description: dto.description,
      mode: dto.mode == 'SHARED' ? GroupMode.shared : GroupMode.personal,
      inviteCode: dto.inviteCode,
      currency: dto.currency,
      homeCurrency: dto.homeCurrency,
      budgetAmount: dto.budgetAmount,
      startDate: dto.startDate ?? dto.createdAt,
      endDate: dto.endDate ?? dto.createdAt.add(const Duration(days: 7)),
      members: members,
      transfers: transfers,
      memberCount: dto.memberCount,
      isOwner: dto.role == 'OWNER',
      updatedAt: dto.updatedAt,
      lastTouchedAt: lastTouchedAt,
      sortOrder: sortOrder,
      isVisible: isVisible,
    );
  }

  Future<void> _refreshGroupSettlements(String groupId) async {
    final group = state.groupById(groupId);
    if (group == null || group.mode != GroupMode.shared) return;
    try {
      final settlement = await _api.getGroupSettlements(groupId);
      final currentUserId = state.userId;
      final members = settlement.memberBalances
          .map(
            (m) => GroupMemberSplit(
              userId: m.userId,
              name: m.userId == currentUserId
                  ? '${m.displayName} (You)'
                  : m.displayName,
              paid: m.totalPaid,
              share: m.totalShare,
              netBalance: m.netBalance,
            ),
          )
          .toList();
      final transfers = settlement.transfers
          .map(
            (t) => GroupSettlementTransfer(
              fromUserId: t.fromUserId,
              fromDisplayName: t.fromUserId == currentUserId
                  ? '${t.fromDisplayName} (You)'
                  : t.fromDisplayName,
              toUserId: t.toUserId,
              toDisplayName: t.toUserId == currentUserId
                  ? '${t.toDisplayName} (You)'
                  : t.toDisplayName,
              amount: t.amount,
            ),
          )
          .toList();
      state = state.copyWith(
        groups: state.groups
            .map(
              (g) => g.id == groupId
                  ? g.copyWith(
                      members: members,
                      transfers: transfers,
                      memberCount: members.length,
                    )
                  : g,
            )
            .toList(),
      );
      unawaited(_persistSnapshot());
    } catch (_) {
      // Keep existing members if transient error occurs.
    }
  }

  Future<void> _loadMonthlyRevenueIfNeeded(String yearMonth) async {
    if (!state.isAuthenticated || _loadedRevenueMonths.contains(yearMonth)) {
      return;
    }
    try {
      final dto = await _api.getMonthlyRevenue(yearMonth);
      _loadedRevenueMonths.add(yearMonth);
      final updated =
          Map<String, MonthlyRevenueEntry>.from(state.monthlyRevenues);
      if (dto.isDefault) {
        updated.remove(yearMonth);
      } else {
        updated[yearMonth] = MonthlyRevenueEntry(
          yearMonth: dto.yearMonth,
          amount: dto.amount,
          note: dto.note,
        );
      }
      state = state.copyWith(monthlyRevenues: updated);
    } catch (_) {
      // Fallback safely to default monthly revenue on transient network issue.
    }
  }

  // ---------------------------------------------------------------------------
  // User Profile & App Preferences
  // ---------------------------------------------------------------------------

  Future<void> setThemeMode(ThemeMode mode) async {
    state = state.copyWith(themeMode: mode);
    await _persistPreferences();
    if (state.isAuthenticated) {
      try {
        await _api.updateMe(themeMode: mode);
      } catch (_) {
        // Local preference already updated; will reconcile on next sync.
      }
    }
  }

  Future<void> setLocale(Locale locale) async {
    state = state.copyWith(locale: locale);
    await _persistPreferences();
    if (state.isAuthenticated) {
      try {
        await _api.updateMe(language: locale.languageCode);
      } catch (_) {
        // Local preference already updated.
      }
    }
  }

  Future<void> setBaseCurrency(String currency) async {
    final normalized = currency.trim().toUpperCase();
    final previous = state.baseCurrency;
    state = state.copyWith(baseCurrency: normalized);
    await _persistPreferences();
    if (!state.isAuthenticated) return;

    try {
      final updated = await _api.updateMe(baseCurrency: normalized);
      ExchangeRatesDto? ratesDto;
      try {
        ratesDto = await _api.getExchangeRates(base: updated.baseCurrency);
      } catch (_) {}
      state = state.copyWith(
        baseCurrency: updated.baseCurrency,
        exchangeRatesBase: ratesDto?.base ?? updated.baseCurrency,
        exchangeRates: ratesDto?.rates ?? state.exchangeRates,
      );
      await _persistPreferences();
    } catch (_) {
      state = state.copyWith(baseCurrency: previous);
      await _persistPreferences();
      rethrow;
    }
  }

  /// Refreshes latest exchange rates & newly added currencies from backend.
  Future<void> refreshExchangeRates() async {
    if (!state.isAuthenticated) return;
    try {
      final ratesDto = await _api.getExchangeRates(base: state.baseCurrency);
      state = state.copyWith(
        exchangeRatesBase: ratesDto.base,
        exchangeRates: ratesDto.rates,
      );
    } catch (_) {
      // Keep cached rates if temporarily offline.
    }
  }

  Future<void> setDefaultMonthlyRevenue(double amount) async {
    final safeAmount = amount < 0 ? 0.0 : amount;
    final previousDefault = state.defaultMonthlyRevenue;
    final now = DateTime.now();
    final currentMonthKey = FinanceUiState.yearMonthKey(
      DateTime(now.year, now.month, 1),
    );

    if (state.isAuthenticated) {
      final updated = await _api.updateMe(defaultMonthlyRevenue: safeAmount);
      final updatedRevenues =
          Map<String, MonthlyRevenueEntry>.from(state.monthlyRevenues);
      if (previousDefault != updated.defaultMonthlyRevenue) {
        // Preserve already-known past months locally at the previous default
        // and invalidate cached past-month fetches so server snapshots load cleanly.
        for (final exp in state.expenses) {
          if (exp.scope != ExpenseScope.daily) continue;
          final key = FinanceUiState.yearMonthKey(exp.date);
          if (key.compareTo(currentMonthKey) < 0 &&
              !updatedRevenues.containsKey(key)) {
            updatedRevenues[key] = MonthlyRevenueEntry(
              yearMonth: key,
              amount: previousDefault,
            );
          }
        }
        _loadedRevenueMonths
            .removeWhere((monthKey) => monthKey.compareTo(currentMonthKey) < 0);
      }
      state = state.copyWith(
        defaultMonthlyRevenue: updated.defaultMonthlyRevenue,
        monthlyRevenues: updatedRevenues,
      );
    } else {
      state = state.copyWith(defaultMonthlyRevenue: safeAmount);
    }
    await _persistPreferences();
  }

  // ---------------------------------------------------------------------------
  // Monthly Revenue Overrides
  // ---------------------------------------------------------------------------

  Future<void> setMonthlyRevenueOverride(
    String yearMonth,
    double amount, {
    String note = '',
  }) async {
    final dto = await _api.upsertMonthlyRevenue(
      yearMonth: yearMonth,
      amount: amount < 0 ? 0.0 : amount,
      note: note,
    );
    _loadedRevenueMonths.add(yearMonth);
    final updated = Map<String, MonthlyRevenueEntry>.from(state.monthlyRevenues);
    updated[yearMonth] = MonthlyRevenueEntry(
      yearMonth: dto.yearMonth,
      amount: dto.amount,
      note: dto.note,
    );
    state = state.copyWith(monthlyRevenues: updated);
  }

  Future<void> clearMonthlyRevenueOverride(String yearMonth) async {
    await _api.deleteMonthlyRevenue(yearMonth);
    _loadedRevenueMonths.add(yearMonth);
    final updated = Map<String, MonthlyRevenueEntry>.from(state.monthlyRevenues)
      ..remove(yearMonth);
    state = state.copyWith(monthlyRevenues: updated);
  }

  void shiftMonth(int monthDelta) {
    final current = state.selectedMonth;
    selectMonth(DateTime(current.year, current.month + monthDelta, 1));
  }

  void selectMonth(DateTime targetMonth) {
    final normalized = DateTime(targetMonth.year, targetMonth.month, 1);
    state = state.copyWith(selectedMonth: normalized);
    unawaited(
      _loadMonthlyRevenueIfNeeded(FinanceUiState.yearMonthKey(normalized)),
    );
  }

  // ---------------------------------------------------------------------------
  // Expenses (Daily Spending & Travel Group Spending)
  // ---------------------------------------------------------------------------

  Future<void> addExpense({
    required ExpenseScope scope,
    required double amount,
    required String currency,
    required double exchangeRate,
    required String categoryId,
    required String paymentMethodId,
    String? groupId,
    required DateTime date,
    String title = '',
    required String note,
    ExpenseSplitMode splitMode = ExpenseSplitMode.shared,
    List<ExpenseSplitInput>? splits,
  }) async {
    final dto = await _api.createExpense(
      usageMode: scope == ExpenseScope.group ? 'GROUP' : 'DAILY',
      groupId: scope == ExpenseScope.group ? groupId : null,
      categoryId: categoryId,
      paymentMethodId: paymentMethodId,
      amount: amount,
      currency: currency,
      exchangeRate: currency == state.baseCurrency ? null : exchangeRate,
      expenseDate: date,
      title: title,
      note: note,
      splitMode: scope == ExpenseScope.group
          ? expenseSplitModeToApi(splitMode)
          : null,
      splits: scope == ExpenseScope.group && splitMode == ExpenseSplitMode.shared
          ? splits
          : null,
    );

    final created = ExpenseItem.fromDto(dto);
    final now = _nextTimestamp();
    state = state.copyWith(
      expenses: [created, ...state.expenses],
      groups: scope == ExpenseScope.group && groupId != null
          ? state.groups
              .map((g) => g.id == groupId ? g.copyWith(updatedAt: now) : g)
              .toList()
          : state.groups,
    );

    if (scope == ExpenseScope.group && groupId != null) {
      await _refreshGroupSettlements(groupId);
    } else {
      unawaited(_persistSnapshot());
    }
  }

  Future<void> updateExpense({
    required String id,
    required ExpenseScope scope,
    required double amount,
    required String currency,
    required double exchangeRate,
    required String categoryId,
    required String paymentMethodId,
    String? groupId,
    required DateTime date,
    String title = '',
    required String note,
    ExpenseSplitMode splitMode = ExpenseSplitMode.shared,
    List<ExpenseSplitInput>? splits,
  }) async {
    final previousGroupId = state.expenseById(id)?.groupId;

    final dto = await _api.updateExpense(
      id: id,
      usageMode: scope == ExpenseScope.group ? 'GROUP' : 'DAILY',
      groupId: scope == ExpenseScope.group ? groupId : null,
      categoryId: categoryId,
      paymentMethodId: paymentMethodId,
      amount: amount,
      currency: currency,
      exchangeRate: currency == state.baseCurrency ? null : exchangeRate,
      expenseDate: date,
      title: title,
      note: note,
      splitMode: scope == ExpenseScope.group
          ? expenseSplitModeToApi(splitMode)
          : null,
      splits: scope == ExpenseScope.group && splitMode == ExpenseSplitMode.shared
          ? splits
          : null,
    );

    final updatedItem = ExpenseItem.fromDto(dto);
    final affectedGroupIds = <String>{
      ?previousGroupId,
      if (scope == ExpenseScope.group && groupId != null) groupId,
    };
    final now = _nextTimestamp();

    state = state.copyWith(
      expenses: state.expenses
          .map((e) => e.id == id ? updatedItem : e)
          .toList(),
      groups: affectedGroupIds.isEmpty
          ? state.groups
          : state.groups
              .map(
                (g) => affectedGroupIds.contains(g.id)
                    ? g.copyWith(updatedAt: now)
                    : g,
              )
              .toList(),
    );

    for (final gid in affectedGroupIds) {
      await _refreshGroupSettlements(gid);
    }
  }

  Future<void> deleteExpense(String id) async {
    final existing = state.expenseById(id);
    await _api.deleteExpense(id);

    final affectedGroupId = existing?.groupId;
    final now = _nextTimestamp();

    state = state.copyWith(
      expenses: state.expenses.where((e) => e.id != id).toList(),
      groups: affectedGroupId == null
          ? state.groups
          : state.groups
              .map(
                (g) => g.id == affectedGroupId
                    ? g.copyWith(updatedAt: now)
                    : g,
              )
              .toList(),
    );

    if (affectedGroupId != null) {
      await _refreshGroupSettlements(affectedGroupId);
    }
  }

  // ---------------------------------------------------------------------------
  // Spending Warning Threshold & Fixed Monthly Spending
  // ---------------------------------------------------------------------------

  Future<void> setSpendingWarning({
    required SpendingWarningMode mode,
    double? value,
  }) async {
    final previousMode = state.spendingWarningMode;
    final previousValue = state.spendingWarningValue;
    final normalizedValue = mode == SpendingWarningMode.none ? null : value;

    state = state.copyWith(
      spendingWarningMode: mode,
      spendingWarningValue: normalizedValue,
      clearSpendingWarningValue: normalizedValue == null,
    );

    try {
      final updated = await _api.updateMe(
        spendingWarningMode: spendingWarningModeToApi(mode),
        spendingWarningValue: normalizedValue,
      );
      state = state.copyWith(
        spendingWarningMode:
            spendingWarningModeFromApi(updated.spendingWarningMode),
        spendingWarningValue: updated.spendingWarningValue,
        clearSpendingWarningValue: updated.spendingWarningValue == null,
      );
    } catch (_) {
      state = state.copyWith(
        spendingWarningMode: previousMode,
        spendingWarningValue: previousValue,
        clearSpendingWarningValue: previousValue == null,
      );
      rethrow;
    }
  }

  Future<void> addFixedExpense({
    required String categoryId,
    required String paymentMethodId,
    required String title,
    required double amount,
    required String currency,
    required int dayOfMonth,
    bool active = true,
    String note = '',
  }) async {
    final dto = await _api.createFixedExpense(
      categoryId: categoryId,
      paymentMethodId: paymentMethodId,
      title: title,
      amount: amount,
      currency: currency,
      dayOfMonth: dayOfMonth,
      active: active,
      note: note,
    );
    state = state.copyWith(
      fixedExpenses: [FixedExpenseItem.fromDto(dto), ...state.fixedExpenses],
    );
    if (dto.active) {
      // Refresh daily expenses so the auto-applied current-month expense appears immediately.
      final dailyDtos = await _fetchAllExpenses(usageMode: 'DAILY');
      final groupExpenses =
          state.expenses.where((e) => e.scope == ExpenseScope.group).toList();
      state = state.copyWith(
        expenses: [
          ...dailyDtos.map(ExpenseItem.fromDto),
          ...groupExpenses,
        ],
      );
    }
  }

  Future<void> updateFixedExpense({
    required String id,
    String? categoryId,
    String? paymentMethodId,
    String? title,
    double? amount,
    String? currency,
    int? dayOfMonth,
    bool? active,
    String? note,
  }) async {
    final dto = await _api.updateFixedExpense(
      id: id,
      categoryId: categoryId,
      paymentMethodId: paymentMethodId,
      title: title,
      amount: amount,
      currency: currency,
      dayOfMonth: dayOfMonth,
      active: active,
      note: note,
    );
    final updatedItem = FixedExpenseItem.fromDto(dto);
    state = state.copyWith(
      fixedExpenses: state.fixedExpenses
          .map((f) => f.id == id ? updatedItem : f)
          .toList(),
    );
  }

  Future<void> deleteFixedExpense(String id) async {
    await _api.deleteFixedExpense(id);
    state = state.copyWith(
      fixedExpenses: state.fixedExpenses.where((f) => f.id != id).toList(),
    );
  }

  // ---------------------------------------------------------------------------
  // Extra / Part-time / Freelance Income CRUD
  // ---------------------------------------------------------------------------

  Future<void> addIncome({
    required String title,
    String source = '',
    required double amount,
    required String currency,
    double? exchangeRate,
    required DateTime date,
    String note = '',
  }) async {
    final dto = await _api.createIncome(
      title: title,
      source: source,
      amount: amount,
      currency: currency,
      exchangeRate: currency == state.baseCurrency ? null : exchangeRate,
      incomeDate: date,
      note: note,
    );
    state = state.copyWith(
      incomes: [IncomeItem.fromDto(dto), ...state.incomes],
    );
  }

  Future<void> updateIncome({
    required String id,
    required String title,
    String source = '',
    required double amount,
    required String currency,
    double? exchangeRate,
    required DateTime date,
    String note = '',
  }) async {
    final dto = await _api.updateIncome(
      id: id,
      title: title,
      source: source,
      amount: amount,
      currency: currency,
      exchangeRate: currency == state.baseCurrency ? null : exchangeRate,
      incomeDate: date,
      note: note,
    );
    final updated = IncomeItem.fromDto(dto);
    state = state.copyWith(
      incomes: state.incomes.map((i) => i.id == id ? updated : i).toList(),
    );
  }

  Future<void> deleteIncome(String id) async {
    await _api.deleteIncome(id);
    state = state.copyWith(
      incomes: state.incomes.where((i) => i.id != id).toList(),
    );
  }

  // ---------------------------------------------------------------------------
  // Spending Categories CRUD
  // ---------------------------------------------------------------------------

  Future<void> addCategory({
    required String name,
    required IconData icon,
    required Color color,
  }) async {
    final dto = await _api.createCategory(name: name, icon: icon, color: color);
    state = state.copyWith(
      categories: [...state.categories, CategoryItem.fromDto(dto)],
    );
  }

  Future<void> updateCategory({
    required String id,
    required String name,
    required IconData icon,
    required Color color,
  }) async {
    final dto = await _api.updateCategory(
      id: id,
      name: name,
      icon: icon,
      color: color,
    );
    final updatedItem = CategoryItem.fromDto(dto);
    state = state.copyWith(
      categories: state.categories
          .map((c) => c.id == id ? updatedItem : c)
          .toList(),
    );
  }

  Future<void> deleteCategory(String id) async {
    final target = state.categoryById(id);
    if (target == null || target.isSystem) return;
    await _api.deleteCategory(id);
    state = state.copyWith(
      categories: state.categories.where((c) => c.id != id).toList(),
    );
  }

  // ---------------------------------------------------------------------------
  // Payment Methods CRUD (selection tags only; no balances or transfers)
  // ---------------------------------------------------------------------------

  Future<void> addPaymentMethod({
    required String name,
    required IconData icon,
  }) async {
    final dto = await _api.createPaymentMethod(name: name, icon: icon);
    state = state.copyWith(
      paymentMethods: [...state.paymentMethods, PaymentMethodItem.fromDto(dto)],
    );
  }

  Future<void> updatePaymentMethod({
    required String id,
    required String name,
    required IconData icon,
  }) async {
    final dto = await _api.updatePaymentMethod(
      id: id,
      name: name,
      icon: icon,
    );
    final updatedItem = PaymentMethodItem.fromDto(dto);
    state = state.copyWith(
      paymentMethods: state.paymentMethods
          .map((pm) => pm.id == id ? updatedItem : pm)
          .toList(),
    );
  }

  Future<void> deletePaymentMethod(String id) async {
    final target = state.paymentMethodById(id);
    if (target == null || target.isSystem) return;
    await _api.deletePaymentMethod(id);
    state = state.copyWith(
      paymentMethods: state.paymentMethods.where((pm) => pm.id != id).toList(),
    );
  }

  // ---------------------------------------------------------------------------
  // Travel / Special-Situation Groups
  // ---------------------------------------------------------------------------

  Future<void> addGroup({
    required String name,
    required String description,
    required GroupMode mode,
    required String currency,
    String? homeCurrency,
    required double budgetAmount,
  }) async {
    final now = _nextTimestamp();
    final dto = await _api.createGroup(
      name: name,
      description: description,
      mode: mode == GroupMode.shared ? 'SHARED' : 'PERSONAL',
      currency: currency,
      homeCurrency: homeCurrency,
      budgetAmount: budgetAmount,
      startDate: now,
      endDate: now.add(const Duration(days: 7)),
    );

    // Shift existing manual sort orders down so the new group appears first cleanly.
    final shiftedExisting = <TravelGroup>[];
    for (final g in state.groups) {
      final shifted = g.copyWith(sortOrder: g.sortOrder + 1);
      _groupUiMeta[g.id] = _GroupUiMeta(
        sortOrder: shifted.sortOrder,
        isVisible: shifted.isVisible,
        lastTouchedAt: shifted.lastTouchedAt,
      );
      shiftedExisting.add(shifted);
    }

    _groupUiMeta[dto.id] = _GroupUiMeta(
      sortOrder: 0,
      isVisible: true,
      lastTouchedAt: now,
    );

    GroupSettlementDto? settlement;
    if (dto.mode == 'SHARED') {
      try {
        settlement = await _api.getGroupSettlements(dto.id);
      } catch (_) {}
    }

    final created = _mapGroupDto(
      dto,
      fallbackSortOrder: 0,
      settlement: settlement,
      currentUserId: state.userId,
    );
    state = state.copyWith(groups: [created, ...shiftedExisting]);
  }

  Future<void> updateGroup({
    required String id,
    required String name,
    required String description,
    required GroupMode mode,
    required String currency,
    String? homeCurrency,
    required double budgetAmount,
  }) async {
    final existing = state.groupById(id);
    if (existing == null) return;

    final dto = await _api.updateGroup(
      id: id,
      name: name,
      description: description,
      mode: mode == GroupMode.shared ? 'SHARED' : 'PERSONAL',
      currency: currency,
      homeCurrency: homeCurrency,
      budgetAmount: budgetAmount,
    );

    GroupSettlementDto? settlement;
    if (dto.mode == 'SHARED') {
      try {
        settlement = await _api.getGroupSettlements(dto.id);
      } catch (_) {}
    }

    final updated = _mapGroupDto(
      dto,
      fallbackSortOrder: existing.sortOrder,
      settlement: settlement,
      currentUserId: state.userId,
    );

    final updatedExpenses = existing.currency == updated.currency
        ? state.expenses
        : state.expenses.map((e) {
            if (e.scope != ExpenseScope.group || e.groupId != id) return e;
            return ExpenseItem(
              id: e.id,
              scope: e.scope,
              amount: e.amount,
              currency: e.currency,
              exchangeRate: e.exchangeRate,
              baseAmount: e.baseAmount,
              groupAmount:
                  e.amount * state.rateBetween(e.currency, updated.currency),
              categoryId: e.categoryId,
              paymentMethodId: e.paymentMethodId,
              groupId: e.groupId,
              paidByUserId: e.paidByUserId,
              paidByDisplayName: e.paidByDisplayName,
              splitMode: e.splitMode,
              splits: e.splits,
              date: e.date,
              title: e.title,
              note: e.note,
              categorySnapshot: e.categorySnapshot,
              paymentMethodSnapshot: e.paymentMethodSnapshot,
            );
          }).toList();

    state = state.copyWith(
      groups: state.groups.map((g) => g.id == id ? updated : g).toList(),
      expenses: updatedExpenses,
    );
  }

  /// Deletes a travel/event group and its scoped group expenses only.
  /// Daily Spending records and Monthly View totals remain strictly untouched.
  Future<void> deleteGroup(String groupId) async {
    await _api.deleteGroup(groupId);
    _groupUiMeta.remove(groupId);

    final remaining = state.groupsInCustomOrder
        .where((g) => g.id != groupId)
        .toList();
    final reindexed = <TravelGroup>[];
    for (var i = 0; i < remaining.length; i++) {
      final item = remaining[i].copyWith(sortOrder: i);
      _groupUiMeta[item.id] = _GroupUiMeta(
        sortOrder: i,
        isVisible: item.isVisible,
        lastTouchedAt: item.lastTouchedAt,
      );
      reindexed.add(item);
    }

    final remainingExpenses = state.expenses
        .where((e) => !(e.scope == ExpenseScope.group && e.groupId == groupId))
        .toList();
    state = state.copyWith(
      groups: reindexed,
      expenses: remainingExpenses,
    );
  }

  Future<void> regenerateInviteCode(String groupId) async {
    final existing = state.groupById(groupId);
    if (existing == null || existing.mode != GroupMode.shared) return;

    final dto = await _api.regenerateInviteCode(groupId);
    final updated = existing.copyWith(
      inviteCode: dto.inviteCode,
      updatedAt: dto.updatedAt,
    );
    state = state.copyWith(
      groups: state.groups.map((g) => g.id == groupId ? updated : g).toList(),
    );
  }

  Future<JoinGroupResult> joinGroupByInviteCode(String rawCode) async {
    final code = rawCode.trim();
    if (code.isEmpty) return JoinGroupResult.notFound;

    try {
      final dto = await _api.joinGroup(code);
      final now = _nextTimestamp();

      final shiftedExisting = <TravelGroup>[];
      for (final g in state.groups) {
        final shifted = g.copyWith(sortOrder: g.sortOrder + 1);
        _groupUiMeta[g.id] = _GroupUiMeta(
          sortOrder: shifted.sortOrder,
          isVisible: shifted.isVisible,
          lastTouchedAt: shifted.lastTouchedAt,
        );
        shiftedExisting.add(shifted);
      }

      _groupUiMeta[dto.id] = _GroupUiMeta(
        sortOrder: 0,
        isVisible: true,
        lastTouchedAt: now,
      );

      final groupExpenses = await _fetchAllExpenses(groupId: dto.id);
      GroupSettlementDto? settlement;
      try {
        settlement = await _api.getGroupSettlements(dto.id);
      } catch (_) {}

      final joined = _mapGroupDto(
        dto,
        fallbackSortOrder: 0,
        settlement: settlement,
        currentUserId: state.userId,
      );

      final existingExpenseIds = state.expenses.map((e) => e.id).toSet();
      final newExpenses = groupExpenses
          .map(ExpenseItem.fromDto)
          .where((e) => !existingExpenseIds.contains(e.id))
          .toList();

      state = state.copyWith(
        groups: [joined, ...shiftedExisting],
        expenses: [...newExpenses, ...state.expenses],
      );
      return JoinGroupResult.joined;
    } on ApiException catch (e) {
      if (e.isConflict) return JoinGroupResult.alreadyMember;
      if (e.isNotFound) return JoinGroupResult.notFound;
      rethrow;
    }
  }

  // ---------------------------------------------------------------------------
  // Device-Local Group Sort, Custom Sequence & Visibility Controls
  // ---------------------------------------------------------------------------

  void touchGroup(String groupId) {
    final now = _nextTimestamp();
    final updated = state.groups.map((g) {
      if (g.id != groupId) return g;
      final next = g.copyWith(lastTouchedAt: now);
      _groupUiMeta[groupId] = _GroupUiMeta(
        sortOrder: next.sortOrder,
        isVisible: next.isVisible,
        lastTouchedAt: now,
      );
      return next;
    }).toList();
    state = state.copyWith(groups: updated);
  }

  void setGroupSortMode(GroupSortMode mode) {
    state = state.copyWith(groupSortMode: mode);
  }

  void setGroupModeFilter(GroupModeFilter filter) {
    state = state.copyWith(groupModeFilter: filter);
  }

  void setShowHiddenGroups(bool show) {
    state = state.copyWith(showHiddenGroups: show);
  }

  void setGroupVisibility(String groupId, bool isVisible) {
    final updated = state.groups.map((g) {
      if (g.id != groupId) return g;
      final next = g.copyWith(isVisible: isVisible);
      _groupUiMeta[groupId] = _GroupUiMeta(
        sortOrder: next.sortOrder,
        isVisible: isVisible,
        lastTouchedAt: next.lastTouchedAt,
      );
      return next;
    }).toList();
    state = state.copyWith(groups: updated);
  }

  void showAllGroups() {
    final updated = <TravelGroup>[];
    for (final g in state.groups) {
      final next = g.copyWith(isVisible: true);
      _groupUiMeta[g.id] = _GroupUiMeta(
        sortOrder: next.sortOrder,
        isVisible: true,
        lastTouchedAt: next.lastTouchedAt,
      );
      updated.add(next);
    }
    state = state.copyWith(
      groups: updated,
      groupModeFilter: GroupModeFilter.all,
      showHiddenGroups: false,
    );
  }

  void reorderGroups(int oldIndex, int newIndex) {
    final ordered = state.groupsInCustomOrder;
    if (oldIndex < 0 || oldIndex >= ordered.length) return;
    final targetIndex = newIndex.clamp(0, ordered.length - 1);
    if (oldIndex == targetIndex) return;

    final moved = ordered.removeAt(oldIndex);
    ordered.insert(targetIndex, moved);

    final reindexed = <TravelGroup>[];
    for (var i = 0; i < ordered.length; i++) {
      final next = ordered[i].copyWith(sortOrder: i);
      _groupUiMeta[next.id] = _GroupUiMeta(
        sortOrder: i,
        isVisible: next.isVisible,
        lastTouchedAt: next.lastTouchedAt,
      );
      reindexed.add(next);
    }
    state = state.copyWith(
      groups: reindexed,
      groupSortMode: GroupSortMode.customOrder,
    );
  }

  Future<void> updateDisplayName(String displayName) async {
    final trimmed = displayName.trim();
    if (trimmed.isEmpty) return;
    final updated = await _api.updateMe(displayName: trimmed);
    state = state.copyWith(userName: updated.displayName);
    await ref.read(authSessionStorageProvider).saveSession(
          StoredAuthSession(
            isAuthenticated: state.isAuthenticated,
            userId: state.userId,
            userName: updated.displayName,
            userEmail: state.userEmail,
            accessToken: state.accessToken,
            refreshToken: state.refreshToken,
          ),
        );
  }

  Future<void> changePassword({
    required String currentPassword,
    required String newPassword,
  }) {
    return _api.changePassword(
      currentPassword: currentPassword,
      newPassword: newPassword,
    );
  }

  Future<void> leaveGroup(String groupId) async {
    final uid = state.userId;
    if (uid == null || uid.isEmpty) return;
    await _api.removeOrLeaveGroupMember(groupId: groupId, userId: uid);
    _groupUiMeta.remove(groupId);
    state = state.copyWith(
      groups: state.groups.where((g) => g.id != groupId).toList(),
      expenses: state.expenses
          .where((e) => !(e.scope == ExpenseScope.group && e.groupId == groupId))
          .toList(),
    );
    unawaited(_persistSnapshot());
  }

  Future<void> removeGroupMember({
    required String groupId,
    required String userId,
  }) async {
    await _api.removeOrLeaveGroupMember(groupId: groupId, userId: userId);
    await _refreshGroupSettlements(groupId);
  }

  Future<void> toggleExpenseMemberSettled({
    required String groupId,
    required String expenseId,
    required String userId,
    required bool settled,
  }) async {
    final updatedSplits = await _api.settleExpenseMember(
      groupId: groupId,
      expenseId: expenseId,
      userId: userId,
      settled: settled,
    );
    final entries = updatedSplits.map(ExpenseSplitEntry.fromDto).toList();
    state = state.copyWith(
      expenses: state.expenses.map((e) {
        if (e.id != expenseId) return e;
        return ExpenseItem(
          id: e.id,
          scope: e.scope,
          amount: e.amount,
          currency: e.currency,
          exchangeRate: e.exchangeRate,
          baseAmount: e.baseAmount,
          groupAmount: e.groupAmount,
          categoryId: e.categoryId,
          paymentMethodId: e.paymentMethodId,
          groupId: e.groupId,
          paidByUserId: e.paidByUserId,
          paidByDisplayName: e.paidByDisplayName,
          splitMode: e.splitMode,
          splits: entries,
          date: e.date,
          title: e.title,
          note: e.note,
          categorySnapshot: e.categorySnapshot,
          paymentMethodSnapshot: e.paymentMethodSnapshot,
        );
      }).toList(),
    );
    await _refreshGroupSettlements(groupId);
  }

  void moveGroupBy(String groupId, int delta) {
    final ordered = state.groupsInCustomOrder;
    final currentIndex = ordered.indexWhere((g) => g.id == groupId);
    if (currentIndex == -1) return;
    final targetIndex = (currentIndex + delta).clamp(0, ordered.length - 1);
    if (targetIndex == currentIndex) return;

    final moved = ordered.removeAt(currentIndex);
    ordered.insert(targetIndex, moved);

    final reindexed = <TravelGroup>[];
    for (var i = 0; i < ordered.length; i++) {
      final next = ordered[i].copyWith(sortOrder: i);
      _groupUiMeta[next.id] = _GroupUiMeta(
        sortOrder: i,
        isVisible: next.isVisible,
        lastTouchedAt: next.lastTouchedAt,
      );
      reindexed.add(next);
    }
    state = state.copyWith(
      groups: reindexed,
      groupSortMode: GroupSortMode.customOrder,
    );
  }
}

final financeUiProvider = NotifierProvider<FinanceUiNotifier, FinanceUiState>(
  FinanceUiNotifier.new,
);
