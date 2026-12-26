import 'dart:async';
import 'dart:math';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import '../storage/auth_session_storage.dart';
import '../utils/currency_formatter.dart';

/// Strictly separates everyday spending (feeds Monthly View) from Travel/Event Groups.
enum ExpenseScope { daily, group }

enum GroupMode { personal, shared }

enum GroupSortMode { latestUpdated, lastTouched, customOrder }

enum GroupModeFilter { all, personal, shared }

enum JoinGroupResult { joined, alreadyMember, notFound }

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
    required this.name,
    required this.paid,
    required this.share,
  });

  final String name;
  final double paid;
  final double share;

  double get netBalance => paid - share;
}

class TravelGroup {
  const TravelGroup({
    required this.id,
    required this.name,
    required this.description,
    required this.mode,
    this.inviteCode,
    required this.currency,
    required this.budgetAmount,
    required this.startDate,
    required this.endDate,
    this.members = const [],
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
  final double budgetAmount;
  final DateTime startDate;
  final DateTime endDate;
  final List<GroupMemberSplit> members;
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
    double? budgetAmount,
    List<GroupMemberSplit>? members,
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
      budgetAmount: budgetAmount ?? this.budgetAmount,
      startDate: startDate,
      endDate: endDate,
      members: members ?? this.members,
      updatedAt: updatedAt ?? this.updatedAt,
      lastTouchedAt: lastTouchedAt ?? this.lastTouchedAt,
      sortOrder: sortOrder ?? this.sortOrder,
      isVisible: isVisible ?? this.isVisible,
    );
  }
}

/// Unified spending record for Daily Spending (`daily`) and Travel Group Spending (`group`).
/// Persists original `amount` + `currency`, locked `exchangeRate`, and home `baseAmount`
/// so historical totals never drift.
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
    required this.date,
    required this.note,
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
  final DateTime date;
  final String note;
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

class FinanceUiState {
  const FinanceUiState({
    required this.isAuthenticated,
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
    this.groupSortMode = GroupSortMode.latestUpdated,
    this.groupModeFilter = GroupModeFilter.all,
    this.showHiddenGroups = false,
  });

  final bool isAuthenticated;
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
  final GroupSortMode groupSortMode;
  final GroupModeFilter groupModeFilter;
  final bool showHiddenGroups;

  FinanceUiState copyWith({
    bool? isAuthenticated,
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
    GroupSortMode? groupSortMode,
    GroupModeFilter? groupModeFilter,
    bool? showHiddenGroups,
  }) {
    return FinanceUiState(
      isAuthenticated: isAuthenticated ?? this.isAuthenticated,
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

  /// Effective monthly revenue: per-month override if present, else user default.
  double get monthlyRevenue =>
      selectedMonthRevenueOverride?.amount ?? defaultMonthlyRevenue;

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

  /// Aggregated daily spending by category for the selected month, sorted highest first.
  List<CategoryBreakdownEntry> get dailyCategoryBreakdown {
    final total = monthlyDailySpending;
    final totalsByCat = <String, double>{};
    final countsByCat = <String, int>{};

    for (final e in dailyExpensesInSelectedMonth) {
      totalsByCat[e.categoryId] = (totalsByCat[e.categoryId] ?? 0) + e.baseAmount;
      countsByCat[e.categoryId] = (countsByCat[e.categoryId] ?? 0) + 1;
    }

    final entries = <CategoryBreakdownEntry>[];
    for (final entry in totalsByCat.entries) {
      final cat = categoryById(entry.key) ??
          const CategoryItem(
            id: 'cat_other',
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

  /// Total spent in a group denominated in the group's own currency (e.g., SGD / JPY).
  double spentForGroup(TravelGroup group) {
    return expensesForGroup(group.id).fold(0.0, (sum, e) {
      final inGroupCurrency = e.groupAmount ??
          (e.amount * CurrencyFormatter.estimateRate(e.currency, group.currency));
      return sum + inGroupCurrency;
    });
  }

  /// Total spent in a group denominated in the user's home currency (e.g., MYR),
  /// using each transaction's locked `baseAmount`.
  double spentForGroupInHomeCurrency(TravelGroup group) {
    return expensesForGroup(group.id)
        .fold(0.0, (sum, e) => sum + e.baseAmount);
  }

  /// Group starting budget estimated in the user's home currency.
  double budgetForGroupInHomeCurrency(TravelGroup group) {
    return group.budgetAmount *
        CurrencyFormatter.estimateRate(group.currency, baseCurrency);
  }

  CategoryItem? categoryById(String id) {
    for (final c in categories) {
      if (c.id == id) return c;
    }
    return null;
  }

  PaymentMethodItem? paymentMethodById(String id) {
    for (final pm in paymentMethods) {
      if (pm.id == id) return pm;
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

/// Interactive in-memory state notifier aligned with the project scope
/// (Monthly Revenue, Daily Spending + Category Drill-Down, Custom Categories/Payment Methods,
/// Travel Groups with Invitation Codes & Currency Exchange).
class FinanceUiNotifier extends Notifier<FinanceUiState> {
  final _random = Random();

  /// Returns a strictly monotonic timestamp so rapid consecutive edits/opens
  /// (and fast widget tests) always preserve deterministic ordering.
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

  List<TravelGroup> _bumpGroupUpdatedAt(
    List<TravelGroup> current,
    Set<String> groupIds,
    DateTime timestamp,
  ) {
    if (groupIds.isEmpty) return current;
    return current.map((g) {
      if (!groupIds.contains(g.id)) return g;
      return g.copyWith(updatedAt: timestamp);
    }).toList();
  }

  /// Joinable demo shared groups keyed by 6-digit invitation number so the
  /// Join-by-Code flow can be tested offline before backend API wiring.
  Map<String, TravelGroup> _demoJoinableGroups(DateTime now) => {
        '739204': TravelGroup(
          id: 'grp_bangkok_shared',
          name: 'Bangkok Food Trip',
          description: 'Weekend street food & night markets with friends',
          mode: GroupMode.shared,
          inviteCode: '739204',
          currency: 'THB',
          budgetAmount: 25000,
          startDate: now.add(const Duration(days: 5)),
          endDate: now.add(const Duration(days: 9)),
          updatedAt: now,
          lastTouchedAt: now,
          sortOrder: 0,
          isVisible: true,
          members: [
            const GroupMemberSplit(name: 'Darren', paid: 6200, share: 3100),
            const GroupMemberSplit(name: 'Chloe', paid: 3100, share: 3100),
            GroupMemberSplit(name: '${state.userName} (You)', paid: 0, share: 0),
          ],
        ),
      };

  @override
  FinanceUiState build() {
    final now = DateTime.now();
    final bootstrap = ref.watch(appBootstrapDataProvider);
    final storedSession = bootstrap?.session;
    final storedPrefs = bootstrap?.preferences;

    // Real app launches (`main.dart`) always pass `appBootstrapDataProvider`:
    // stay signed in when a valid session exists on disk, or open Login when none exists.
    // Isolated widget tests without bootstrap keep demo-authenticated default.
    final initialAuth =
        bootstrap == null ? true : (storedSession?.isAuthenticated ?? false);

    return FinanceUiState(
      isAuthenticated: initialAuth,
      userName: storedSession?.userName ?? 'Jayden',
      userEmail: storedSession?.userEmail ?? 'jayden@example.com',
      accessToken: storedSession?.accessToken,
      refreshToken: storedSession?.refreshToken,
      baseCurrency: storedPrefs?.baseCurrency ?? 'MYR',
      defaultMonthlyRevenue: storedPrefs?.defaultMonthlyRevenue ?? 5800.00,
      monthlyRevenues: const {},
      themeMode: storedPrefs?.themeMode ?? ThemeMode.system,
      locale: Locale(storedPrefs?.localeCode ?? 'en'),
      selectedMonth: DateTime(now.year, now.month, 1),
      categories: const [
        CategoryItem(
          id: 'cat_fnb',
          name: 'Food & Beverage',
          icon: Icons.restaurant_outlined,
          color: Color(0xFFF97316),
          isSystem: true,
        ),
        CategoryItem(
          id: 'cat_item',
          name: 'Item',
          icon: Icons.shopping_bag_outlined,
          color: Color(0xFFEC4899),
          isSystem: true,
        ),
        CategoryItem(
          id: 'cat_game',
          name: 'Game',
          icon: Icons.sports_esports_outlined,
          color: Color(0xFF8B5CF6),
          isSystem: true,
        ),
        CategoryItem(
          id: 'cat_network',
          name: 'Network Fee',
          icon: Icons.wifi_outlined,
          color: Color(0xFF06B6D4),
          isSystem: true,
        ),
        CategoryItem(
          id: 'cat_transport',
          name: 'Transport',
          icon: Icons.directions_transit_outlined,
          color: Color(0xFF3B82F6),
          isSystem: true,
        ),
        CategoryItem(
          id: 'cat_bills',
          name: 'Bills',
          icon: Icons.receipt_long_outlined,
          color: Color(0xFFEAB308),
          isSystem: true,
        ),
        CategoryItem(
          id: 'cat_other',
          name: 'Other',
          icon: Icons.category_outlined,
          color: Color(0xFF6B7280),
          isSystem: true,
        ),
      ],
      paymentMethods: const [
        PaymentMethodItem(
          id: 'pm_cash',
          name: 'Cash',
          icon: Icons.payments_outlined,
          isSystem: true,
        ),
        PaymentMethodItem(
          id: 'pm_tng',
          name: 'TNG',
          icon: Icons.qr_code_scanner_rounded,
          isSystem: true,
        ),
        PaymentMethodItem(
          id: 'pm_debit',
          name: 'Debit Card',
          icon: Icons.credit_card_outlined,
          isSystem: true,
        ),
        PaymentMethodItem(
          id: 'pm_credit',
          name: 'Credit Card',
          icon: Icons.credit_score_outlined,
          isSystem: true,
        ),
        PaymentMethodItem(
          id: 'pm_other',
          name: 'Other',
          icon: Icons.more_horiz_rounded,
          isSystem: true,
        ),
      ],
      groups: [
        TravelGroup(
          id: 'grp_sg',
          name: 'Singapore Trip 2026',
          description: 'Marina Bay & Sentosa getaway',
          mode: GroupMode.shared,
          inviteCode: '482910',
          currency: 'SGD',
          budgetAmount: 1000,
          startDate: DateTime(now.year, now.month, 12),
          endDate: DateTime(now.year, now.month, 16),
          updatedAt: now.subtract(const Duration(hours: 2)),
          lastTouchedAt: now.subtract(const Duration(hours: 2)),
          sortOrder: 0,
          isVisible: true,
          members: const [
            GroupMemberSplit(name: 'Jayden (You)', paid: 120.00, share: 69.34),
            GroupMemberSplit(name: 'Alex', paid: 88.00, share: 69.33),
            GroupMemberSplit(name: 'Mei', paid: 0.00, share: 69.33),
          ],
        ),
        TravelGroup(
          id: 'grp_japan',
          name: 'Japan Winter Trip',
          description: 'Solo Tokyo & Kyoto itinerary',
          mode: GroupMode.personal,
          currency: 'JPY',
          budgetAmount: 150000,
          startDate: DateTime(now.year, now.month, 2),
          endDate: DateTime(now.year, now.month, 10),
          updatedAt: now.subtract(const Duration(days: 2)),
          lastTouchedAt: now.subtract(const Duration(days: 2)),
          sortOrder: 1,
          isVisible: true,
        ),
      ],
      expenses: [
        // Daily spending (feeds Monthly View & Category Breakdown)
        ExpenseItem(
          id: 'exp_1',
          scope: ExpenseScope.daily,
          amount: 18.50,
          currency: 'MYR',
          exchangeRate: 1.0,
          baseAmount: 18.50,
          categoryId: 'cat_fnb',
          paymentMethodId: 'pm_tng',
          date: now,
          note: 'Chicken rice & iced tea',
        ),
        ExpenseItem(
          id: 'exp_2',
          scope: ExpenseScope.daily,
          amount: 42.00,
          currency: 'MYR',
          exchangeRate: 1.0,
          baseAmount: 42.00,
          categoryId: 'cat_fnb',
          paymentMethodId: 'pm_credit',
          date: now.subtract(const Duration(days: 1)),
          note: 'Dinner with colleagues',
        ),
        ExpenseItem(
          id: 'exp_3',
          scope: ExpenseScope.daily,
          amount: 149.00,
          currency: 'MYR',
          exchangeRate: 1.0,
          baseAmount: 149.00,
          categoryId: 'cat_network',
          paymentMethodId: 'pm_debit',
          date: now.subtract(const Duration(days: 1)),
          note: 'Home Fiber Internet & 5G plan',
        ),
        ExpenseItem(
          id: 'exp_4',
          scope: ExpenseScope.daily,
          amount: 120.00,
          currency: 'MYR',
          exchangeRate: 1.0,
          baseAmount: 120.00,
          categoryId: 'cat_game',
          paymentMethodId: 'pm_credit',
          date: now.subtract(const Duration(days: 2)),
          note: 'Steam winter sale bundle',
        ),
        ExpenseItem(
          id: 'exp_5',
          scope: ExpenseScope.daily,
          amount: 85.50,
          currency: 'MYR',
          exchangeRate: 1.0,
          baseAmount: 85.50,
          categoryId: 'cat_item',
          paymentMethodId: 'pm_tng',
          date: now.subtract(const Duration(days: 3)),
          note: 'USB-C cable & desk mat',
        ),
        ExpenseItem(
          id: 'exp_6',
          scope: ExpenseScope.daily,
          amount: 32.00,
          currency: 'MYR',
          exchangeRate: 1.0,
          baseAmount: 32.00,
          categoryId: 'cat_transport',
          paymentMethodId: 'pm_tng',
          date: now.subtract(const Duration(days: 4)),
          note: 'LRT pass & Grab ride',
        ),
        ExpenseItem(
          id: 'exp_7',
          scope: ExpenseScope.daily,
          amount: 180.00,
          currency: 'MYR',
          exchangeRate: 1.0,
          baseAmount: 180.00,
          categoryId: 'cat_bills',
          paymentMethodId: 'pm_debit',
          date: now.subtract(const Duration(days: 5)),
          note: 'Electricity & water bill',
        ),

        // Travel Group spending (strictly separate from Daily / Monthly View)
        ExpenseItem(
          id: 'exp_g1',
          scope: ExpenseScope.group,
          amount: 120.00,
          currency: 'SGD',
          exchangeRate: 3.30,
          baseAmount: 396.00,
          groupAmount: 120.00,
          categoryId: 'cat_fnb',
          paymentMethodId: 'pm_credit',
          groupId: 'grp_sg',
          date: now.subtract(const Duration(days: 1)),
          note: 'Chilli crab dinner at Marina Bay',
        ),
        ExpenseItem(
          id: 'exp_g2',
          scope: ExpenseScope.group,
          amount: 88.00,
          currency: 'SGD',
          exchangeRate: 3.30,
          baseAmount: 290.40,
          groupAmount: 88.00,
          categoryId: 'cat_transport',
          paymentMethodId: 'pm_credit',
          groupId: 'grp_sg',
          date: now.subtract(const Duration(days: 2)),
          note: 'Universal Studios & Sentosa Express',
        ),
        ExpenseItem(
          id: 'exp_g3',
          scope: ExpenseScope.group,
          amount: 14500,
          currency: 'JPY',
          exchangeRate: 0.0295,
          baseAmount: 427.75,
          groupAmount: 14500,
          categoryId: 'cat_transport',
          paymentMethodId: 'pm_credit',
          groupId: 'grp_japan',
          date: now.subtract(const Duration(days: 3)),
          note: 'Shinkansen ticket Tokyo → Kyoto',
        ),
        ExpenseItem(
          id: 'exp_g4',
          scope: ExpenseScope.group,
          amount: 8200,
          currency: 'JPY',
          exchangeRate: 0.0295,
          baseAmount: 241.90,
          groupAmount: 8200,
          categoryId: 'cat_fnb',
          paymentMethodId: 'pm_cash',
          groupId: 'grp_japan',
          date: now.subtract(const Duration(days: 4)),
          note: 'Ichiran ramen & Shibuya snacks',
        ),
      ],
    );
  }

  static String _displayNameFromEmail(String email, String fallback) {
    final trimmed = email.trim();
    if (trimmed.isEmpty) return fallback;
    if (trimmed.toLowerCase() == 'jayden@example.com') return 'Jayden';
    final prefix = trimmed.split('@').first.trim();
    if (prefix.isEmpty) return fallback;
    return prefix[0].toUpperCase() + prefix.substring(1);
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

  /// Signs the user in and persists the encrypted session (including JWT slots
  /// ready for Spring Boot `/api/v1/auth/login` & `/refresh`) across restarts.
  Future<void> signIn({
    required String email,
    String? name,
    String? accessToken,
    String? refreshToken,
  }) async {
    final cleanEmail = email.trim();
    final resolvedEmail = cleanEmail.isNotEmpty ? cleanEmail : state.userEmail;
    final cleanName = (name ?? '').trim();
    final resolvedName = cleanName.isNotEmpty
        ? cleanName
        : _displayNameFromEmail(resolvedEmail, state.userName);

    state = state.copyWith(
      isAuthenticated: true,
      userName: resolvedName,
      userEmail: resolvedEmail,
      accessToken: accessToken,
      refreshToken: refreshToken,
    );

    await ref.read(authSessionStorageProvider).saveSession(
          StoredAuthSession(
            isAuthenticated: true,
            userName: resolvedName,
            userEmail: resolvedEmail,
            accessToken: state.accessToken,
            refreshToken: state.refreshToken,
          ),
        );
  }

  /// Clears stored tokens and auth session so restarting stays logged out.
  Future<void> signOut() async {
    state = state.copyWith(
      isAuthenticated: false,
      clearTokens: true,
    );
    await ref.read(authSessionStorageProvider).clearSession();
  }

  void setAuthenticated(bool value, {String? name, String? email}) {
    if (value) {
      unawaited(
        signIn(
          email: email ?? state.userEmail,
          name: name,
        ),
      );
    } else {
      unawaited(signOut());
    }
  }

  void setThemeMode(ThemeMode mode) {
    state = state.copyWith(themeMode: mode);
    unawaited(_persistPreferences());
  }

  void setLocale(Locale locale) {
    state = state.copyWith(locale: locale);
    unawaited(_persistPreferences());
  }

  void setBaseCurrency(String currency) {
    state = state.copyWith(baseCurrency: currency);
    unawaited(_persistPreferences());
  }

  void setDefaultMonthlyRevenue(double amount) {
    state = state.copyWith(defaultMonthlyRevenue: amount < 0 ? 0 : amount);
    unawaited(_persistPreferences());
  }

  void setMonthlyRevenueOverride(
    String yearMonth,
    double amount, {
    String note = '',
  }) {
    final updated = Map<String, MonthlyRevenueEntry>.from(state.monthlyRevenues);
    updated[yearMonth] = MonthlyRevenueEntry(
      yearMonth: yearMonth,
      amount: amount < 0 ? 0 : amount,
      note: note.trim(),
    );
    state = state.copyWith(monthlyRevenues: updated);
  }

  void clearMonthlyRevenueOverride(String yearMonth) {
    final updated = Map<String, MonthlyRevenueEntry>.from(state.monthlyRevenues)
      ..remove(yearMonth);
    state = state.copyWith(monthlyRevenues: updated);
  }

  void shiftMonth(int monthDelta) {
    final current = state.selectedMonth;
    state = state.copyWith(
      selectedMonth: DateTime(current.year, current.month + monthDelta, 1),
    );
  }

  void addExpense({
    required ExpenseScope scope,
    required double amount,
    required String currency,
    required double exchangeRate,
    required String categoryId,
    required String paymentMethodId,
    String? groupId,
    required DateTime date,
    required String note,
  }) {
    final baseAmount = amount * exchangeRate;
    final group = scope == ExpenseScope.group && groupId != null
        ? state.groupById(groupId)
        : null;
    final groupAmount = group != null
        ? amount * CurrencyFormatter.estimateRate(currency, group.currency)
        : null;

    final newExpense = ExpenseItem(
      id: 'exp_${DateTime.now().microsecondsSinceEpoch}',
      scope: scope,
      amount: amount,
      currency: currency,
      exchangeRate: exchangeRate,
      baseAmount: baseAmount,
      groupAmount: groupAmount,
      categoryId: categoryId,
      paymentMethodId: paymentMethodId,
      groupId: scope == ExpenseScope.group ? groupId : null,
      date: date,
      note: note.trim(),
    );

    final affectedGroupIds = <String>{
      if (scope == ExpenseScope.group && groupId != null) groupId,
    };
    state = state.copyWith(
      expenses: [newExpense, ...state.expenses],
      groups: _bumpGroupUpdatedAt(
        state.groups,
        affectedGroupIds,
        _nextTimestamp(),
      ),
    );
  }

  void updateExpense({
    required String id,
    required ExpenseScope scope,
    required double amount,
    required String currency,
    required double exchangeRate,
    required String categoryId,
    required String paymentMethodId,
    String? groupId,
    required DateTime date,
    required String note,
  }) {
    final baseAmount = amount * exchangeRate;
    final group = scope == ExpenseScope.group && groupId != null
        ? state.groupById(groupId)
        : null;
    final groupAmount = group != null
        ? amount * CurrencyFormatter.estimateRate(currency, group.currency)
        : null;

    final affectedGroupIds = <String>{
      if (scope == ExpenseScope.group && groupId != null) groupId,
    };

    final updated = state.expenses.map((e) {
      if (e.id != id) return e;
      if (e.groupId != null) affectedGroupIds.add(e.groupId!);
      return ExpenseItem(
        id: id,
        scope: scope,
        amount: amount,
        currency: currency,
        exchangeRate: exchangeRate,
        baseAmount: baseAmount,
        groupAmount: groupAmount,
        categoryId: categoryId,
        paymentMethodId: paymentMethodId,
        groupId: scope == ExpenseScope.group ? groupId : null,
        date: date,
        note: note.trim(),
      );
    }).toList();

    state = state.copyWith(
      expenses: updated,
      groups: _bumpGroupUpdatedAt(
        state.groups,
        affectedGroupIds,
        _nextTimestamp(),
      ),
    );
  }

  void deleteExpense(String id) {
    final affectedGroupIds = <String>{};
    for (final e in state.expenses) {
      if (e.id == id && e.groupId != null) {
        affectedGroupIds.add(e.groupId!);
      }
    }
    state = state.copyWith(
      expenses: state.expenses.where((e) => e.id != id).toList(),
      groups: _bumpGroupUpdatedAt(
        state.groups,
        affectedGroupIds,
        _nextTimestamp(),
      ),
    );
  }

  // --- Custom Spending Categories CRUD (system defaults remain read-only) ---

  void addCategory({
    required String name,
    required IconData icon,
    required Color color,
  }) {
    final item = CategoryItem(
      id: 'cat_custom_${DateTime.now().microsecondsSinceEpoch}',
      name: name.trim(),
      icon: icon,
      color: color,
      isSystem: false,
    );
    state = state.copyWith(categories: [...state.categories, item]);
  }

  void updateCategory({
    required String id,
    required String name,
    required IconData icon,
    required Color color,
  }) {
    final updated = state.categories.map((c) {
      if (c.id != id || c.isSystem) return c;
      return c.copyWith(name: name.trim(), icon: icon, color: color);
    }).toList();
    state = state.copyWith(categories: updated);
  }

  void deleteCategory(String id) {
    final target = state.categoryById(id);
    if (target == null || target.isSystem) return;

    // Safely reassign existing expenses referencing this custom category to Other.
    final reassignedExpenses = state.expenses.map((e) {
      if (e.categoryId != id) return e;
      return ExpenseItem(
        id: e.id,
        scope: e.scope,
        amount: e.amount,
        currency: e.currency,
        exchangeRate: e.exchangeRate,
        baseAmount: e.baseAmount,
        groupAmount: e.groupAmount,
        categoryId: 'cat_other',
        paymentMethodId: e.paymentMethodId,
        groupId: e.groupId,
        date: e.date,
        note: e.note,
      );
    }).toList();

    state = state.copyWith(
      categories: state.categories.where((c) => c.id != id).toList(),
      expenses: reassignedExpenses,
    );
  }

  // --- Custom Payment Methods CRUD (selection tags only; system defaults read-only) ---

  void addPaymentMethod({
    required String name,
    required IconData icon,
  }) {
    final item = PaymentMethodItem(
      id: 'pm_custom_${DateTime.now().microsecondsSinceEpoch}',
      name: name.trim(),
      icon: icon,
      isSystem: false,
    );
    state = state.copyWith(paymentMethods: [...state.paymentMethods, item]);
  }

  void updatePaymentMethod({
    required String id,
    required String name,
    required IconData icon,
  }) {
    final updated = state.paymentMethods.map((pm) {
      if (pm.id != id || pm.isSystem) return pm;
      return pm.copyWith(name: name.trim(), icon: icon);
    }).toList();
    state = state.copyWith(paymentMethods: updated);
  }

  void deletePaymentMethod(String id) {
    final target = state.paymentMethodById(id);
    if (target == null || target.isSystem) return;

    // Safely reassign existing expenses referencing this custom payment method to Other.
    final reassignedExpenses = state.expenses.map((e) {
      if (e.paymentMethodId != id) return e;
      return ExpenseItem(
        id: e.id,
        scope: e.scope,
        amount: e.amount,
        currency: e.currency,
        exchangeRate: e.exchangeRate,
        baseAmount: e.baseAmount,
        groupAmount: e.groupAmount,
        categoryId: e.categoryId,
        paymentMethodId: 'pm_other',
        groupId: e.groupId,
        date: e.date,
        note: e.note,
      );
    }).toList();

    state = state.copyWith(
      paymentMethods: state.paymentMethods.where((pm) => pm.id != id).toList(),
      expenses: reassignedExpenses,
    );
  }

  // --- Travel / Special-Situation Groups (Invitation Codes & Joining) ---

  String _generateSixDigitCode() {
    final existing = state.groups.map((g) => g.inviteCode).toSet();
    for (var i = 0; i < 20; i++) {
      final candidate = (100000 + _random.nextInt(900000)).toString();
      if (!existing.contains(candidate)) return candidate;
    }
    return (100000 + _random.nextInt(900000)).toString();
  }

  void addGroup({
    required String name,
    required String description,
    required GroupMode mode,
    required String currency,
    required double budgetAmount,
  }) {
    final now = _nextTimestamp();
    final newGroup = TravelGroup(
      id: 'grp_${DateTime.now().microsecondsSinceEpoch}',
      name: name.trim(),
      description: description.trim(),
      mode: mode,
      inviteCode: mode == GroupMode.shared ? _generateSixDigitCode() : null,
      currency: currency,
      budgetAmount: budgetAmount,
      startDate: now,
      endDate: now.add(const Duration(days: 7)),
      updatedAt: now,
      lastTouchedAt: now,
      sortOrder: 0,
      isVisible: true,
      members: mode == GroupMode.shared
          ? [GroupMemberSplit(name: '${state.userName} (You)', paid: 0, share: 0)]
          : const [],
    );
    // Shift existing manual sort orders down so the new group appears first cleanly.
    final shiftedExisting = [
      for (final g in state.groups) g.copyWith(sortOrder: g.sortOrder + 1),
    ];
    state = state.copyWith(groups: [newGroup, ...shiftedExisting]);
  }

  void updateGroup({
    required String id,
    required String name,
    required String description,
    required GroupMode mode,
    required String currency,
    required double budgetAmount,
  }) {
    final existing = state.groupById(id);
    if (existing == null) return;

    final now = _nextTimestamp();
    final isNowShared = mode == GroupMode.shared;
    final nextInviteCode = isNowShared
        ? (existing.inviteCode ?? _generateSixDigitCode())
        : null;
    final nextMembers = isNowShared
        ? (existing.members.isNotEmpty
            ? existing.members
            : [
                GroupMemberSplit(
                  name: '${state.userName} (You)',
                  paid: 0,
                  share: 0,
                ),
              ])
        : const <GroupMemberSplit>[];

    final updatedGroups = state.groups.map((g) {
      if (g.id != id) return g;
      return g.copyWith(
        name: name.trim(),
        description: description.trim(),
        mode: mode,
        inviteCode: nextInviteCode,
        clearInviteCode: !isNowShared,
        currency: currency,
        budgetAmount: budgetAmount,
        members: nextMembers,
        updatedAt: now,
      );
    }).toList();

    // If the group currency changed, recompute groupAmount for that group's
    // expenses while preserving locked original amounts, rates, and baseAmount.
    final updatedExpenses = existing.currency == currency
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
              groupAmount: e.amount *
                  CurrencyFormatter.estimateRate(e.currency, currency),
              categoryId: e.categoryId,
              paymentMethodId: e.paymentMethodId,
              groupId: e.groupId,
              date: e.date,
              note: e.note,
            );
          }).toList();

    state = state.copyWith(
      groups: updatedGroups,
      expenses: updatedExpenses,
    );
  }

  /// Deletes a travel/event group and its scoped group expenses only.
  /// Daily Spending records and Monthly View totals remain strictly untouched.
  void deleteGroup(String groupId) {
    final remaining = state.groupsInCustomOrder
        .where((g) => g.id != groupId)
        .toList();
    final reindexed = <TravelGroup>[
      for (var i = 0; i < remaining.length; i++)
        remaining[i].copyWith(sortOrder: i),
    ];
    final remainingExpenses = state.expenses
        .where((e) => !(e.scope == ExpenseScope.group && e.groupId == groupId))
        .toList();
    state = state.copyWith(
      groups: reindexed,
      expenses: remainingExpenses,
    );
  }

  void regenerateInviteCode(String groupId) {
    final now = _nextTimestamp();
    final updated = state.groups.map((g) {
      if (g.id != groupId || g.mode != GroupMode.shared) return g;
      return g.copyWith(
        inviteCode: _generateSixDigitCode(),
        updatedAt: now,
      );
    }).toList();
    state = state.copyWith(groups: updated);
  }

  JoinGroupResult joinGroupByInviteCode(String rawCode) {
    final code = rawCode.trim();
    if (code.isEmpty) return JoinGroupResult.notFound;

    if (state.groups.any((g) => g.inviteCode == code)) {
      return JoinGroupResult.alreadyMember;
    }

    final now = _nextTimestamp();
    final match = _demoJoinableGroups(now)[code];
    if (match == null) return JoinGroupResult.notFound;

    final shiftedExisting = [
      for (final g in state.groups) g.copyWith(sortOrder: g.sortOrder + 1),
    ];
    state = state.copyWith(groups: [match, ...shiftedExisting]);
    return JoinGroupResult.joined;
  }

  // --- Travel Group Sort, Custom Sequence & Visibility Controls ---

  /// Records that the user opened/interacted with a group (feeds `lastTouched` sort).
  void touchGroup(String groupId) {
    final now = _nextTimestamp();
    final updated = state.groups.map((g) {
      if (g.id != groupId) return g;
      return g.copyWith(lastTouchedAt: now);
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
      return g.copyWith(isVisible: isVisible);
    }).toList();
    state = state.copyWith(groups: updated);
  }

  /// Restores visibility on all groups and resets mode/preview filters.
  void showAllGroups() {
    final updated = [
      for (final g in state.groups) g.copyWith(isVisible: true),
    ];
    state = state.copyWith(
      groups: updated,
      groupModeFilter: GroupModeFilter.all,
      showHiddenGroups: false,
    );
  }

  /// Reorders groups in manual sequence and switches active sort to `customOrder`.
  /// Expects the post-removal destination index supplied by `onReorderItem`.
  void reorderGroups(int oldIndex, int newIndex) {
    final ordered = state.groupsInCustomOrder;
    if (oldIndex < 0 || oldIndex >= ordered.length) return;
    final targetIndex = newIndex.clamp(0, ordered.length - 1);
    if (oldIndex == targetIndex) return;

    final moved = ordered.removeAt(oldIndex);
    ordered.insert(targetIndex, moved);

    final reindexed = <TravelGroup>[
      for (var i = 0; i < ordered.length; i++)
        ordered[i].copyWith(sortOrder: i),
    ];
    state = state.copyWith(
      groups: reindexed,
      groupSortMode: GroupSortMode.customOrder,
    );
  }

  /// Accessible up/down step helper for shifting a group's custom sequence.
  void moveGroupBy(String groupId, int delta) {
    final ordered = state.groupsInCustomOrder;
    final currentIndex = ordered.indexWhere((g) => g.id == groupId);
    if (currentIndex == -1) return;
    final targetIndex = (currentIndex + delta).clamp(0, ordered.length - 1);
    if (targetIndex == currentIndex) return;

    final moved = ordered.removeAt(currentIndex);
    ordered.insert(targetIndex, moved);

    final reindexed = <TravelGroup>[
      for (var i = 0; i < ordered.length; i++)
        ordered[i].copyWith(sortOrder: i),
    ];
    state = state.copyWith(
      groups: reindexed,
      groupSortMode: GroupSortMode.customOrder,
    );
  }
}

final financeUiProvider = NotifierProvider<FinanceUiNotifier, FinanceUiState>(
  FinanceUiNotifier.new,
);
