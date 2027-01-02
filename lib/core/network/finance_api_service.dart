import 'package:dio/dio.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../utils/icon_color_mapper.dart';
import 'api_client.dart';

// ---------------------------------------------------------------------------
// API Response Models (1-to-1 with Spring Boot /api/v1 JSON contracts)
// ---------------------------------------------------------------------------

class UserProfileDto {
  const UserProfileDto({
    required this.id,
    required this.email,
    required this.displayName,
    required this.baseCurrency,
    required this.defaultMonthlyRevenue,
    required this.themeMode,
    required this.language,
    this.spendingWarningMode = 'NONE',
    this.spendingWarningValue,
  });

  final String id;
  final String email;
  final String displayName;
  final String baseCurrency;
  final double defaultMonthlyRevenue;
  final ThemeMode themeMode;
  final String language;
  final String spendingWarningMode;
  final double? spendingWarningValue;

  factory UserProfileDto.fromJson(Map<String, dynamic> json) {
    final rawTheme = (json['themeMode'] as String? ?? 'SYSTEM').toUpperCase();
    final themeMode = switch (rawTheme) {
      'LIGHT' => ThemeMode.light,
      'DARK' => ThemeMode.dark,
      _ => ThemeMode.system,
    };
    final rawLang = (json['language'] as String? ?? 'en').toLowerCase();
    final rawWarnMode =
        (json['spendingWarningMode'] as String? ?? 'NONE').toUpperCase();
    return UserProfileDto(
      id: json['id'].toString(),
      email: (json['email'] as String? ?? '').trim(),
      displayName: (json['displayName'] as String? ?? '').trim(),
      baseCurrency: (json['baseCurrency'] as String? ?? 'MYR').toUpperCase(),
      defaultMonthlyRevenue:
          (json['defaultMonthlyRevenue'] as num? ?? 0).toDouble(),
      themeMode: themeMode,
      language: rawLang == 'zh' ? 'zh' : 'en',
      spendingWarningMode: rawWarnMode,
      spendingWarningValue: (json['spendingWarningValue'] as num?)?.toDouble(),
    );
  }
}

class AuthSessionDto {
  const AuthSessionDto({
    required this.accessToken,
    required this.refreshToken,
    required this.expiresIn,
    required this.user,
  });

  final String accessToken;
  final String refreshToken;
  final int expiresIn;
  final UserProfileDto user;

  factory AuthSessionDto.fromJson(Map<String, dynamic> json) {
    return AuthSessionDto(
      accessToken: json['accessToken'] as String? ?? '',
      refreshToken: json['refreshToken'] as String? ?? '',
      expiresIn: (json['expiresIn'] as num? ?? 900).toInt(),
      user: UserProfileDto.fromJson(json['user'] as Map<String, dynamic>),
    );
  }
}

class ForgotPasswordResultDto {
  const ForgotPasswordResultDto({
    required this.message,
    required this.expiresInMinutes,
  });

  final String message;
  final int expiresInMinutes;

  factory ForgotPasswordResultDto.fromJson(Map<String, dynamic> json) {
    return ForgotPasswordResultDto(
      message: (json['message'] as String? ?? '').trim(),
      expiresInMinutes: (json['expiresInMinutes'] as num? ?? 15).toInt(),
    );
  }
}

class ResetPasswordResultDto {
  const ResetPasswordResultDto({required this.message});

  final String message;

  factory ResetPasswordResultDto.fromJson(Map<String, dynamic> json) {
    return ResetPasswordResultDto(
      message: (json['message'] as String? ?? '').trim(),
    );
  }
}

class IncomeDto {
  const IncomeDto({
    required this.id,
    required this.title,
    required this.source,
    required this.amount,
    required this.currency,
    required this.exchangeRate,
    required this.baseCurrency,
    required this.baseAmount,
    required this.incomeDate,
    required this.note,
  });

  final String id;
  final String title;
  final String source;
  final double amount;
  final String currency;
  final double exchangeRate;
  final String baseCurrency;
  final double baseAmount;
  final DateTime incomeDate;
  final String note;

  factory IncomeDto.fromJson(Map<String, dynamic> json) {
    return IncomeDto(
      id: json['id'].toString(),
      title: (json['title'] as String? ?? '').trim(),
      source: (json['source'] as String? ?? '').trim(),
      amount: (json['amount'] as num? ?? 0).toDouble(),
      currency: (json['currency'] as String? ?? 'MYR').toUpperCase(),
      exchangeRate: (json['exchangeRate'] as num? ?? 1).toDouble(),
      baseCurrency: (json['baseCurrency'] as String? ?? 'MYR').toUpperCase(),
      baseAmount: (json['baseAmount'] as num? ?? 0).toDouble(),
      incomeDate: DateTime.tryParse(json['incomeDate']?.toString() ?? '') ??
          DateTime.now(),
      note: (json['note'] as String?) ?? '',
    );
  }
}

class FixedExpenseDto {
  const FixedExpenseDto({
    required this.id,
    required this.categoryId,
    required this.categoryName,
    required this.categoryIconKey,
    required this.categoryColorHex,
    required this.paymentMethodId,
    required this.paymentMethodName,
    required this.paymentMethodIconKey,
    required this.title,
    required this.amount,
    required this.currency,
    required this.dayOfMonth,
    required this.active,
    required this.note,
  });

  final String id;
  final String categoryId;
  final String categoryName;
  final String categoryIconKey;
  final String categoryColorHex;
  final String paymentMethodId;
  final String paymentMethodName;
  final String paymentMethodIconKey;
  final String title;
  final double amount;
  final String currency;
  final int dayOfMonth;
  final bool active;
  final String note;

  factory FixedExpenseDto.fromJson(Map<String, dynamic> json) {
    return FixedExpenseDto(
      id: json['id'].toString(),
      categoryId: json['categoryId'].toString(),
      categoryName: (json['categoryName'] as String? ?? '').trim(),
      categoryIconKey: (json['categoryIcon'] as String? ?? 'receipt').trim(),
      categoryColorHex: (json['categoryColor'] as String? ?? '#6B7280').trim(),
      paymentMethodId: json['paymentMethodId'].toString(),
      paymentMethodName: (json['paymentMethodName'] as String? ?? '').trim(),
      paymentMethodIconKey:
          (json['paymentMethodIcon'] as String? ?? 'wallet').trim(),
      title: (json['title'] as String? ?? '').trim(),
      amount: (json['amount'] as num? ?? 0).toDouble(),
      currency: (json['currency'] as String? ?? 'MYR').toUpperCase(),
      dayOfMonth: (json['dayOfMonth'] as num? ?? 1).toInt(),
      active: json['active'] as bool? ?? true,
      note: (json['note'] as String?) ?? '',
    );
  }
}

class ApplyFixedExpensesDto {
  const ApplyFixedExpensesDto({
    required this.yearMonth,
    required this.appliedCount,
    required this.createdExpenses,
  });

  final String yearMonth;
  final int appliedCount;
  final List<ExpenseDto> createdExpenses;

  factory ApplyFixedExpensesDto.fromJson(Map<String, dynamic> json) {
    final rawList = json['createdExpenses'] as List<dynamic>? ?? const [];
    return ApplyFixedExpensesDto(
      yearMonth: (json['yearMonth'] as String? ?? '').trim(),
      appliedCount: (json['appliedCount'] as num? ?? 0).toInt(),
      createdExpenses: rawList
          .whereType<Map<String, dynamic>>()
          .map(ExpenseDto.fromJson)
          .toList(),
    );
  }
}

class MonthlyRevenueDto {
  const MonthlyRevenueDto({
    required this.yearMonth,
    required this.amount,
    required this.currency,
    required this.isDefault,
    required this.note,
  });

  final String yearMonth;
  final double amount;
  final String currency;
  final bool isDefault;
  final String note;

  factory MonthlyRevenueDto.fromJson(Map<String, dynamic> json) {
    return MonthlyRevenueDto(
      yearMonth: json['yearMonth'] as String? ?? '',
      amount: (json['amount'] as num? ?? 0).toDouble(),
      currency: (json['currency'] as String? ?? 'MYR').toUpperCase(),
      isDefault: json['isDefault'] as bool? ?? true,
      note: (json['note'] as String?) ?? '',
    );
  }
}

class CategoryDto {
  const CategoryDto({
    required this.id,
    required this.name,
    required this.iconKey,
    required this.colorHex,
    required this.isSystem,
    required this.isArchived,
  });

  final String id;
  final String name;
  final String? iconKey;
  final String? colorHex;
  final bool isSystem;
  final bool isArchived;

  factory CategoryDto.fromJson(Map<String, dynamic> json) {
    return CategoryDto(
      id: json['id'].toString(),
      name: (json['name'] as String? ?? '').trim(),
      iconKey: json['icon'] as String?,
      colorHex: json['color'] as String?,
      isSystem: json['isSystem'] as bool? ?? false,
      isArchived: json['isArchived'] as bool? ?? false,
    );
  }
}

class PaymentMethodDto {
  const PaymentMethodDto({
    required this.id,
    required this.name,
    required this.iconKey,
    required this.isSystem,
    required this.isArchived,
  });

  final String id;
  final String name;
  final String? iconKey;
  final bool isSystem;
  final bool isArchived;

  factory PaymentMethodDto.fromJson(Map<String, dynamic> json) {
    return PaymentMethodDto(
      id: json['id'].toString(),
      name: (json['name'] as String? ?? '').trim(),
      iconKey: json['icon'] as String?,
      isSystem: json['isSystem'] as bool? ?? false,
      isArchived: json['isArchived'] as bool? ?? false,
    );
  }
}

class ExpenseSplitDto {
  const ExpenseSplitDto({
    required this.id,
    required this.userId,
    required this.displayName,
    required this.shareAmount,
    required this.isSettled,
  });

  final String id;
  final String userId;
  final String displayName;
  final double shareAmount;
  final bool isSettled;

  factory ExpenseSplitDto.fromJson(Map<String, dynamic> json) {
    return ExpenseSplitDto(
      id: json['id']?.toString() ?? '',
      userId: json['userId']?.toString() ?? '',
      displayName: (json['displayName'] as String? ?? '').trim(),
      shareAmount: (json['shareAmount'] as num? ?? 0).toDouble(),
      isSettled: json['isSettled'] as bool? ?? false,
    );
  }
}

class ExpenseSplitInput {
  const ExpenseSplitInput({
    required this.userId,
    required this.shareAmount,
  });

  final String userId;
  final double shareAmount;
}

class ExpenseDto {
  const ExpenseDto({
    required this.id,
    required this.usageMode,
    this.groupId,
    required this.paidByUserId,
    required this.paidByDisplayName,
    required this.categoryId,
    required this.categoryName,
    this.categoryIconKey,
    this.categoryColorHex,
    required this.paymentMethodId,
    required this.paymentMethodName,
    this.paymentMethodIconKey,
    required this.amount,
    required this.currency,
    required this.exchangeRate,
    required this.baseCurrency,
    required this.baseAmount,
    this.groupCurrency,
    this.groupAmount,
    required this.expenseDate,
    this.title = '',
    required this.note,
    this.splitMode = 'SHARED',
    this.splits = const [],
  });

  final String id;
  final String usageMode;
  final String? groupId;
  final String paidByUserId;
  final String paidByDisplayName;
  final String categoryId;
  final String categoryName;
  final String? categoryIconKey;
  final String? categoryColorHex;
  final String paymentMethodId;
  final String paymentMethodName;
  final String? paymentMethodIconKey;
  final double amount;
  final String currency;
  final double exchangeRate;
  final String baseCurrency;
  final double baseAmount;
  final String? groupCurrency;
  final double? groupAmount;
  final DateTime expenseDate;
  final String title;
  final String note;
  final String splitMode;
  final List<ExpenseSplitDto> splits;

  factory ExpenseDto.fromJson(Map<String, dynamic> json) {
    final cat = json['category'] as Map<String, dynamic>? ?? const {};
    final pm = json['paymentMethod'] as Map<String, dynamic>? ?? const {};
    final rawDate = (json['expenseDate'] as String? ?? '').trim();
    final parsedDate = DateTime.tryParse(rawDate) ?? DateTime.now();
    final rawSplits = json['splits'] as List<dynamic>? ?? const [];

    return ExpenseDto(
      id: json['id'].toString(),
      usageMode: (json['usageMode'] as String? ?? 'DAILY').toUpperCase(),
      groupId: json['groupId']?.toString(),
      paidByUserId: json['paidByUserId']?.toString() ?? '',
      paidByDisplayName: (json['paidByDisplayName'] as String? ?? '').trim(),
      categoryId: cat['id']?.toString() ?? '',
      categoryName: (cat['name'] as String? ?? '').trim(),
      categoryIconKey: cat['icon'] as String?,
      categoryColorHex: cat['color'] as String?,
      paymentMethodId: pm['id']?.toString() ?? '',
      paymentMethodName: (pm['name'] as String? ?? '').trim(),
      paymentMethodIconKey: pm['icon'] as String?,
      amount: (json['amount'] as num? ?? 0).toDouble(),
      currency: (json['currency'] as String? ?? 'MYR').toUpperCase(),
      exchangeRate: (json['exchangeRate'] as num? ?? 1).toDouble(),
      baseCurrency: (json['baseCurrency'] as String? ?? 'MYR').toUpperCase(),
      baseAmount: (json['baseAmount'] as num? ?? 0).toDouble(),
      groupCurrency: (json['groupCurrency'] as String?)?.toUpperCase(),
      groupAmount: (json['groupAmount'] as num?)?.toDouble(),
      expenseDate: DateTime(parsedDate.year, parsedDate.month, parsedDate.day),
      title: (json['title'] as String? ?? '').trim(),
      note: (json['note'] as String?) ?? '',
      splitMode: (json['splitMode'] as String? ?? 'SHARED').toUpperCase(),
      splits: rawSplits
          .whereType<Map<String, dynamic>>()
          .map(ExpenseSplitDto.fromJson)
          .toList(),
    );
  }
}

class PagedExpensesDto {
  const PagedExpensesDto({
    required this.content,
    required this.page,
    required this.size,
    required this.totalElements,
    required this.totalPages,
    required this.last,
  });

  final List<ExpenseDto> content;
  final int page;
  final int size;
  final int totalElements;
  final int totalPages;
  final bool last;

  factory PagedExpensesDto.fromJson(Map<String, dynamic> json) {
    final rawList = json['content'] as List<dynamic>? ?? const [];
    return PagedExpensesDto(
      content: rawList
          .whereType<Map<String, dynamic>>()
          .map(ExpenseDto.fromJson)
          .toList(),
      page: (json['page'] as num? ?? 0).toInt(),
      size: (json['size'] as num? ?? 20).toInt(),
      totalElements: (json['totalElements'] as num? ?? 0).toInt(),
      totalPages: (json['totalPages'] as num? ?? 0).toInt(),
      last: json['last'] as bool? ?? true,
    );
  }
}

class GroupDto {
  const GroupDto({
    required this.id,
    required this.name,
    required this.description,
    required this.mode,
    this.inviteCode,
    required this.currency,
    this.homeCurrency,
    required this.budgetAmount,
    required this.totalSpent,
    required this.remainingAmount,
    this.startDate,
    this.endDate,
    required this.isArchived,
    required this.ownerId,
    required this.role,
    required this.memberCount,
    required this.createdAt,
    required this.updatedAt,
  });

  final String id;
  final String name;
  final String description;
  final String mode;
  final String? inviteCode;
  final String currency;
  final String? homeCurrency;
  final double budgetAmount;
  final double totalSpent;
  final double remainingAmount;
  final DateTime? startDate;
  final DateTime? endDate;
  final bool isArchived;
  final String ownerId;
  final String role;
  final int memberCount;
  final DateTime createdAt;
  final DateTime updatedAt;

  factory GroupDto.fromJson(Map<String, dynamic> json) {
    final now = DateTime.now();
    return GroupDto(
      id: json['id'].toString(),
      name: (json['name'] as String? ?? '').trim(),
      description: (json['description'] as String?) ?? '',
      mode: (json['mode'] as String? ?? 'PERSONAL').toUpperCase(),
      inviteCode: json['inviteCode'] as String?,
      currency: (json['currency'] as String? ?? 'MYR').toUpperCase(),
      homeCurrency: (json['homeCurrency'] as String?)?.trim().isNotEmpty == true
          ? (json['homeCurrency'] as String).trim().toUpperCase()
          : null,
      budgetAmount: (json['budgetAmount'] as num? ?? 0).toDouble(),
      totalSpent: (json['totalSpent'] as num? ?? 0).toDouble(),
      remainingAmount: (json['remainingAmount'] as num? ?? 0).toDouble(),
      startDate: json['startDate'] != null
          ? DateTime.tryParse(json['startDate'].toString())
          : null,
      endDate: json['endDate'] != null
          ? DateTime.tryParse(json['endDate'].toString())
          : null,
      isArchived: json['isArchived'] as bool? ?? false,
      ownerId: json['ownerId']?.toString() ?? '',
      role: (json['role'] as String? ?? 'OWNER').toUpperCase(),
      memberCount: (json['memberCount'] as num? ?? 1).toInt(),
      createdAt:
          DateTime.tryParse(json['createdAt']?.toString() ?? '') ?? now,
      updatedAt:
          DateTime.tryParse(json['updatedAt']?.toString() ?? '') ?? now,
    );
  }
}

class MemberBalanceDto {
  const MemberBalanceDto({
    required this.userId,
    required this.displayName,
    required this.totalPaid,
    required this.totalShare,
    required this.netBalance,
  });

  final String userId;
  final String displayName;
  final double totalPaid;
  final double totalShare;
  final double netBalance;

  factory MemberBalanceDto.fromJson(Map<String, dynamic> json) {
    return MemberBalanceDto(
      userId: json['userId']?.toString() ?? '',
      displayName: (json['displayName'] as String? ?? '').trim(),
      totalPaid: (json['totalPaid'] as num? ?? 0).toDouble(),
      totalShare: (json['totalShare'] as num? ?? 0).toDouble(),
      netBalance: (json['netBalance'] as num? ?? 0).toDouble(),
    );
  }
}

class SettlementTransferDto {
  const SettlementTransferDto({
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

  factory SettlementTransferDto.fromJson(Map<String, dynamic> json) {
    return SettlementTransferDto(
      fromUserId: json['fromUserId']?.toString() ?? '',
      fromDisplayName: (json['fromDisplayName'] as String? ?? '').trim(),
      toUserId: json['toUserId']?.toString() ?? '',
      toDisplayName: (json['toDisplayName'] as String? ?? '').trim(),
      amount: (json['amount'] as num? ?? 0).toDouble(),
    );
  }
}

class GroupSettlementDto {
  const GroupSettlementDto({
    required this.groupId,
    required this.currency,
    required this.totalGroupSpending,
    this.sharedSpending = 0.0,
    this.selfPaySpending = 0.0,
    required this.memberBalances,
    this.transfers = const [],
  });

  final String groupId;
  final String currency;
  final double totalGroupSpending;
  final double sharedSpending;
  final double selfPaySpending;
  final List<MemberBalanceDto> memberBalances;
  final List<SettlementTransferDto> transfers;

  factory GroupSettlementDto.fromJson(Map<String, dynamic> json) {
    final balances = json['memberBalances'] as List<dynamic>? ?? const [];
    final transfers = json['transfers'] as List<dynamic>? ?? const [];
    final total = (json['totalGroupSpending'] as num? ?? 0).toDouble();
    final selfPay = (json['selfPaySpending'] as num? ?? 0).toDouble();
    final shared = json['sharedSpending'] != null
        ? (json['sharedSpending'] as num).toDouble()
        : (total - selfPay);
    return GroupSettlementDto(
      groupId: json['groupId']?.toString() ?? '',
      currency: (json['currency'] as String? ?? 'MYR').toUpperCase(),
      totalGroupSpending: total,
      sharedSpending: shared,
      selfPaySpending: selfPay,
      memberBalances: balances
          .whereType<Map<String, dynamic>>()
          .map(MemberBalanceDto.fromJson)
          .toList(),
      transfers: transfers
          .whereType<Map<String, dynamic>>()
          .map(SettlementTransferDto.fromJson)
          .toList(),
    );
  }
}

class ExchangeRatesDto {
  const ExchangeRatesDto({
    required this.base,
    required this.rates,
    required this.updatedAt,
  });

  final String base;
  final Map<String, double> rates;
  final DateTime updatedAt;

  factory ExchangeRatesDto.fromJson(Map<String, dynamic> json) {
    final rawRates = json['rates'] as Map<String, dynamic>? ?? const {};
    final parsedRates = <String, double>{};
    for (final entry in rawRates.entries) {
      if (entry.value is num) {
        parsedRates[entry.key.toUpperCase()] = (entry.value as num).toDouble();
      }
    }
    return ExchangeRatesDto(
      base: (json['base'] as String? ?? 'MYR').toUpperCase(),
      rates: parsedRates,
      updatedAt:
          DateTime.tryParse(json['updatedAt']?.toString() ?? '') ??
              DateTime.now(),
    );
  }
}

class CurrencyConversionDto {
  const CurrencyConversionDto({
    required this.from,
    required this.to,
    required this.amount,
    required this.rate,
    required this.convertedAmount,
    required this.updatedAt,
  });

  final String from;
  final String to;
  final double amount;
  final double rate;
  final double convertedAmount;
  final DateTime updatedAt;

  factory CurrencyConversionDto.fromJson(Map<String, dynamic> json) {
    return CurrencyConversionDto(
      from: (json['from'] as String? ?? '').toUpperCase(),
      to: (json['to'] as String? ?? '').toUpperCase(),
      amount: (json['amount'] as num? ?? 0).toDouble(),
      rate: (json['rate'] as num? ?? 1).toDouble(),
      convertedAmount: (json['convertedAmount'] as num? ?? 0).toDouble(),
      updatedAt:
          DateTime.tryParse(json['updatedAt']?.toString() ?? '') ??
              DateTime.now(),
    );
  }
}

class MonthlyTrendPointDto {
  const MonthlyTrendPointDto({
    required this.month,
    required this.monthlyRevenue,
    required this.isDefaultRevenue,
    required this.totalSpending,
    required this.totalSaved,
    required this.savingsRate,
  });

  final String month;
  final double monthlyRevenue;
  final bool isDefaultRevenue;
  final double totalSpending;
  final double totalSaved;
  final double savingsRate;

  factory MonthlyTrendPointDto.fromJson(Map<String, dynamic> json) {
    return MonthlyTrendPointDto(
      month: (json['month'] as String? ?? '').trim(),
      monthlyRevenue: (json['monthlyRevenue'] as num? ?? 0).toDouble(),
      isDefaultRevenue: json['isDefaultRevenue'] as bool? ?? true,
      totalSpending: (json['totalSpending'] as num? ?? 0).toDouble(),
      totalSaved: (json['totalSaved'] as num? ?? 0).toDouble(),
      savingsRate: (json['savingsRate'] as num? ?? 0).toDouble(),
    );
  }
}

class MonthlyTrendsDto {
  const MonthlyTrendsDto({
    required this.currency,
    required this.points,
  });

  final String currency;
  final List<MonthlyTrendPointDto> points;

  factory MonthlyTrendsDto.fromJson(Map<String, dynamic> json) {
    final rawPoints = json['points'] as List<dynamic>? ?? const [];
    return MonthlyTrendsDto(
      currency: (json['currency'] as String? ?? 'MYR').toUpperCase(),
      points: rawPoints
          .whereType<Map<String, dynamic>>()
          .map(MonthlyTrendPointDto.fromJson)
          .toList(),
    );
  }
}

class BootstrapDto {
  const BootstrapDto({
    required this.profile,
    required this.categories,
    required this.paymentMethods,
    required this.groups,
    required this.dailyExpenses,
    required this.groupExpenses,
    required this.groupSettlements,
    required this.monthlyRevenue,
    required this.fixedExpenses,
    this.incomes = const [],
    this.exchangeRates,
  });

  final UserProfileDto profile;
  final List<CategoryDto> categories;
  final List<PaymentMethodDto> paymentMethods;
  final List<GroupDto> groups;
  final List<ExpenseDto> dailyExpenses;
  final List<ExpenseDto> groupExpenses;
  final Map<String, GroupSettlementDto> groupSettlements;
  final MonthlyRevenueDto monthlyRevenue;
  final List<FixedExpenseDto> fixedExpenses;
  final List<IncomeDto> incomes;
  final ExchangeRatesDto? exchangeRates;

  static BootstrapDto? tryFromJson(Map<String, dynamic>? json) {
    if (json == null || json['profile'] is! Map<String, dynamic>) {
      return null;
    }
    final rawSettlements =
        json['groupSettlements'] as Map<String, dynamic>? ?? const {};
    final settlements = <String, GroupSettlementDto>{};
    for (final entry in rawSettlements.entries) {
      if (entry.value is Map<String, dynamic>) {
        settlements[entry.key] = GroupSettlementDto.fromJson(
          entry.value as Map<String, dynamic>,
        );
      }
    }
    final rawRates = json['exchangeRates'];
    return BootstrapDto(
      profile: UserProfileDto.fromJson(
        json['profile'] as Map<String, dynamic>,
      ),
      categories: (json['categories'] as List<dynamic>? ?? const [])
          .whereType<Map<String, dynamic>>()
          .map(CategoryDto.fromJson)
          .toList(),
      paymentMethods: (json['paymentMethods'] as List<dynamic>? ?? const [])
          .whereType<Map<String, dynamic>>()
          .map(PaymentMethodDto.fromJson)
          .toList(),
      groups: (json['groups'] as List<dynamic>? ?? const [])
          .whereType<Map<String, dynamic>>()
          .map(GroupDto.fromJson)
          .toList(),
      dailyExpenses: (json['dailyExpenses'] as List<dynamic>? ?? const [])
          .whereType<Map<String, dynamic>>()
          .map(ExpenseDto.fromJson)
          .toList(),
      groupExpenses: (json['groupExpenses'] as List<dynamic>? ?? const [])
          .whereType<Map<String, dynamic>>()
          .map(ExpenseDto.fromJson)
          .toList(),
      groupSettlements: settlements,
      monthlyRevenue: MonthlyRevenueDto.fromJson(
        json['monthlyRevenue'] as Map<String, dynamic>? ?? const {},
      ),
      fixedExpenses: (json['fixedExpenses'] as List<dynamic>? ?? const [])
          .whereType<Map<String, dynamic>>()
          .map(FixedExpenseDto.fromJson)
          .toList(),
      incomes: (json['incomes'] as List<dynamic>? ?? const [])
          .whereType<Map<String, dynamic>>()
          .map(IncomeDto.fromJson)
          .toList(),
      exchangeRates: rawRates is Map<String, dynamic>
          ? ExchangeRatesDto.fromJson(rawRates)
          : null,
    );
  }
}

// ---------------------------------------------------------------------------
// Abstract API Contract (implemented by DioFinanceApiClient; fakeable in tests)
// ---------------------------------------------------------------------------

abstract class FinanceApiClient {
  /// Best-effort background ping to wake serverless backends (e.g., Cloud Run)
  /// while the user is filling in auth forms. Never throws.
  Future<void> warmUp();

  /// Single-request combined hydration payload. Returns `null` if the server
  /// does not yet support `/api/v1/bootstrap` so callers can fall back cleanly.
  Future<BootstrapDto?> getBootstrap({
    required String month,
    required String applyMonth,
  });

  Future<AuthSessionDto> login({
    required String email,
    required String password,
  });

  Future<AuthSessionDto> register({
    required String email,
    required String password,
    required String displayName,
    required String baseCurrency,
    required double defaultMonthlyRevenue,
    ThemeMode? themeMode,
    String? language,
    String? idempotencyKey,
  });

  Future<void> logout({String? refreshToken});

  Future<ForgotPasswordResultDto> forgotPassword({required String email});

  Future<ResetPasswordResultDto> resetPassword({
    required String email,
    required String code,
    required String newPassword,
  });

  Future<void> changePassword({
    required String currentPassword,
    required String newPassword,
  });

  Future<UserProfileDto> getMe();

  Future<UserProfileDto> updateMe({
    String? displayName,
    String? baseCurrency,
    double? defaultMonthlyRevenue,
    ThemeMode? themeMode,
    String? language,
    String? spendingWarningMode,
    double? spendingWarningValue,
  });

  Future<MonthlyRevenueDto> getMonthlyRevenue(String yearMonth);

  Future<MonthlyRevenueDto> upsertMonthlyRevenue({
    required String yearMonth,
    required double amount,
    String? note,
  });

  Future<void> deleteMonthlyRevenue(String yearMonth);

  Future<List<CategoryDto>> listCategories();

  Future<CategoryDto> createCategory({
    required String name,
    required IconData icon,
    required Color color,
  });

  Future<CategoryDto> updateCategory({
    required String id,
    required String name,
    required IconData icon,
    required Color color,
  });

  Future<void> deleteCategory(String id);

  Future<List<PaymentMethodDto>> listPaymentMethods();

  Future<PaymentMethodDto> createPaymentMethod({
    required String name,
    required IconData icon,
  });

  Future<PaymentMethodDto> updatePaymentMethod({
    required String id,
    required String name,
    required IconData icon,
  });

  Future<void> deletePaymentMethod(String id);

  Future<PagedExpensesDto> listExpenses({
    String? usageMode,
    String? groupId,
    int page = 0,
    int size = 100,
  });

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
  });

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
  });

  Future<void> deleteExpense(String id);

  Future<List<GroupDto>> listGroups();

  Future<GroupDto> createGroup({
    required String name,
    required String description,
    required String mode,
    required String currency,
    String? homeCurrency,
    required double budgetAmount,
    DateTime? startDate,
    DateTime? endDate,
  });

  Future<GroupDto> joinGroup(String inviteCode);

  Future<GroupDto> updateGroup({
    required String id,
    required String name,
    required String description,
    required String mode,
    required String currency,
    String? homeCurrency,
    required double budgetAmount,
  });

  Future<GroupDto> regenerateInviteCode(String groupId);

  Future<void> deleteGroup(String groupId);

  Future<void> removeOrLeaveGroupMember({
    required String groupId,
    required String userId,
  });

  Future<List<ExpenseSplitDto>> settleExpenseMember({
    required String groupId,
    required String expenseId,
    required String userId,
    required bool settled,
  });

  Future<GroupSettlementDto> getGroupSettlements(String groupId);

  Future<MonthlyTrendsDto> getMonthlyTrends({int months = 6, String? endMonth});

  Future<ExchangeRatesDto> getExchangeRates({String? base});

  Future<CurrencyConversionDto> convertCurrency({
    required String from,
    required String to,
    required double amount,
  });

  Future<List<FixedExpenseDto>> listFixedExpenses();

  Future<FixedExpenseDto> createFixedExpense({
    required String categoryId,
    required String paymentMethodId,
    required String title,
    required double amount,
    required String currency,
    required int dayOfMonth,
    bool active = true,
    String note = '',
  });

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
  });

  Future<void> deleteFixedExpense(String id);

  Future<ApplyFixedExpensesDto> applyFixedExpenses({String? yearMonth});

  Future<List<IncomeDto>> listIncomes({DateTime? from, DateTime? to});

  Future<IncomeDto> createIncome({
    required String title,
    String source = '',
    required double amount,
    required String currency,
    double? exchangeRate,
    required DateTime incomeDate,
    String note = '',
  });

  Future<IncomeDto> updateIncome({
    required String id,
    String? title,
    String? source,
    double? amount,
    String? currency,
    double? exchangeRate,
    DateTime? incomeDate,
    String? note,
  });

  Future<void> deleteIncome(String id);
}

// ---------------------------------------------------------------------------
// Production Dio Implementation
// ---------------------------------------------------------------------------

class DioFinanceApiClient implements FinanceApiClient {
  DioFinanceApiClient(this._dio);

  final Dio _dio;
  DateTime? _lastWarmUpAt;

  static const Duration _authReceiveTimeout = Duration(seconds: 60);
  static const Duration _warmUpDebounce = Duration(seconds: 30);

  static String _themeToApi(ThemeMode mode) => switch (mode) {
        ThemeMode.light => 'LIGHT',
        ThemeMode.dark => 'DARK',
        ThemeMode.system => 'SYSTEM',
      };

  static String _formatDate(DateTime date) {
    final y = date.year.toString().padLeft(4, '0');
    final m = date.month.toString().padLeft(2, '0');
    final d = date.day.toString().padLeft(2, '0');
    return '$y-$m-$d';
  }

  /// Rounds monetary values to 2 decimal places (`NUMERIC(14, 2)` on backend).
  static double _roundMoney(double value) =>
      double.parse(value.toStringAsFixed(2));

  /// Rounds exchange rates to 6 decimal places (`NUMERIC(18, 6)` on backend).
  static double _roundRate(double value) =>
      double.parse(value.toStringAsFixed(6));

  Future<T> _guard<T>(Future<T> Function() action) async {
    try {
      return await action();
    } on DioException catch (e) {
      throw ApiException.fromDio(e);
    }
  }

  @override
  Future<void> warmUp() async {
    final now = DateTime.now();
    if (_lastWarmUpAt != null &&
        now.difference(_lastWarmUpAt!) < _warmUpDebounce) {
      return;
    }
    _lastWarmUpAt = now;

    final baseUri = Uri.tryParse(_dio.options.baseUrl);
    if (baseUri == null || !baseUri.hasScheme || baseUri.host.isEmpty) return;

    final healthUri = baseUri.replace(
      path: '/actuator/health',
      queryParameters: null,
      fragment: null,
    );
    try {
      await _dio.getUri<dynamic>(
        healthUri,
        options: Options(
          receiveTimeout: const Duration(seconds: 35),
          extra: const {'_skipAuth': true},
        ),
      );
    } catch (_) {
      // Best-effort warm-up only; ignore network/cold-start errors silently.
    }
  }

  @override
  Future<BootstrapDto?> getBootstrap({
    required String month,
    required String applyMonth,
  }) async {
    try {
      final res = await _dio.get<Map<String, dynamic>>(
        '/bootstrap',
        queryParameters: {
          'month': month,
          'applyMonth': applyMonth,
        },
      );
      return BootstrapDto.tryFromJson(res.data);
    } on DioException catch (e) {
      if (e.response?.statusCode == 404) {
        return null;
      }
      throw ApiException.fromDio(e);
    }
  }

  @override
  Future<AuthSessionDto> login({
    required String email,
    required String password,
  }) =>
      _guard(() async {
        final res = await _dio.post<Map<String, dynamic>>(
          '/auth/login',
          data: {
            'email': email.trim(),
            'password': password,
          },
          options: Options(receiveTimeout: _authReceiveTimeout),
        );
        return AuthSessionDto.fromJson(res.data!);
      });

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
  }) =>
      _guard(() async {
        final trimmedKey = idempotencyKey?.trim();
        final res = await _dio.post<Map<String, dynamic>>(
          '/auth/register',
          data: {
            'email': email.trim(),
            'password': password,
            'displayName': displayName.trim(),
            'baseCurrency': baseCurrency.trim().toUpperCase(),
            'defaultMonthlyRevenue': _roundMoney(defaultMonthlyRevenue),
            if (themeMode != null) 'themeMode': _themeToApi(themeMode),
            'language': ?language,
          },
          options: Options(
            receiveTimeout: _authReceiveTimeout,
            headers: {
              if (trimmedKey != null && trimmedKey.isNotEmpty)
                'Idempotency-Key': trimmedKey,
            },
          ),
        );
        return AuthSessionDto.fromJson(res.data!);
      });

  @override
  Future<void> logout({String? refreshToken}) => _guard(() async {
        await _dio.post<void>(
          '/auth/logout',
          data: refreshToken != null && refreshToken.isNotEmpty
              ? {'refreshToken': refreshToken}
              : null,
        );
      });

  @override
  Future<ForgotPasswordResultDto> forgotPassword({required String email}) =>
      _guard(() async {
        final res = await _dio.post<Map<String, dynamic>>(
          '/auth/forgot-password',
          data: {'email': email.trim()},
        );
        return ForgotPasswordResultDto.fromJson(res.data ?? const {});
      });

  @override
  Future<ResetPasswordResultDto> resetPassword({
    required String email,
    required String code,
    required String newPassword,
  }) =>
      _guard(() async {
        final res = await _dio.post<Map<String, dynamic>>(
          '/auth/reset-password',
          data: {
            'email': email.trim(),
            'code': code.trim(),
            'newPassword': newPassword,
          },
        );
        return ResetPasswordResultDto.fromJson(res.data ?? const {});
      });

  @override
  Future<void> changePassword({
    required String currentPassword,
    required String newPassword,
  }) =>
      _guard(() async {
        await _dio.post<void>(
          '/auth/change-password',
          data: {
            'currentPassword': currentPassword,
            'newPassword': newPassword,
          },
        );
      });

  @override
  Future<UserProfileDto> getMe() => _guard(() async {
        final res = await _dio.get<Map<String, dynamic>>('/users/me');
        return UserProfileDto.fromJson(res.data!);
      });

  @override
  Future<UserProfileDto> updateMe({
    String? displayName,
    String? baseCurrency,
    double? defaultMonthlyRevenue,
    ThemeMode? themeMode,
    String? language,
    String? spendingWarningMode,
    double? spendingWarningValue,
  }) =>
      _guard(() async {
        final body = <String, dynamic>{
          if (displayName != null) 'displayName': displayName.trim(),
          if (baseCurrency != null)
            'baseCurrency': baseCurrency.trim().toUpperCase(),
          if (defaultMonthlyRevenue != null)
            'defaultMonthlyRevenue': _roundMoney(defaultMonthlyRevenue),
          if (themeMode != null) 'themeMode': _themeToApi(themeMode),
          'language': ?language,
          if (spendingWarningMode != null)
            'spendingWarningMode': spendingWarningMode.toUpperCase(),
          if (spendingWarningValue != null)
            'spendingWarningValue': _roundMoney(spendingWarningValue),
        };
        final res =
            await _dio.patch<Map<String, dynamic>>('/users/me', data: body);
        return UserProfileDto.fromJson(res.data!);
      });

  @override
  Future<MonthlyRevenueDto> getMonthlyRevenue(String yearMonth) =>
      _guard(() async {
        final res = await _dio
            .get<Map<String, dynamic>>('/monthly-revenues/$yearMonth');
        return MonthlyRevenueDto.fromJson(res.data!);
      });

  @override
  Future<MonthlyRevenueDto> upsertMonthlyRevenue({
    required String yearMonth,
    required double amount,
    String? note,
  }) =>
      _guard(() async {
        final trimmedNote = (note ?? '').trim();
        final res = await _dio.put<Map<String, dynamic>>(
          '/monthly-revenues/$yearMonth',
          data: {
            'amount': _roundMoney(amount),
            if (trimmedNote.isNotEmpty) 'note': trimmedNote,
          },
        );
        return MonthlyRevenueDto.fromJson(res.data!);
      });

  @override
  Future<void> deleteMonthlyRevenue(String yearMonth) => _guard(() async {
        await _dio.delete<void>('/monthly-revenues/$yearMonth');
      });

  @override
  Future<List<CategoryDto>> listCategories() => _guard(() async {
        final res = await _dio.get<List<dynamic>>('/categories');
        return (res.data ?? const [])
            .whereType<Map<String, dynamic>>()
            .map(CategoryDto.fromJson)
            .toList();
      });

  @override
  Future<CategoryDto> createCategory({
    required String name,
    required IconData icon,
    required Color color,
  }) =>
      _guard(() async {
        final res = await _dio.post<Map<String, dynamic>>(
          '/categories',
          data: {
            'name': name.trim(),
            'icon': IconColorMapper.keyFromIcon(icon),
            'color': IconColorMapper.hexFromColor(color),
          },
        );
        return CategoryDto.fromJson(res.data!);
      });

  @override
  Future<CategoryDto> updateCategory({
    required String id,
    required String name,
    required IconData icon,
    required Color color,
  }) =>
      _guard(() async {
        final res = await _dio.patch<Map<String, dynamic>>(
          '/categories/$id',
          data: {
            'name': name.trim(),
            'icon': IconColorMapper.keyFromIcon(icon),
            'color': IconColorMapper.hexFromColor(color),
          },
        );
        return CategoryDto.fromJson(res.data!);
      });

  @override
  Future<void> deleteCategory(String id) => _guard(() async {
        await _dio.delete<void>('/categories/$id');
      });

  @override
  Future<List<PaymentMethodDto>> listPaymentMethods() => _guard(() async {
        final res = await _dio.get<List<dynamic>>('/payment-methods');
        return (res.data ?? const [])
            .whereType<Map<String, dynamic>>()
            .map(PaymentMethodDto.fromJson)
            .toList();
      });

  @override
  Future<PaymentMethodDto> createPaymentMethod({
    required String name,
    required IconData icon,
  }) =>
      _guard(() async {
        final res = await _dio.post<Map<String, dynamic>>(
          '/payment-methods',
          data: {
            'name': name.trim(),
            'icon': IconColorMapper.keyFromIcon(icon, fallback: 'wallet'),
          },
        );
        return PaymentMethodDto.fromJson(res.data!);
      });

  @override
  Future<PaymentMethodDto> updatePaymentMethod({
    required String id,
    required String name,
    required IconData icon,
  }) =>
      _guard(() async {
        final res = await _dio.patch<Map<String, dynamic>>(
          '/payment-methods/$id',
          data: {
            'name': name.trim(),
            'icon': IconColorMapper.keyFromIcon(icon, fallback: 'wallet'),
          },
        );
        return PaymentMethodDto.fromJson(res.data!);
      });

  @override
  Future<void> deletePaymentMethod(String id) => _guard(() async {
        await _dio.delete<void>('/payment-methods/$id');
      });

  @override
  Future<PagedExpensesDto> listExpenses({
    String? usageMode,
    String? groupId,
    int page = 0,
    int size = 100,
  }) =>
      _guard(() async {
        final res = await _dio.get<Map<String, dynamic>>(
          '/expenses',
          queryParameters: {
            'usageMode': ?usageMode,
            'groupId': ?groupId,
            'page': page,
            'size': size,
          },
        );
        return PagedExpensesDto.fromJson(res.data!);
      });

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
  }) =>
      _guard(() async {
        final trimmedTitle = title.trim();
        final trimmedNote = note.trim();
        final res = await _dio.post<Map<String, dynamic>>(
          '/expenses',
          data: {
            'usageMode': usageMode,
            'groupId': ?groupId,
            'categoryId': categoryId,
            'paymentMethodId': paymentMethodId,
            'amount': _roundMoney(amount),
            'currency': currency.trim().toUpperCase(),
            if (exchangeRate != null) 'exchangeRate': _roundRate(exchangeRate),
            'expenseDate': _formatDate(expenseDate),
            if (trimmedTitle.isNotEmpty) 'title': trimmedTitle,
            if (trimmedNote.isNotEmpty) 'note': trimmedNote,
            if (usageMode == 'GROUP' && splitMode != null)
              'splitMode': splitMode.toUpperCase(),
            if (usageMode == 'GROUP' &&
                splitMode?.toUpperCase() != 'SELF' &&
                splits != null &&
                splits.isNotEmpty)
              'splits': splits
                  .map(
                    (s) => {
                      'userId': s.userId,
                      'shareAmount': _roundMoney(s.shareAmount),
                    },
                  )
                  .toList(),
          },
        );
        return ExpenseDto.fromJson(res.data!);
      });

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
  }) =>
      _guard(() async {
        final trimmedTitle = title.trim();
        final trimmedNote = note.trim();
        final res = await _dio.put<Map<String, dynamic>>(
          '/expenses/$id',
          data: {
            'usageMode': usageMode,
            'groupId': ?groupId,
            'categoryId': categoryId,
            'paymentMethodId': paymentMethodId,
            'amount': _roundMoney(amount),
            'currency': currency.trim().toUpperCase(),
            if (exchangeRate != null) 'exchangeRate': _roundRate(exchangeRate),
            'expenseDate': _formatDate(expenseDate),
            'title': trimmedTitle.isNotEmpty ? trimmedTitle : null,
            'note': trimmedNote.isNotEmpty ? trimmedNote : null,
            if (usageMode == 'GROUP' && splitMode != null)
              'splitMode': splitMode.toUpperCase(),
            if (usageMode == 'GROUP' &&
                splitMode?.toUpperCase() != 'SELF' &&
                splits != null &&
                splits.isNotEmpty)
              'splits': splits
                  .map(
                    (s) => {
                      'userId': s.userId,
                      'shareAmount': _roundMoney(s.shareAmount),
                    },
                  )
                  .toList(),
          },
        );
        return ExpenseDto.fromJson(res.data!);
      });

  @override
  Future<void> deleteExpense(String id) => _guard(() async {
        await _dio.delete<void>('/expenses/$id');
      });

  @override
  Future<List<GroupDto>> listGroups() => _guard(() async {
        final res = await _dio.get<List<dynamic>>('/groups');
        return (res.data ?? const [])
            .whereType<Map<String, dynamic>>()
            .map(GroupDto.fromJson)
            .toList();
      });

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
  }) =>
      _guard(() async {
        final trimmedDesc = description.trim();
        final trimmedHome = homeCurrency?.trim().toUpperCase();
        final res = await _dio.post<Map<String, dynamic>>(
          '/groups',
          data: {
            'name': name.trim(),
            if (trimmedDesc.isNotEmpty) 'description': trimmedDesc,
            'mode': mode,
            'currency': currency.trim().toUpperCase(),
            if (trimmedHome != null && trimmedHome.isNotEmpty)
              'homeCurrency': trimmedHome,
            'budgetAmount': _roundMoney(budgetAmount),
            if (startDate != null) 'startDate': _formatDate(startDate),
            if (endDate != null) 'endDate': _formatDate(endDate),
          },
        );
        return GroupDto.fromJson(res.data!);
      });

  @override
  Future<GroupDto> joinGroup(String inviteCode) => _guard(() async {
        final res = await _dio.post<Map<String, dynamic>>(
          '/groups/join',
          data: {'inviteCode': inviteCode.trim()},
        );
        return GroupDto.fromJson(res.data!);
      });

  @override
  Future<GroupDto> updateGroup({
    required String id,
    required String name,
    required String description,
    required String mode,
    required String currency,
    String? homeCurrency,
    required double budgetAmount,
  }) =>
      _guard(() async {
        final trimmedHome = homeCurrency?.trim().toUpperCase();
        final res = await _dio.patch<Map<String, dynamic>>(
          '/groups/$id',
          data: {
            'name': name.trim(),
            'description': description.trim(),
            'mode': mode,
            'currency': currency.trim().toUpperCase(),
            if (trimmedHome != null && trimmedHome.isNotEmpty)
              'homeCurrency': trimmedHome,
            'budgetAmount': _roundMoney(budgetAmount),
          },
        );
        return GroupDto.fromJson(res.data!);
      });

  @override
  Future<GroupDto> regenerateInviteCode(String groupId) => _guard(() async {
        final res = await _dio.post<Map<String, dynamic>>(
          '/groups/$groupId/regenerate-invite-code',
        );
        return GroupDto.fromJson(res.data!);
      });

  @override
  Future<void> deleteGroup(String groupId) => _guard(() async {
        await _dio.delete<void>('/groups/$groupId');
      });

  @override
  Future<void> removeOrLeaveGroupMember({
    required String groupId,
    required String userId,
  }) =>
      _guard(() async {
        await _dio.delete<void>('/groups/$groupId/members/$userId');
      });

  @override
  Future<List<ExpenseSplitDto>> settleExpenseMember({
    required String groupId,
    required String expenseId,
    required String userId,
    required bool settled,
  }) =>
      _guard(() async {
        final res = await _dio.post<List<dynamic>>(
          '/groups/$groupId/expenses/$expenseId/settle-member',
          data: {
            'userId': userId,
            'settled': settled,
          },
        );
        return (res.data ?? const [])
            .whereType<Map<String, dynamic>>()
            .map(ExpenseSplitDto.fromJson)
            .toList();
      });

  @override
  Future<GroupSettlementDto> getGroupSettlements(String groupId) =>
      _guard(() async {
        final res =
            await _dio.get<Map<String, dynamic>>('/groups/$groupId/settlements');
        return GroupSettlementDto.fromJson(res.data!);
      });

  @override
  Future<MonthlyTrendsDto> getMonthlyTrends({
    int months = 6,
    String? endMonth,
  }) =>
      _guard(() async {
        final res = await _dio.get<Map<String, dynamic>>(
          '/reports/monthly-trends',
          queryParameters: {
            'months': months,
            if (endMonth != null && endMonth.isNotEmpty) 'endMonth': endMonth,
          },
        );
        return MonthlyTrendsDto.fromJson(res.data ?? const {});
      });

  @override
  Future<ExchangeRatesDto> getExchangeRates({String? base}) => _guard(() async {
        final res = await _dio.get<Map<String, dynamic>>(
          '/exchange/rates',
          queryParameters: {
            if (base != null && base.isNotEmpty) 'base': base.toUpperCase(),
          },
        );
        return ExchangeRatesDto.fromJson(res.data!);
      });

  @override
  Future<CurrencyConversionDto> convertCurrency({
    required String from,
    required String to,
    required double amount,
  }) =>
      _guard(() async {
        final res = await _dio.get<Map<String, dynamic>>(
          '/exchange/convert',
          queryParameters: {
            'from': from.toUpperCase(),
            'to': to.toUpperCase(),
            'amount': _roundMoney(amount),
          },
        );
        return CurrencyConversionDto.fromJson(res.data!);
      });

  @override
  Future<List<FixedExpenseDto>> listFixedExpenses() => _guard(() async {
        final res = await _dio.get<List<dynamic>>('/fixed-expenses');
        return (res.data ?? const [])
            .whereType<Map<String, dynamic>>()
            .map(FixedExpenseDto.fromJson)
            .toList();
      });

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
  }) =>
      _guard(() async {
        final trimmedNote = note.trim();
        final res = await _dio.post<Map<String, dynamic>>(
          '/fixed-expenses',
          data: {
            'categoryId': categoryId,
            'paymentMethodId': paymentMethodId,
            'title': title.trim(),
            'amount': _roundMoney(amount),
            'currency': currency.trim().toUpperCase(),
            'dayOfMonth': dayOfMonth,
            'active': active,
            if (trimmedNote.isNotEmpty) 'note': trimmedNote,
          },
        );
        return FixedExpenseDto.fromJson(res.data!);
      });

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
  }) =>
      _guard(() async {
        final res = await _dio.patch<Map<String, dynamic>>(
          '/fixed-expenses/$id',
          data: {
            'categoryId': ?categoryId,
            'paymentMethodId': ?paymentMethodId,
            if (title != null) 'title': title.trim(),
            if (amount != null) 'amount': _roundMoney(amount),
            if (currency != null) 'currency': currency.trim().toUpperCase(),
            'dayOfMonth': ?dayOfMonth,
            'active': ?active,
            if (note != null) 'note': note.trim(),
          },
        );
        return FixedExpenseDto.fromJson(res.data!);
      });

  @override
  Future<void> deleteFixedExpense(String id) => _guard(() async {
        await _dio.delete<void>('/fixed-expenses/$id');
      });

  @override
  Future<ApplyFixedExpensesDto> applyFixedExpenses({String? yearMonth}) =>
      _guard(() async {
        final res = await _dio.post<Map<String, dynamic>>(
          '/fixed-expenses/apply',
          queryParameters: {
            if (yearMonth != null && yearMonth.isNotEmpty)
              'yearMonth': yearMonth,
          },
        );
        return ApplyFixedExpensesDto.fromJson(res.data!);
      });

  @override
  Future<List<IncomeDto>> listIncomes({DateTime? from, DateTime? to}) =>
      _guard(() async {
        final res = await _dio.get<List<dynamic>>(
          '/incomes',
          queryParameters: {
            if (from != null) 'from': _formatDate(from),
            if (to != null) 'to': _formatDate(to),
          },
        );
        return (res.data ?? const [])
            .whereType<Map<String, dynamic>>()
            .map(IncomeDto.fromJson)
            .toList();
      });

  @override
  Future<IncomeDto> createIncome({
    required String title,
    String source = '',
    required double amount,
    required String currency,
    double? exchangeRate,
    required DateTime incomeDate,
    String note = '',
  }) =>
      _guard(() async {
        final trimmedSource = source.trim();
        final trimmedNote = note.trim();
        final res = await _dio.post<Map<String, dynamic>>(
          '/incomes',
          data: {
            'title': title.trim(),
            if (trimmedSource.isNotEmpty) 'source': trimmedSource,
            'amount': _roundMoney(amount),
            'currency': currency.trim().toUpperCase(),
            if (exchangeRate != null) 'exchangeRate': _roundRate(exchangeRate),
            'incomeDate': _formatDate(incomeDate),
            if (trimmedNote.isNotEmpty) 'note': trimmedNote,
          },
        );
        return IncomeDto.fromJson(res.data!);
      });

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
  }) =>
      _guard(() async {
        final res = await _dio.patch<Map<String, dynamic>>(
          '/incomes/$id',
          data: {
            if (title != null) 'title': title.trim(),
            if (source != null) 'source': source.trim(),
            if (amount != null) 'amount': _roundMoney(amount),
            if (currency != null) 'currency': currency.trim().toUpperCase(),
            if (exchangeRate != null) 'exchangeRate': _roundRate(exchangeRate),
            if (incomeDate != null) 'incomeDate': _formatDate(incomeDate),
            if (note != null) 'note': note.trim(),
          },
        );
        return IncomeDto.fromJson(res.data!);
      });

  @override
  Future<void> deleteIncome(String id) => _guard(() async {
        await _dio.delete<void>('/incomes/$id');
      });
}

/// Global API client provider (overridden in widget tests with an in-memory fake).
final financeApiClientProvider = Provider<FinanceApiClient>((ref) {
  return DioFinanceApiClient(ref.watch(apiDioProvider));
});
