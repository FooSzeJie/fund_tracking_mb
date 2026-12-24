import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import '../utils/currency_formatter.dart';

enum TransactionType { expense, income }

enum ExpenseScope { daily, group }

enum GroupMode { personal, shared }

class CategoryItem {
  const CategoryItem({
    required this.id,
    required this.name,
    required this.icon,
    required this.isIncome,
  });

  final String id;
  final String name;
  final IconData icon;
  final bool isIncome;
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
    required this.currency,
    required this.budgetAmount,
    required this.startDate,
    required this.endDate,
    required this.includeInMonthlyReview,
    this.members = const [],
  });

  final String id;
  final String name;
  final String description;
  final GroupMode mode;
  final String currency;
  final double budgetAmount;
  final DateTime startDate;
  final DateTime endDate;
  final bool includeInMonthlyReview;
  final List<GroupMemberSplit> members;
}

class FinanceTransaction {
  const FinanceTransaction({
    required this.id,
    required this.type,
    required this.scope,
    required this.amount,
    required this.currency,
    required this.exchangeRate,
    required this.baseAmount,
    required this.categoryId,
    this.groupId,
    required this.date,
    required this.note,
  });

  final String id;
  final TransactionType type;
  final ExpenseScope scope;
  final double amount;
  final String currency;
  final double exchangeRate;
  final double baseAmount;
  final String categoryId;
  final String? groupId;
  final DateTime date;
  final String note;
}

class MonthlyBudget {
  const MonthlyBudget({
    required this.id,
    required this.categoryId,
    required this.limitAmount,
  });

  final String id;
  final String categoryId;
  final double limitAmount;
}

class FinanceUiState {
  const FinanceUiState({
    required this.isAuthenticated,
    required this.userName,
    required this.userEmail,
    required this.baseCurrency,
    required this.themeMode,
    required this.locale,
    required this.selectedMonth,
    required this.includeGroupInMonthlyReview,
    required this.categories,
    required this.groups,
    required this.transactions,
    required this.budgets,
  });

  final bool isAuthenticated;
  final String userName;
  final String userEmail;
  final String baseCurrency;
  final ThemeMode themeMode;
  final Locale locale;
  final DateTime selectedMonth;
  final bool includeGroupInMonthlyReview;
  final List<CategoryItem> categories;
  final List<TravelGroup> groups;
  final List<FinanceTransaction> transactions;
  final List<MonthlyBudget> budgets;

  FinanceUiState copyWith({
    bool? isAuthenticated,
    String? userName,
    String? userEmail,
    String? baseCurrency,
    ThemeMode? themeMode,
    Locale? locale,
    DateTime? selectedMonth,
    bool? includeGroupInMonthlyReview,
    List<CategoryItem>? categories,
    List<TravelGroup>? groups,
    List<FinanceTransaction>? transactions,
    List<MonthlyBudget>? budgets,
  }) {
    return FinanceUiState(
      isAuthenticated: isAuthenticated ?? this.isAuthenticated,
      userName: userName ?? this.userName,
      userEmail: userEmail ?? this.userEmail,
      baseCurrency: baseCurrency ?? this.baseCurrency,
      themeMode: themeMode ?? this.themeMode,
      locale: locale ?? this.locale,
      selectedMonth: selectedMonth ?? this.selectedMonth,
      includeGroupInMonthlyReview:
          includeGroupInMonthlyReview ?? this.includeGroupInMonthlyReview,
      categories: categories ?? this.categories,
      groups: groups ?? this.groups,
      transactions: transactions ?? this.transactions,
      budgets: budgets ?? this.budgets,
    );
  }

  List<FinanceTransaction> get monthTransactions {
    return transactions.where((tx) {
      return tx.date.year == selectedMonth.year &&
          tx.date.month == selectedMonth.month;
    }).toList();
  }

  double get monthlyRevenue {
    return monthTransactions
        .where((tx) => tx.type == TransactionType.income)
        .fold(0.0, (sum, tx) => sum + tx.baseAmount);
  }

  double get monthlySpending {
    return monthTransactions.where((tx) {
      if (tx.type != TransactionType.expense) return false;
      if (!includeGroupInMonthlyReview && tx.scope == ExpenseScope.group) {
        return false;
      }
      return true;
    }).fold(0.0, (sum, tx) => sum + tx.baseAmount);
  }

  double get monthlyNetSavings => monthlyRevenue - monthlySpending;

  double get monthlySavingsRate {
    if (monthlyRevenue <= 0) return 0;
    return ((monthlyNetSavings / monthlyRevenue) * 100).clamp(-999, 100);
  }

  /// Total spent in a group, converted to the group's own currency.
  double spentForGroup(TravelGroup group) {
    return transactions
        .where((tx) => tx.type == TransactionType.expense && tx.groupId == group.id)
        .fold(0.0, (sum, tx) {
      final rate = CurrencyFormatter.estimateRate(tx.currency, group.currency);
      return sum + (tx.amount * rate);
    });
  }

  double spentForCategoryInMonth(String categoryId) {
    return monthTransactions
        .where((tx) => tx.type == TransactionType.expense && tx.categoryId == categoryId)
        .fold(0.0, (sum, tx) => sum + tx.baseAmount);
  }

  CategoryItem? categoryById(String id) {
    for (final c in categories) {
      if (c.id == id) return c;
    }
    return null;
  }

  TravelGroup? groupById(String id) {
    for (final g in groups) {
      if (g.id == id) return g;
    }
    return null;
  }
}

/// Interactive in-memory state notifier for UI prototyping before backend wiring.
class FinanceUiNotifier extends Notifier<FinanceUiState> {
  @override
  FinanceUiState build() {
    final now = DateTime.now();
    return FinanceUiState(
      isAuthenticated: true,
      userName: 'Jayden',
      userEmail: 'jayden@example.com',
      baseCurrency: 'MYR',
      themeMode: ThemeMode.system,
      locale: const Locale('en'),
      selectedMonth: DateTime(now.year, now.month, 1),
      includeGroupInMonthlyReview: true,
      categories: const [
        CategoryItem(id: 'cat_food', name: 'Food & Dining', icon: Icons.restaurant_outlined, isIncome: false),
        CategoryItem(id: 'cat_transport', name: 'Transport', icon: Icons.directions_transit_outlined, isIncome: false),
        CategoryItem(id: 'cat_shopping', name: 'Shopping', icon: Icons.shopping_bag_outlined, isIncome: false),
        CategoryItem(id: 'cat_bills', name: 'Bills & Utilities', icon: Icons.receipt_long_outlined, isIncome: false),
        CategoryItem(id: 'cat_travel', name: 'Travel & Stay', icon: Icons.flight_outlined, isIncome: false),
        CategoryItem(id: 'cat_salary', name: 'Salary', icon: Icons.work_outline, isIncome: true),
        CategoryItem(id: 'cat_freelance', name: 'Freelance', icon: Icons.laptop_mac_outlined, isIncome: true),
      ],
      groups: [
        TravelGroup(
          id: 'grp_japan',
          name: 'Japan Trip 2026',
          description: 'Tokyo & Kyoto winter getaway',
          mode: GroupMode.shared,
          currency: 'JPY',
          budgetAmount: 150000,
          startDate: DateTime(now.year, now.month, 12),
          endDate: DateTime(now.year, now.month, 22),
          includeInMonthlyReview: true,
          members: const [
            GroupMemberSplit(name: 'Jayden (You)', paid: 58000, share: 38000),
            GroupMemberSplit(name: 'Alex', paid: 32000, share: 38000),
            GroupMemberSplit(name: 'Mei', paid: 24000, share: 38000),
          ],
        ),
        TravelGroup(
          id: 'grp_penang',
          name: 'Penang Weekend',
          description: 'Solo food & heritage trip',
          mode: GroupMode.personal,
          currency: 'MYR',
          budgetAmount: 800,
          startDate: DateTime(now.year, now.month, 2),
          endDate: DateTime(now.year, now.month, 4),
          includeInMonthlyReview: true,
        ),
      ],
      transactions: [
        FinanceTransaction(
          id: 'tx_1',
          type: TransactionType.income,
          scope: ExpenseScope.daily,
          amount: 6500,
          currency: 'MYR',
          exchangeRate: 1.0,
          baseAmount: 6500,
          categoryId: 'cat_salary',
          date: DateTime(now.year, now.month, 1),
          note: 'Monthly salary',
        ),
        FinanceTransaction(
          id: 'tx_2',
          type: TransactionType.expense,
          scope: ExpenseScope.daily,
          amount: 24.50,
          currency: 'MYR',
          exchangeRate: 1.0,
          baseAmount: 24.50,
          categoryId: 'cat_food',
          date: now,
          note: 'Lunch with team',
        ),
        FinanceTransaction(
          id: 'tx_3',
          type: TransactionType.expense,
          scope: ExpenseScope.daily,
          amount: 180.00,
          currency: 'MYR',
          exchangeRate: 1.0,
          baseAmount: 180.00,
          categoryId: 'cat_bills',
          date: now.subtract(const Duration(days: 1)),
          note: 'Electricity & Fiber Internet',
        ),
        FinanceTransaction(
          id: 'tx_4',
          type: TransactionType.expense,
          scope: ExpenseScope.group,
          amount: 14500,
          currency: 'JPY',
          exchangeRate: 0.0295,
          baseAmount: 427.75,
          categoryId: 'cat_travel',
          groupId: 'grp_japan',
          date: now.subtract(const Duration(days: 2)),
          note: 'Shinkansen ticket Tokyo → Kyoto',
        ),
        FinanceTransaction(
          id: 'tx_5',
          type: TransactionType.expense,
          scope: ExpenseScope.group,
          amount: 8200,
          currency: 'JPY',
          exchangeRate: 0.0295,
          baseAmount: 241.90,
          categoryId: 'cat_food',
          groupId: 'grp_japan',
          date: now.subtract(const Duration(days: 3)),
          note: 'Ichiran & Shibuya street food',
        ),
        FinanceTransaction(
          id: 'tx_6',
          type: TransactionType.expense,
          scope: ExpenseScope.group,
          amount: 690,
          currency: 'MYR',
          exchangeRate: 1.0,
          baseAmount: 690,
          categoryId: 'cat_travel',
          groupId: 'grp_penang',
          date: now.subtract(const Duration(days: 5)),
          note: 'Boutique hotel & George Town cafes',
        ),
      ],
      budgets: const [
        MonthlyBudget(id: 'b_food', categoryId: 'cat_food', limitAmount: 800),
        MonthlyBudget(id: 'b_bills', categoryId: 'cat_bills', limitAmount: 450),
        MonthlyBudget(id: 'b_travel', categoryId: 'cat_travel', limitAmount: 1200),
      ],
    );
  }

  void setAuthenticated(bool value, {String? name, String? email}) {
    state = state.copyWith(
      isAuthenticated: value,
      userName: name ?? state.userName,
      userEmail: email ?? state.userEmail,
    );
  }

  void setThemeMode(ThemeMode mode) {
    state = state.copyWith(themeMode: mode);
  }

  void setLocale(Locale locale) {
    state = state.copyWith(locale: locale);
  }

  void setBaseCurrency(String currency) {
    state = state.copyWith(baseCurrency: currency);
  }

  void toggleIncludeGroupInMonthlyReview(bool value) {
    state = state.copyWith(includeGroupInMonthlyReview: value);
  }

  void shiftMonth(int monthDelta) {
    final current = state.selectedMonth;
    state = state.copyWith(
      selectedMonth: DateTime(current.year, current.month + monthDelta, 1),
    );
  }

  /// Adds an expense or income transaction to the ledger.
  void addTransaction({
    required TransactionType type,
    required ExpenseScope scope,
    required double amount,
    required String currency,
    required double exchangeRate,
    required String categoryId,
    String? groupId,
    required DateTime date,
    required String note,
  }) {
    final baseAmount = amount * exchangeRate;
    final newTx = FinanceTransaction(
      id: 'tx_${DateTime.now().microsecondsSinceEpoch}',
      type: type,
      scope: type == TransactionType.expense ? scope : ExpenseScope.daily,
      amount: amount,
      currency: currency,
      exchangeRate: exchangeRate,
      baseAmount: baseAmount,
      categoryId: categoryId,
      groupId: scope == ExpenseScope.group ? groupId : null,
      date: date,
      note: note.trim().isEmpty ? 'Untitled transaction' : note.trim(),
    );

    state = state.copyWith(
      transactions: [newTx, ...state.transactions],
    );
  }

  void addGroup({
    required String name,
    required String description,
    required GroupMode mode,
    required String currency,
    required double budgetAmount,
    required bool includeInMonthlyReview,
  }) {
    final now = DateTime.now();
    final newGroup = TravelGroup(
      id: 'grp_${DateTime.now().microsecondsSinceEpoch}',
      name: name.trim(),
      description: description.trim(),
      mode: mode,
      currency: currency,
      budgetAmount: budgetAmount,
      startDate: now,
      endDate: now.add(const Duration(days: 7)),
      includeInMonthlyReview: includeInMonthlyReview,
    );
    state = state.copyWith(groups: [newGroup, ...state.groups]);
  }
}

final financeUiProvider = NotifierProvider<FinanceUiNotifier, FinanceUiState>(
  FinanceUiNotifier.new,
);
