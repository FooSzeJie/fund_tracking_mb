import 'package:flutter_riverpod/misc.dart';
import 'package:material_ui/material_ui.dart';
import 'package:personal_finance_tracking_mobile/core/network/api_client.dart';
import 'package:personal_finance_tracking_mobile/core/network/finance_api_service.dart';
import 'package:personal_finance_tracking_mobile/core/storage/auth_session_storage.dart';
import 'package:personal_finance_tracking_mobile/core/utils/icon_color_mapper.dart';

/// Deterministic in-memory [FinanceApiClient] strictly for widget and unit tests.
/// Mirrors the Spring Boot `/api/v1` contract without bundling any mock data into `lib/`.
class FakeFinanceApiClient implements FinanceApiClient {
  FakeFinanceApiClient({bool seeded = true}) {
    final now = DateTime.now();
    final today = DateTime(now.year, now.month, now.day);

    _profile = const UserProfileDto(
      id: 'user-1',
      email: 'alex@example.com',
      displayName: 'Alex',
      baseCurrency: 'MYR',
      defaultMonthlyRevenue: 5800.0,
      themeMode: ThemeMode.system,
      language: 'en',
    );

    _categories = [
      const CategoryDto(
        id: 'sys-cat-fnb',
        name: 'Food & Beverage',
        iconKey: 'restaurant',
        colorHex: '#C84B31',
        isSystem: true,
        isArchived: false,
      ),
      const CategoryDto(
        id: 'sys-cat-item',
        name: 'Item',
        iconKey: 'shopping_bag',
        colorHex: '#1E5B94',
        isSystem: true,
        isArchived: false,
      ),
      const CategoryDto(
        id: 'sys-cat-game',
        name: 'Game',
        iconKey: 'sports_esports',
        colorHex: '#6D28D9',
        isSystem: true,
        isArchived: false,
      ),
      const CategoryDto(
        id: 'sys-cat-network',
        name: 'Network Fee',
        iconKey: 'wifi',
        colorHex: '#0F766E',
        isSystem: true,
        isArchived: false,
      ),
      const CategoryDto(
        id: 'sys-cat-transport',
        name: 'Transport',
        iconKey: 'directions_car',
        colorHex: '#B86B1B',
        isSystem: true,
        isArchived: false,
      ),
      const CategoryDto(
        id: 'sys-cat-bills',
        name: 'Bills',
        iconKey: 'receipt_long',
        colorHex: '#BE185D',
        isSystem: true,
        isArchived: false,
      ),
      const CategoryDto(
        id: 'sys-cat-other',
        name: 'Other',
        iconKey: 'category',
        colorHex: '#6B7280',
        isSystem: true,
        isArchived: false,
      ),
    ];

    _paymentMethods = [
      const PaymentMethodDto(
        id: 'sys-pm-cash',
        name: 'Cash',
        iconKey: 'payments',
        isSystem: true,
        isArchived: false,
      ),
      const PaymentMethodDto(
        id: 'sys-pm-tng',
        name: 'TNG',
        iconKey: 'qr_code',
        isSystem: true,
        isArchived: false,
      ),
      const PaymentMethodDto(
        id: 'sys-pm-debit',
        name: 'Debit Card',
        iconKey: 'credit_card',
        isSystem: true,
        isArchived: false,
      ),
      const PaymentMethodDto(
        id: 'sys-pm-credit',
        name: 'Credit Card',
        iconKey: 'credit_score',
        isSystem: true,
        isArchived: false,
      ),
      const PaymentMethodDto(
        id: 'sys-pm-other',
        name: 'Other',
        iconKey: 'wallet',
        isSystem: true,
        isArchived: false,
      ),
    ];

    if (seeded) {
      _groups.addAll([
        GroupDto(
          id: 'grp_sg',
          name: 'Singapore Trip 2026',
          description: 'Weekend food & Marina Bay trip',
          mode: 'SHARED',
          inviteCode: '482910',
          currency: 'SGD',
          budgetAmount: 1500.0,
          totalSpent: 145.0,
          remainingAmount: 1355.0,
          startDate: today.subtract(const Duration(days: 2)),
          endDate: today.add(const Duration(days: 3)),
          isArchived: false,
          ownerId: _profile.id,
          role: 'OWNER',
          memberCount: 2,
          createdAt: now.subtract(const Duration(days: 5)),
          updatedAt: now.subtract(const Duration(hours: 2)),
        ),
        GroupDto(
          id: 'grp_japan',
          name: 'Japan Winter Trip',
          description: 'Tokyo & Osaka solo trip',
          mode: 'PERSONAL',
          inviteCode: null,
          currency: 'JPY',
          budgetAmount: 180000.0,
          totalSpent: 0.0,
          remainingAmount: 180000.0,
          startDate: today.add(const Duration(days: 15)),
          endDate: today.add(const Duration(days: 22)),
          isArchived: false,
          ownerId: _profile.id,
          role: 'OWNER',
          memberCount: 1,
          createdAt: now.subtract(const Duration(days: 7)),
          updatedAt: now.subtract(const Duration(days: 1)),
        ),
      ]);

      _joinableGroups['739204'] = GroupDto(
        id: 'grp_bkk',
        name: 'Bangkok Food Trip',
        description: 'Street food & night markets',
        mode: 'SHARED',
        inviteCode: '739204',
        currency: 'THB',
        budgetAmount: 15000.0,
        totalSpent: 0.0,
        remainingAmount: 15000.0,
        startDate: today.add(const Duration(days: 10)),
        endDate: today.add(const Duration(days: 14)),
        isArchived: false,
        ownerId: 'user-2',
        role: 'MEMBER',
        memberCount: 2,
        createdAt: now.subtract(const Duration(days: 3)),
        updatedAt: now.subtract(const Duration(hours: 1)),
      );

      _expenses.addAll([
        _makeExpense(
          id: 'exp-1',
          usageMode: 'DAILY',
          categoryId: 'sys-cat-fnb',
          paymentMethodId: 'sys-pm-tng',
          amount: 18.50,
          currency: 'MYR',
          expenseDate: seededExpenseDate(today, 0),
          title: 'Chicken rice & iced tea',
          note: 'Lunch near office',
        ),
        _makeExpense(
          id: 'exp-2',
          usageMode: 'DAILY',
          categoryId: 'sys-cat-fnb',
          paymentMethodId: 'sys-pm-credit',
          amount: 42.00,
          currency: 'MYR',
          expenseDate: seededExpenseDate(today, 1),
          title: 'Dinner with colleagues',
          note: '',
        ),
        _makeExpense(
          id: 'exp-3',
          usageMode: 'DAILY',
          categoryId: 'sys-cat-item',
          paymentMethodId: 'sys-pm-debit',
          amount: 149.00,
          currency: 'MYR',
          expenseDate: seededExpenseDate(today, 1),
          title: 'Mechanical keyboard switches',
          note: '',
        ),
        _makeExpense(
          id: 'exp-4',
          usageMode: 'DAILY',
          categoryId: 'sys-cat-network',
          paymentMethodId: 'sys-pm-credit',
          amount: 120.00,
          currency: 'MYR',
          expenseDate: seededExpenseDate(today, 2),
          title: 'Unifi fiber internet',
          note: '',
        ),
        _makeExpense(
          id: 'exp-5',
          usageMode: 'DAILY',
          categoryId: 'sys-cat-transport',
          paymentMethodId: 'sys-pm-tng',
          amount: 85.50,
          currency: 'MYR',
          expenseDate: seededExpenseDate(today, 3),
          title: 'Grab & MRT commute',
          note: '',
        ),
        _makeExpense(
          id: 'exp-6',
          usageMode: 'DAILY',
          categoryId: 'sys-cat-game',
          paymentMethodId: 'sys-pm-credit',
          amount: 32.00,
          currency: 'MYR',
          expenseDate: seededExpenseDate(today, 4),
          title: 'Indie RPG expansion',
          note: '',
        ),
        _makeExpense(
          id: 'exp-7',
          usageMode: 'DAILY',
          categoryId: 'sys-cat-bills',
          paymentMethodId: 'sys-pm-debit',
          amount: 180.00,
          currency: 'MYR',
          expenseDate: seededExpenseDate(today, 5),
          title: 'Electricity & water bill',
          note: '',
        ),
        _makeExpense(
          id: 'exp-grp-1',
          usageMode: 'GROUP',
          groupId: 'grp_sg',
          categoryId: 'sys-cat-fnb',
          paymentMethodId: 'sys-pm-credit',
          amount: 145.00,
          currency: 'SGD',
          exchangeRate: 3.46,
          expenseDate: today,
          title: 'Chilli crab dinner at Marina Bay',
          note: '',
        ),
      ]);
    }
  }

  /// Keeps seeded daily expenses inside the current calendar month even on
  /// days 1–5 of a month, while still separating `today` and `yesterday`.
  static DateTime seededExpenseDate(DateTime today, int daysAgo) {
    final candidate = today.subtract(Duration(days: daysAgo));
    final firstOfMonth = DateTime(today.year, today.month, 1);
    if (daysAgo <= 1 && today.day == 1) {
      return candidate;
    }
    return candidate.isBefore(firstOfMonth) ? firstOfMonth : candidate;
  }

  static const Map<String, double> _unitsPerMyr = {
    'MYR': 1.0,
    'SGD': 0.289017, // 1 SGD ~= 3.46 MYR
    'USD': 0.224719, // 1 USD ~= 4.45 MYR
    'JPY': 33.898305, // 1 JPY ~= 0.0295 MYR
    'THB': 7.692308, // 1 THB ~= 0.13 MYR
    'EUR': 0.206186, // 1 EUR ~= 4.85 MYR
    'GBP': 0.176991, // 1 GBP ~= 5.65 MYR
  };

  late UserProfileDto _profile;
  late List<CategoryDto> _categories;
  late List<PaymentMethodDto> _paymentMethods;
  final List<GroupDto> _groups = [];
  final Map<String, GroupDto> _joinableGroups = {};
  final List<ExpenseDto> _expenses = [];
  final Map<String, MonthlyRevenueDto> _monthlyOverrides = {};
  final List<FixedExpenseDto> _fixedExpenses = [];
  final Set<String> _appliedFixedKeys = {};
  final List<IncomeDto> _incomes = [];
  int _idCounter = 100;
  int logoutCalls = 0;
  int warmUpCalls = 0;
  int bootstrapCalls = 0;
  String? lastRegisterIdempotencyKey;
  final Map<String, String> _pendingResetCodes = {};
  final Map<String, String> _passwordsByEmail = {};
  String lastIssuedResetCode = '123456';

  double _rate(String from, String to) {
    final f = from.toUpperCase();
    final t = to.toUpperCase();
    if (f == t) return 1.0;
    final fromPerMyr = _unitsPerMyr[f] ?? 1.0;
    final toPerMyr = _unitsPerMyr[t] ?? 1.0;
    return toPerMyr / fromPerMyr;
  }

  ExpenseDto _makeExpense({
    required String id,
    required String usageMode,
    String? groupId,
    required String categoryId,
    required String paymentMethodId,
    required double amount,
    required String currency,
    double? exchangeRate,
    required DateTime expenseDate,
    String title = '',
    required String note,
    String? splitMode,
    List<ExpenseSplitInput>? splits,
  }) {
    final cat = _categories.firstWhere(
      (c) => c.id == categoryId,
      orElse: () => _categories.last,
    );
    final pm = _paymentMethods.firstWhere(
      (m) => m.id == paymentMethodId,
      orElse: () => _paymentMethods.last,
    );
    final normalizedCur = currency.toUpperCase();
    final rate = normalizedCur == _profile.baseCurrency
        ? 1.0
        : (exchangeRate ?? _rate(normalizedCur, _profile.baseCurrency));
    final baseAmount = double.parse((amount * rate).toStringAsFixed(2));

    String? groupCurrency;
    double? groupAmount;
    if (usageMode == 'GROUP' && groupId != null) {
      final grp = _groups.where((g) => g.id == groupId).firstOrNull;
      if (grp != null) {
        groupCurrency = grp.currency;
        groupAmount = normalizedCur == grp.currency
            ? amount
            : double.parse(
                (amount * _rate(normalizedCur, grp.currency))
                    .toStringAsFixed(2),
              );
      }
    }

    final resolvedSplitMode = usageMode == 'GROUP'
        ? (splitMode?.toUpperCase() == 'SELF' ? 'SELF' : 'SHARED')
        : 'SHARED';
    final splitDtos = (usageMode == 'GROUP' &&
            resolvedSplitMode == 'SHARED' &&
            splits != null &&
            splits.isNotEmpty)
        ? splits
            .map(
              (s) => ExpenseSplitDto(
                id: 'split-${++_idCounter}',
                userId: s.userId,
                displayName: s.userId == _profile.id
                    ? _profile.displayName
                    : (s.userId == 'user-2' ? 'Mei Lin' : 'Member'),
                shareAmount: double.parse(s.shareAmount.toStringAsFixed(2)),
                isSettled: false,
              ),
            )
            .toList()
        : const <ExpenseSplitDto>[];

    return ExpenseDto(
      id: id,
      usageMode: usageMode,
      groupId: groupId,
      paidByUserId: _profile.id,
      paidByDisplayName: _profile.displayName,
      categoryId: cat.id,
      categoryName: cat.name,
      categoryIconKey: cat.iconKey ?? 'receipt',
      categoryColorHex: cat.colorHex ?? '#6B7280',
      paymentMethodId: pm.id,
      paymentMethodName: pm.name,
      paymentMethodIconKey: pm.iconKey ?? 'wallet',
      amount: amount,
      currency: normalizedCur,
      exchangeRate: rate,
      baseCurrency: _profile.baseCurrency,
      baseAmount: baseAmount,
      groupCurrency: groupCurrency,
      groupAmount: groupAmount,
      expenseDate: DateTime(
        expenseDate.year,
        expenseDate.month,
        expenseDate.day,
      ),
      title: title.trim(),
      note: note.trim(),
      splitMode: resolvedSplitMode,
      splits: splitDtos,
    );
  }

  String _titleFromEmail(String email) {
    final prefix = email.split('@').first.trim();
    if (prefix.isEmpty) return 'User';
    return prefix[0].toUpperCase() + prefix.substring(1);
  }

  @override
  Future<void> warmUp() async {
    warmUpCalls++;
  }

  @override
  Future<BootstrapDto?> getBootstrap({
    required String month,
    required String applyMonth,
  }) async {
    bootstrapCalls++;
    await applyFixedExpenses(yearMonth: applyMonth);
    final profile = await getMe();
    final categories = await listCategories();
    final methods = await listPaymentMethods();
    final groups = await listGroups();
    final dailyPage = await listExpenses(usageMode: 'DAILY', size: 100);
    final groupExpenses = <ExpenseDto>[];
    final settlements = <String, GroupSettlementDto>{};
    for (final g in groups) {
      if (g.totalSpent > 0) {
        final page = await listExpenses(groupId: g.id, size: 100);
        groupExpenses.addAll(page.content);
      }
      if (g.mode == 'SHARED') {
        settlements[g.id] = await getGroupSettlements(g.id);
      }
    }
    final revenue = await getMonthlyRevenue(month);
    final fixed = await listFixedExpenses();
    final incomes = await listIncomes();
    ExchangeRatesDto? rates;
    try {
      rates = await getExchangeRates(base: profile.baseCurrency);
    } catch (_) {}
    return BootstrapDto(
      profile: profile,
      categories: categories,
      paymentMethods: methods,
      groups: groups,
      dailyExpenses: dailyPage.content,
      groupExpenses: groupExpenses,
      groupSettlements: settlements,
      monthlyRevenue: revenue,
      fixedExpenses: fixed,
      incomes: incomes,
      exchangeRates: rates,
    );
  }

  @override
  Future<AuthSessionDto> login({
    required String email,
    required String password,
  }) async {
    final normalizedEmail = email.trim().toLowerCase();
    final expectedPassword = _passwordsByEmail[normalizedEmail];
    if (password == 'wrongpass' ||
        (expectedPassword != null && password != expectedPassword)) {
      throw const ApiException(
        message: 'Invalid email or password',
        statusCode: 401,
      );
    }
    _profile = UserProfileDto(
      id: _profile.id,
      email: normalizedEmail,
      displayName: _titleFromEmail(normalizedEmail),
      baseCurrency: _profile.baseCurrency,
      defaultMonthlyRevenue: _profile.defaultMonthlyRevenue,
      themeMode: _profile.themeMode,
      language: _profile.language,
    );
    return AuthSessionDto(
      accessToken: 'fake-access-token',
      refreshToken: 'fake-refresh-token',
      expiresIn: 900,
      user: _profile,
    );
  }

  @override
  Future<AuthSessionDto> register({
    required String email,
    required String password,
    required String displayName,
    required String baseCurrency,
    required double defaultMonthlyRevenue,
    ThemeMode? themeMode,
    String? language,
    String? idempotencyKey,
  }) async {
    lastRegisterIdempotencyKey = idempotencyKey;
    final normalizedEmail = email.trim().toLowerCase();
    if (normalizedEmail == 'existing@example.com') {
      throw const ApiException(
        message: 'An account with this email already exists',
        statusCode: 409,
      );
    }
    _profile = UserProfileDto(
      id: 'user-new-${++_idCounter}',
      email: normalizedEmail,
      displayName: displayName.trim(),
      baseCurrency: baseCurrency.trim().toUpperCase(),
      defaultMonthlyRevenue: defaultMonthlyRevenue,
      themeMode: themeMode ?? ThemeMode.system,
      language: language ?? 'en',
    );
    return AuthSessionDto(
      accessToken: 'fake-access-token',
      refreshToken: 'fake-refresh-token',
      expiresIn: 900,
      user: _profile,
    );
  }

  @override
  Future<void> logout({String? refreshToken}) async {
    logoutCalls++;
  }

  @override
  Future<ForgotPasswordResultDto> forgotPassword({
    required String email,
  }) async {
    final normalizedEmail = email.trim().toLowerCase();
    _pendingResetCodes[normalizedEmail] = lastIssuedResetCode;
    return const ForgotPasswordResultDto(
      message:
          'If an account exists for that email, a 6-digit verification code has been sent.',
      expiresInMinutes: 15,
    );
  }

  @override
  Future<ResetPasswordResultDto> resetPassword({
    required String email,
    required String code,
    required String newPassword,
  }) async {
    final normalizedEmail = email.trim().toLowerCase();
    final expected = _pendingResetCodes[normalizedEmail];
    if (expected == null || expected != code.trim()) {
      throw const ApiException(
        message:
            'Invalid verification code. Please check the 6-digit code and try again.',
        statusCode: 400,
      );
    }
    _pendingResetCodes.remove(normalizedEmail);
    _passwordsByEmail[normalizedEmail] = newPassword;
    return const ResetPasswordResultDto(
      message: 'Password has been reset successfully. You can now sign in.',
    );
  }

  @override
  Future<UserProfileDto> getMe() async => _profile;

  @override
  Future<UserProfileDto> updateMe({
    String? displayName,
    String? baseCurrency,
    double? defaultMonthlyRevenue,
    ThemeMode? themeMode,
    String? language,
    String? spendingWarningMode,
    double? spendingWarningValue,
  }) async {
    final nextMode = spendingWarningMode?.toUpperCase() ??
        _profile.spendingWarningMode;
    final nextValue = nextMode == 'NONE'
        ? null
        : (spendingWarningValue ?? _profile.spendingWarningValue);
    _profile = UserProfileDto(
      id: _profile.id,
      email: _profile.email,
      displayName: displayName?.trim() ?? _profile.displayName,
      baseCurrency: baseCurrency?.trim().toUpperCase() ?? _profile.baseCurrency,
      defaultMonthlyRevenue:
          defaultMonthlyRevenue ?? _profile.defaultMonthlyRevenue,
      themeMode: themeMode ?? _profile.themeMode,
      language: language ?? _profile.language,
      spendingWarningMode: nextMode,
      spendingWarningValue: nextValue,
    );
    return _profile;
  }

  @override
  Future<MonthlyRevenueDto> getMonthlyRevenue(String yearMonth) async {
    final override = _monthlyOverrides[yearMonth];
    if (override != null) return override;
    return MonthlyRevenueDto(
      yearMonth: yearMonth,
      amount: _profile.defaultMonthlyRevenue,
      currency: _profile.baseCurrency,
      isDefault: true,
      note: '',
    );
  }

  @override
  Future<MonthlyRevenueDto> upsertMonthlyRevenue({
    required String yearMonth,
    required double amount,
    String? note,
  }) async {
    final dto = MonthlyRevenueDto(
      yearMonth: yearMonth,
      amount: amount,
      currency: _profile.baseCurrency,
      isDefault: false,
      note: (note ?? '').trim(),
    );
    _monthlyOverrides[yearMonth] = dto;
    return dto;
  }

  @override
  Future<void> deleteMonthlyRevenue(String yearMonth) async {
    _monthlyOverrides.remove(yearMonth);
  }

  @override
  Future<List<CategoryDto>> listCategories() async =>
      List<CategoryDto>.unmodifiable(_categories);

  @override
  Future<CategoryDto> createCategory({
    required String name,
    required IconData icon,
    required Color color,
  }) async {
    final dto = CategoryDto(
      id: 'cat-${++_idCounter}',
      name: name.trim(),
      iconKey: IconColorMapper.keyFromIcon(icon),
      colorHex: IconColorMapper.hexFromColor(color),
      isSystem: false,
      isArchived: false,
    );
    _categories = [..._categories, dto];
    return dto;
  }

  @override
  Future<CategoryDto> updateCategory({
    required String id,
    required String name,
    required IconData icon,
    required Color color,
  }) async {
    final updated = CategoryDto(
      id: id,
      name: name.trim(),
      iconKey: IconColorMapper.keyFromIcon(icon),
      colorHex: IconColorMapper.hexFromColor(color),
      isSystem: false,
      isArchived: false,
    );
    _categories =
        _categories.map((c) => c.id == id ? updated : c).toList();
    return updated;
  }

  @override
  Future<void> deleteCategory(String id) async {
    _categories = _categories.where((c) => c.id != id).toList();
  }

  @override
  Future<List<PaymentMethodDto>> listPaymentMethods() async =>
      List<PaymentMethodDto>.unmodifiable(_paymentMethods);

  @override
  Future<PaymentMethodDto> createPaymentMethod({
    required String name,
    required IconData icon,
  }) async {
    final dto = PaymentMethodDto(
      id: 'pm-${++_idCounter}',
      name: name.trim(),
      iconKey: IconColorMapper.keyFromIcon(icon, fallback: 'wallet'),
      isSystem: false,
      isArchived: false,
    );
    _paymentMethods = [..._paymentMethods, dto];
    return dto;
  }

  @override
  Future<PaymentMethodDto> updatePaymentMethod({
    required String id,
    required String name,
    required IconData icon,
  }) async {
    final updated = PaymentMethodDto(
      id: id,
      name: name.trim(),
      iconKey: IconColorMapper.keyFromIcon(icon, fallback: 'wallet'),
      isSystem: false,
      isArchived: false,
    );
    _paymentMethods =
        _paymentMethods.map((m) => m.id == id ? updated : m).toList();
    return updated;
  }

  @override
  Future<void> deletePaymentMethod(String id) async {
    _paymentMethods = _paymentMethods.where((m) => m.id != id).toList();
  }

  @override
  Future<PagedExpensesDto> listExpenses({
    String? usageMode,
    String? groupId,
    int page = 0,
    int size = 100,
  }) async {
    final filtered = _expenses.where((e) {
      if (usageMode != null && e.usageMode != usageMode) return false;
      if (groupId != null && e.groupId != groupId) return false;
      return true;
    }).toList();
    return PagedExpensesDto(
      content: filtered,
      page: page,
      size: size,
      totalElements: filtered.length,
      totalPages: 1,
      last: true,
    );
  }

  @override
  Future<ExpenseDto> createExpense({
    required String usageMode,
    String? groupId,
    required String categoryId,
    required String paymentMethodId,
    required double amount,
    required String currency,
    double? exchangeRate,
    required DateTime expenseDate,
    String title = '',
    required String note,
    String? splitMode,
    List<ExpenseSplitInput>? splits,
  }) async {
    final created = _makeExpense(
      id: 'exp-${++_idCounter}',
      usageMode: usageMode,
      groupId: groupId,
      categoryId: categoryId,
      paymentMethodId: paymentMethodId,
      amount: amount,
      currency: currency,
      exchangeRate: exchangeRate,
      expenseDate: expenseDate,
      title: title,
      note: note,
      splitMode: splitMode,
      splits: splits,
    );
    _expenses.insert(0, created);
    return created;
  }

  @override
  Future<ExpenseDto> updateExpense({
    required String id,
    required String usageMode,
    String? groupId,
    required String categoryId,
    required String paymentMethodId,
    required double amount,
    required String currency,
    double? exchangeRate,
    required DateTime expenseDate,
    String title = '',
    required String note,
    String? splitMode,
    List<ExpenseSplitInput>? splits,
  }) async {
    final updated = _makeExpense(
      id: id,
      usageMode: usageMode,
      groupId: groupId,
      categoryId: categoryId,
      paymentMethodId: paymentMethodId,
      amount: amount,
      currency: currency,
      exchangeRate: exchangeRate,
      expenseDate: expenseDate,
      title: title,
      note: note,
      splitMode: splitMode,
      splits: splits,
    );
    final idx = _expenses.indexWhere((e) => e.id == id);
    if (idx >= 0) {
      _expenses[idx] = updated;
    }
    return updated;
  }

  @override
  Future<void> deleteExpense(String id) async {
    _expenses.removeWhere((e) => e.id == id);
  }

  @override
  Future<List<GroupDto>> listGroups() async {
    return List<GroupDto>.unmodifiable(
      _groups.map((g) {
        final spent = _expenses
            .where((e) => e.usageMode == 'GROUP' && e.groupId == g.id)
            .fold<double>(0.0, (sum, e) => sum + (e.groupAmount ?? e.amount));
        return GroupDto(
          id: g.id,
          name: g.name,
          description: g.description,
          mode: g.mode,
          inviteCode: g.inviteCode,
          currency: g.currency,
          homeCurrency: g.homeCurrency,
          budgetAmount: g.budgetAmount,
          totalSpent: spent,
          remainingAmount: g.budgetAmount - spent,
          startDate: g.startDate,
          endDate: g.endDate,
          isArchived: g.isArchived,
          ownerId: g.ownerId,
          role: g.role,
          memberCount: g.memberCount,
          createdAt: g.createdAt,
          updatedAt: g.updatedAt,
        );
      }),
    );
  }

  @override
  Future<GroupDto> createGroup({
    required String name,
    required String description,
    required String mode,
    required String currency,
    String? homeCurrency,
    required double budgetAmount,
    DateTime? startDate,
    DateTime? endDate,
  }) async {
    final now = DateTime.now();
    final id = 'grp-${++_idCounter}';
    final normalizedHome = homeCurrency?.trim().toUpperCase();
    final dto = GroupDto(
      id: id,
      name: name.trim(),
      description: description.trim(),
      mode: mode,
      inviteCode: mode == 'SHARED'
          ? (100000 + (_idCounter * 1234) % 900000).toString()
          : null,
      currency: currency.trim().toUpperCase(),
      homeCurrency:
          normalizedHome != null && normalizedHome.isNotEmpty ? normalizedHome : null,
      budgetAmount: budgetAmount,
      totalSpent: 0.0,
      remainingAmount: budgetAmount,
      startDate: startDate,
      endDate: endDate,
      isArchived: false,
      ownerId: _profile.id,
      role: 'OWNER',
      memberCount: 1,
      createdAt: now,
      updatedAt: now,
    );
    _groups.insert(0, dto);
    return dto;
  }

  @override
  Future<GroupDto> joinGroup(String inviteCode) async {
    final code = inviteCode.trim();
    if (_groups.any((g) => g.inviteCode == code)) {
      throw const ApiException(
        message: 'You are already a member of this group',
        statusCode: 409,
      );
    }
    final target = _joinableGroups.remove(code);
    if (target == null) {
      throw const ApiException(
        message: 'Invalid invitation number',
        statusCode: 404,
      );
    }
    _groups.insert(0, target);
    return target;
  }

  @override
  Future<GroupDto> updateGroup({
    required String id,
    required String name,
    required String description,
    required String mode,
    required String currency,
    String? homeCurrency,
    required double budgetAmount,
  }) async {
    final idx = _groups.indexWhere((g) => g.id == id);
    if (idx < 0) {
      throw const ApiException(message: 'Group not found', statusCode: 404);
    }
    final existing = _groups[idx];
    final normalizedHome = homeCurrency?.trim().toUpperCase();
    final updated = GroupDto(
      id: existing.id,
      name: name.trim(),
      description: description.trim(),
      mode: mode,
      inviteCode: mode == 'SHARED' ? (existing.inviteCode ?? '555123') : null,
      currency: currency.trim().toUpperCase(),
      homeCurrency: normalizedHome != null && normalizedHome.isNotEmpty
          ? normalizedHome
          : existing.homeCurrency,
      budgetAmount: budgetAmount,
      totalSpent: existing.totalSpent,
      remainingAmount: budgetAmount - existing.totalSpent,
      startDate: existing.startDate,
      endDate: existing.endDate,
      isArchived: existing.isArchived,
      ownerId: existing.ownerId,
      role: existing.role,
      memberCount: existing.memberCount,
      createdAt: existing.createdAt,
      updatedAt: DateTime.now(),
    );
    _groups[idx] = updated;
    return updated;
  }

  @override
  Future<GroupDto> regenerateInviteCode(String groupId) async {
    final idx = _groups.indexWhere((g) => g.id == groupId);
    if (idx < 0) {
      throw const ApiException(message: 'Group not found', statusCode: 404);
    }
    final existing = _groups[idx];
    final nextCode = (100000 + (++_idCounter * 7919) % 900000).toString();
    final updated = GroupDto(
      id: existing.id,
      name: existing.name,
      description: existing.description,
      mode: existing.mode,
      inviteCode: nextCode,
      currency: existing.currency,
      budgetAmount: existing.budgetAmount,
      totalSpent: existing.totalSpent,
      remainingAmount: existing.remainingAmount,
      startDate: existing.startDate,
      endDate: existing.endDate,
      isArchived: existing.isArchived,
      ownerId: existing.ownerId,
      role: existing.role,
      memberCount: existing.memberCount,
      createdAt: existing.createdAt,
      updatedAt: DateTime.now(),
    );
    _groups[idx] = updated;
    return updated;
  }

  @override
  Future<void> deleteGroup(String groupId) async {
    _groups.removeWhere((g) => g.id == groupId);
    _expenses.removeWhere((e) => e.usageMode == 'GROUP' && e.groupId == groupId);
  }

  final Map<String, Set<String>> _removedMembersByGroup = {};

  @override
  Future<void> removeOrLeaveGroupMember({
    required String groupId,
    required String userId,
  }) async {
    if (userId == _profile.id) {
      _groups.removeWhere((g) => g.id == groupId);
      _expenses.removeWhere((e) => e.usageMode == 'GROUP' && e.groupId == groupId);
      return;
    }
    _removedMembersByGroup.putIfAbsent(groupId, () => <String>{}).add(userId);
    final idx = _groups.indexWhere((g) => g.id == groupId);
    if (idx >= 0) {
      final g = _groups[idx];
      _groups[idx] = GroupDto(
        id: g.id,
        name: g.name,
        description: g.description,
        mode: g.mode,
        inviteCode: g.inviteCode,
        currency: g.currency,
        homeCurrency: g.homeCurrency,
        budgetAmount: g.budgetAmount,
        totalSpent: g.totalSpent,
        remainingAmount: g.remainingAmount,
        startDate: g.startDate,
        endDate: g.endDate,
        isArchived: g.isArchived,
        ownerId: g.ownerId,
        role: g.role,
        memberCount: (g.memberCount - 1).clamp(1, 99),
        createdAt: g.createdAt,
        updatedAt: DateTime.now(),
      );
    }
  }

  @override
  Future<List<ExpenseSplitDto>> settleExpenseMember({
    required String groupId,
    required String expenseId,
    required String userId,
    required bool settled,
  }) async {
    final idx = _expenses.indexWhere((e) => e.id == expenseId);
    if (idx < 0) {
      throw const ApiException(message: 'Expense not found', statusCode: 404);
    }
    final exp = _expenses[idx];
    final grp = _groups.firstWhere((g) => g.id == groupId);
    var splits = List<ExpenseSplitDto>.from(exp.splits);
    if (splits.isEmpty) {
      final removed = _removedMembersByGroup[groupId] ?? const <String>{};
      final members = <(String, String)>[
        (_profile.id, _profile.displayName),
        if (grp.memberCount > 1 && !removed.contains('user-2'))
          ('user-2', 'Mei Lin'),
      ];
      final total = exp.groupAmount ?? exp.amount;
      final each = double.parse((total / members.length).toStringAsFixed(2));
      splits = [
        for (final m in members)
          ExpenseSplitDto(
            id: 'split-${++_idCounter}',
            userId: m.$1,
            displayName: m.$2,
            shareAmount: each,
            isSettled: false,
          ),
      ];
    }
    splits = splits
        .map(
          (s) => s.userId == userId
              ? ExpenseSplitDto(
                  id: s.id,
                  userId: s.userId,
                  displayName: s.displayName,
                  shareAmount: s.shareAmount,
                  isSettled: settled,
                )
              : s,
        )
        .toList();
    _expenses[idx] = ExpenseDto(
      id: exp.id,
      usageMode: exp.usageMode,
      groupId: exp.groupId,
      paidByUserId: exp.paidByUserId,
      paidByDisplayName: exp.paidByDisplayName,
      categoryId: exp.categoryId,
      categoryName: exp.categoryName,
      categoryIconKey: exp.categoryIconKey,
      categoryColorHex: exp.categoryColorHex,
      paymentMethodId: exp.paymentMethodId,
      paymentMethodName: exp.paymentMethodName,
      paymentMethodIconKey: exp.paymentMethodIconKey,
      amount: exp.amount,
      currency: exp.currency,
      exchangeRate: exp.exchangeRate,
      baseCurrency: exp.baseCurrency,
      baseAmount: exp.baseAmount,
      groupCurrency: exp.groupCurrency,
      groupAmount: exp.groupAmount,
      expenseDate: exp.expenseDate,
      title: exp.title,
      note: exp.note,
      splitMode: exp.splitMode,
      splits: splits,
    );
    return splits;
  }

  @override
  Future<void> changePassword({
    required String currentPassword,
    required String newPassword,
  }) async {
    if (currentPassword == 'wrongpass') {
      throw const ApiException(
        message: 'Current password is incorrect',
        statusCode: 400,
      );
    }
    _passwordsByEmail[_profile.email.toLowerCase()] = newPassword;
  }

  @override
  Future<MonthlyTrendsDto> getMonthlyTrends({
    int months = 6,
    String? endMonth,
  }) async {
    final now = DateTime.now();
    final anchor = DateTime(now.year, now.month, 1);
    final points = <MonthlyTrendPointDto>[];
    for (var i = months - 1; i >= 0; i--) {
      final m = DateTime(anchor.year, anchor.month - i, 1);
      final ym = '${m.year}-${m.month.toString().padLeft(2, '0')}';
      final override = _monthlyOverrides[ym];
      final baseRev = override?.amount ?? _profile.defaultMonthlyRevenue;
      final extraInc = _incomes
          .where((inc) => inc.incomeDate.year == m.year && inc.incomeDate.month == m.month)
          .fold<double>(0.0, (s, inc) => s + inc.baseAmount);
      final rev = baseRev + extraInc;
      final spent = _expenses
          .where(
            (e) =>
                e.usageMode == 'DAILY' &&
                e.expenseDate.year == m.year &&
                e.expenseDate.month == m.month,
          )
          .fold<double>(0.0, (s, e) => s + e.baseAmount);
      final saved = rev - spent;
      final rate = rev > 0 ? (saved / rev) * 100.0 : 0.0;
      points.add(
        MonthlyTrendPointDto(
          month: ym,
          monthlyRevenue: double.parse(rev.toStringAsFixed(2)),
          isDefaultRevenue: override == null,
          totalSpending: double.parse(spent.toStringAsFixed(2)),
          totalSaved: double.parse(saved.toStringAsFixed(2)),
          savingsRate: double.parse(rate.toStringAsFixed(1)),
        ),
      );
    }
    return MonthlyTrendsDto(currency: _profile.baseCurrency, points: points);
  }

  @override
  Future<GroupSettlementDto> getGroupSettlements(String groupId) async {
    final group = _groups.firstWhere(
      (g) => g.id == groupId,
      orElse: () => throw const ApiException(
        message: 'Group not found',
        statusCode: 404,
      ),
    );
    final groupExpenses = _expenses
        .where((e) => e.usageMode == 'GROUP' && e.groupId == groupId)
        .toList();

    final removed = _removedMembersByGroup[groupId] ?? const <String>{};
    final memberNames = <String, String>{
      _profile.id: _profile.displayName,
      if (group.memberCount > 1 && !removed.contains('user-2')) 'user-2': 'Mei Lin',
    };
    final paidByUser = <String, double>{
      for (final id in memberNames.keys) id: 0.0,
    };
    final shareByUser = <String, double>{
      for (final id in memberNames.keys) id: 0.0,
    };
    final settledAdjByUser = <String, double>{
      for (final id in memberNames.keys) id: 0.0,
    };

    var total = 0.0;
    var sharedSpending = 0.0;
    var selfPaySpending = 0.0;

    for (final e in groupExpenses) {
      final amt = e.groupAmount ?? e.amount;
      total += amt;
      final payerId =
          e.paidByUserId.isNotEmpty ? e.paidByUserId : _profile.id;
      paidByUser[payerId] = (paidByUser[payerId] ?? 0.0) + amt;

      if (e.splitMode.toUpperCase() == 'SELF') {
        selfPaySpending += amt;
        shareByUser[payerId] = (shareByUser[payerId] ?? 0.0) + amt;
      } else {
        sharedSpending += amt;
        if (e.splits.isNotEmpty) {
          for (final s in e.splits) {
            shareByUser[s.userId] =
                (shareByUser[s.userId] ?? 0.0) + s.shareAmount;
            if (s.isSettled && s.userId != payerId) {
              settledAdjByUser[s.userId] =
                  (settledAdjByUser[s.userId] ?? 0.0) + s.shareAmount;
              settledAdjByUser[payerId] =
                  (settledAdjByUser[payerId] ?? 0.0) - s.shareAmount;
            }
          }
        } else if (memberNames.isNotEmpty) {
          final equal = amt / memberNames.length;
          for (final id in memberNames.keys) {
            shareByUser[id] = (shareByUser[id] ?? 0.0) + equal;
          }
        }
      }
    }

    final members = <MemberBalanceDto>[];
    for (final entry in memberNames.entries) {
      final paid = double.parse((paidByUser[entry.key] ?? 0.0).toStringAsFixed(2));
      final share = double.parse((shareByUser[entry.key] ?? 0.0).toStringAsFixed(2));
      final adj = settledAdjByUser[entry.key] ?? 0.0;
      members.add(
        MemberBalanceDto(
          userId: entry.key,
          displayName: entry.value,
          totalPaid: paid,
          totalShare: share,
          netBalance: double.parse((paid - share + adj).toStringAsFixed(2)),
        ),
      );
    }

    final transfers = <SettlementTransferDto>[];
    final debtors = members
        .where((m) => m.netBalance < -0.005)
        .map((m) => (m.userId, m.displayName, -m.netBalance))
        .toList();
    final creditors = members
        .where((m) => m.netBalance > 0.005)
        .map((m) => (m.userId, m.displayName, m.netBalance))
        .toList();
    if (debtors.isNotEmpty && creditors.isNotEmpty) {
      var di = 0;
      var ci = 0;
      var dRem = debtors[0].$3;
      var cRem = creditors[0].$3;
      while (di < debtors.length && ci < creditors.length) {
        final xfer = dRem < cRem ? dRem : cRem;
        if (xfer > 0.005) {
          transfers.add(
            SettlementTransferDto(
              fromUserId: debtors[di].$1,
              fromDisplayName: debtors[di].$2,
              toUserId: creditors[ci].$1,
              toDisplayName: creditors[ci].$2,
              amount: double.parse(xfer.toStringAsFixed(2)),
            ),
          );
        }
        dRem -= xfer;
        cRem -= xfer;
        if (dRem <= 0.005) {
          di++;
          if (di < debtors.length) dRem = debtors[di].$3;
        }
        if (cRem <= 0.005) {
          ci++;
          if (ci < creditors.length) cRem = creditors[ci].$3;
        }
      }
    }

    return GroupSettlementDto(
      groupId: groupId,
      currency: group.currency,
      totalGroupSpending: double.parse(total.toStringAsFixed(2)),
      sharedSpending: double.parse(sharedSpending.toStringAsFixed(2)),
      selfPaySpending: double.parse(selfPaySpending.toStringAsFixed(2)),
      memberBalances: members,
      transfers: transfers,
    );
  }

  @override
  Future<ExchangeRatesDto> getExchangeRates({String? base}) async {
    final targetBase = (base ?? _profile.baseCurrency).toUpperCase();
    final rates = <String, double>{};
    for (final code in _unitsPerMyr.keys) {
      rates[code] = _rate(targetBase, code);
    }
    return ExchangeRatesDto(
      base: targetBase,
      rates: rates,
      updatedAt: DateTime.now(),
    );
  }

  @override
  Future<CurrencyConversionDto> convertCurrency({
    required String from,
    required String to,
    required double amount,
  }) async {
    final rate = _rate(from, to);
    return CurrencyConversionDto(
      from: from.toUpperCase(),
      to: to.toUpperCase(),
      amount: amount,
      rate: rate,
      convertedAmount: double.parse((amount * rate).toStringAsFixed(2)),
      updatedAt: DateTime.now(),
    );
  }

  @override
  Future<List<FixedExpenseDto>> listFixedExpenses() async =>
      List<FixedExpenseDto>.unmodifiable(_fixedExpenses);

  @override
  Future<FixedExpenseDto> createFixedExpense({
    required String categoryId,
    required String paymentMethodId,
    required String title,
    required double amount,
    required String currency,
    required int dayOfMonth,
    bool active = true,
    String note = '',
  }) async {
    final cat = _categories.firstWhere(
      (c) => c.id == categoryId,
      orElse: () => _categories.first,
    );
    final pm = _paymentMethods.firstWhere(
      (m) => m.id == paymentMethodId,
      orElse: () => _paymentMethods.first,
    );
    final dto = FixedExpenseDto(
      id: 'fx-${++_idCounter}',
      categoryId: cat.id,
      categoryName: cat.name,
      categoryIconKey: cat.iconKey ?? 'receipt',
      categoryColorHex: cat.colorHex ?? '#6B7280',
      paymentMethodId: pm.id,
      paymentMethodName: pm.name,
      paymentMethodIconKey: pm.iconKey ?? 'wallet',
      title: title.trim(),
      amount: amount,
      currency: currency.trim().toUpperCase(),
      dayOfMonth: dayOfMonth,
      active: active,
      note: note.trim(),
    );
    _fixedExpenses.insert(0, dto);
    if (dto.active) {
      final now = DateTime.now();
      final ym = '${now.year}-${now.month.toString().padLeft(2, '0')}';
      await applyFixedExpenses(yearMonth: ym);
    }
    return dto;
  }

  @override
  Future<FixedExpenseDto> updateFixedExpense({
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
    final idx = _fixedExpenses.indexWhere((f) => f.id == id);
    if (idx < 0) {
      throw const ApiException(message: 'Fixed expense not found', statusCode: 404);
    }
    final existing = _fixedExpenses[idx];
    final cat = _categories.firstWhere(
      (c) => c.id == (categoryId ?? existing.categoryId),
      orElse: () => _categories.first,
    );
    final pm = _paymentMethods.firstWhere(
      (m) => m.id == (paymentMethodId ?? existing.paymentMethodId),
      orElse: () => _paymentMethods.first,
    );
    final updated = FixedExpenseDto(
      id: existing.id,
      categoryId: cat.id,
      categoryName: cat.name,
      categoryIconKey: cat.iconKey ?? 'receipt',
      categoryColorHex: cat.colorHex ?? '#6B7280',
      paymentMethodId: pm.id,
      paymentMethodName: pm.name,
      paymentMethodIconKey: pm.iconKey ?? 'wallet',
      title: title?.trim() ?? existing.title,
      amount: amount ?? existing.amount,
      currency: currency?.trim().toUpperCase() ?? existing.currency,
      dayOfMonth: dayOfMonth ?? existing.dayOfMonth,
      active: active ?? existing.active,
      note: note?.trim() ?? existing.note,
    );
    _fixedExpenses[idx] = updated;
    return updated;
  }

  @override
  Future<void> deleteFixedExpense(String id) async {
    _fixedExpenses.removeWhere((f) => f.id == id);
  }

  @override
  Future<ApplyFixedExpensesDto> applyFixedExpenses({String? yearMonth}) async {
    final now = DateTime.now();
    final ym = (yearMonth != null && yearMonth.isNotEmpty)
        ? yearMonth
        : '${now.year}-${now.month.toString().padLeft(2, '0')}';
    final parts = ym.split('-');
    final year = int.tryParse(parts[0]) ?? now.year;
    final month = int.tryParse(parts.length > 1 ? parts[1] : '') ?? now.month;
    final maxDay = DateTime(year, month + 1, 0).day;

    final created = <ExpenseDto>[];
    for (final item in _fixedExpenses.where((f) => f.active)) {
      final key = '${item.id}:$ym';
      if (_appliedFixedKeys.contains(key)) continue;
      _appliedFixedKeys.add(key);
      final day = item.dayOfMonth.clamp(1, maxDay);
      final exp = _makeExpense(
        id: 'exp-${++_idCounter}',
        usageMode: 'DAILY',
        categoryId: item.categoryId,
        paymentMethodId: item.paymentMethodId,
        amount: item.amount,
        currency: item.currency,
        expenseDate: DateTime(year, month, day),
        title: item.title,
        note: item.note,
      );
      _expenses.insert(0, exp);
      created.add(exp);
    }
    return ApplyFixedExpensesDto(
      yearMonth: ym,
      appliedCount: created.length,
      createdExpenses: created,
    );
  }

  @override
  Future<List<IncomeDto>> listIncomes({DateTime? from, DateTime? to}) async {
    return List<IncomeDto>.unmodifiable(
      _incomes.where((inc) {
        final d = DateTime(
          inc.incomeDate.year,
          inc.incomeDate.month,
          inc.incomeDate.day,
        );
        if (from != null &&
            d.isBefore(DateTime(from.year, from.month, from.day))) {
          return false;
        }
        if (to != null && d.isAfter(DateTime(to.year, to.month, to.day))) {
          return false;
        }
        return true;
      }),
    );
  }

  @override
  Future<IncomeDto> createIncome({
    required String title,
    String source = '',
    required double amount,
    required String currency,
    double? exchangeRate,
    required DateTime incomeDate,
    String note = '',
  }) async {
    final cur = currency.trim().toUpperCase();
    final rate = cur == _profile.baseCurrency
        ? 1.0
        : (exchangeRate ?? _rate(cur, _profile.baseCurrency));
    final dto = IncomeDto(
      id: 'inc-${++_idCounter}',
      title: title.trim(),
      source: source.trim(),
      amount: amount,
      currency: cur,
      exchangeRate: rate,
      baseCurrency: _profile.baseCurrency,
      baseAmount: double.parse((amount * rate).toStringAsFixed(2)),
      incomeDate: DateTime(incomeDate.year, incomeDate.month, incomeDate.day),
      note: note.trim(),
    );
    _incomes.insert(0, dto);
    return dto;
  }

  @override
  Future<IncomeDto> updateIncome({
    required String id,
    String? title,
    String? source,
    double? amount,
    String? currency,
    double? exchangeRate,
    DateTime? incomeDate,
    String? note,
  }) async {
    final idx = _incomes.indexWhere((i) => i.id == id);
    if (idx < 0) {
      throw const ApiException(message: 'Income not found', statusCode: 404);
    }
    final existing = _incomes[idx];
    final nextCurrency = currency?.trim().toUpperCase() ?? existing.currency;
    final nextAmount = amount ?? existing.amount;
    final nextRate = nextCurrency == _profile.baseCurrency
        ? 1.0
        : (exchangeRate ??
            (nextCurrency != existing.currency
                ? _rate(nextCurrency, _profile.baseCurrency)
                : existing.exchangeRate));
    final updated = IncomeDto(
      id: existing.id,
      title: title?.trim() ?? existing.title,
      source: source?.trim() ?? existing.source,
      amount: nextAmount,
      currency: nextCurrency,
      exchangeRate: nextRate,
      baseCurrency: _profile.baseCurrency,
      baseAmount: double.parse((nextAmount * nextRate).toStringAsFixed(2)),
      incomeDate: incomeDate != null
          ? DateTime(incomeDate.year, incomeDate.month, incomeDate.day)
          : existing.incomeDate,
      note: note?.trim() ?? existing.note,
    );
    _incomes[idx] = updated;
    return updated;
  }

  @override
  Future<void> deleteIncome(String id) async {
    _incomes.removeWhere((i) => i.id == id);
  }
}

/// Builds a pre-authenticated test [ProviderScope] override list backed by
/// [FakeFinanceApiClient] and [InMemoryAuthSessionStorage].
List<Override> authenticatedTestOverrides({
  FakeFinanceApiClient? api,
  InMemoryAuthSessionStorage? storage,
  List<Override> extra = const [],
}) {
  final fakeApi = api ?? FakeFinanceApiClient();
  final memStorage = storage ?? InMemoryAuthSessionStorage();
  return [
    financeApiClientProvider.overrideWithValue(fakeApi),
    authSessionStorageProvider.overrideWithValue(memStorage),
    appBootstrapDataProvider.overrideWithValue(
      const AppBootstrapData(
        session: StoredAuthSession(
          isAuthenticated: true,
          userId: 'user-1',
          userName: 'Alex',
          userEmail: 'alex@example.com',
          accessToken: 'fake-access-token',
          refreshToken: 'fake-refresh-token',
        ),
        preferences: StoredUserPreferences(
          themeMode: ThemeMode.system,
          localeCode: 'en',
          baseCurrency: 'MYR',
          defaultMonthlyRevenue: 5800.0,
        ),
      ),
    ),
    ...extra,
  ];
}
