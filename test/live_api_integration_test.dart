import 'dart:io';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:personal_finance_tracking_mobile/core/config/app_env.dart';
import 'package:personal_finance_tracking_mobile/core/network/finance_api_service.dart';
import 'package:personal_finance_tracking_mobile/core/state/finance_ui_provider.dart';
import 'package:personal_finance_tracking_mobile/core/storage/auth_session_storage.dart';

const bool _runLiveApiTest = bool.fromEnvironment('RUN_LIVE_API_TEST');
const String _liveApiBaseUrl = String.fromEnvironment(
  'LIVE_API_BASE_URL',
  defaultValue: 'http://localhost:8080/api/v1',
);

/// Opt-in live end-to-end integration test exercising the real [FinanceUiNotifier],
/// [DioFinanceApiClient], and [apiDioProvider] against a running Spring Boot backend.
///
/// Run with:
/// `flutter test --dart-define=RUN_LIVE_API_TEST=true test/live_api_integration_test.dart`
void main() {
  test(
    'Live mobile-to-backend end-to-end flow (auth, categories, payment methods, expenses, groups, FX, logout)',
    () async {
      // Flutter test binds a mock HttpOverrides that blocks real sockets; restore real IO.
      HttpOverrides.global = null;

      final storage = InMemoryAuthSessionStorage();
      final container = ProviderContainer(
        overrides: [
          appEnvProvider.overrideWithValue(
            AppEnv.parse(
              envName: 'dev',
              apiBaseUrl: _liveApiBaseUrl,
              enableLogging: 'false',
            ),
          ),
          authSessionStorageProvider.overrideWithValue(storage),
        ],
      );
      addTearDown(container.dispose);

      final notifier = container.read(financeUiProvider.notifier);
      final api = container.read(financeApiClientProvider);
      final uniqueTag = DateTime.now().millisecondsSinceEpoch;
      final testEmail = 'mobile.smoke.$uniqueTag@example.com';

      // 1. Register new user & verify initial system defaults + FX rates hydrate cleanly
      await notifier.register(
        displayName: 'Smoke Tester',
        email: testEmail,
        password: 'Password123!',
        baseCurrency: 'MYR',
        defaultMonthlyRevenue: 5000.0,
      );

      var state = container.read(financeUiProvider);
      expect(state.isAuthenticated, isTrue);
      expect(state.userEmail, testEmail);
      expect(state.accessToken, isNotEmpty);
      expect(state.refreshToken, isNotEmpty);
      expect(state.categories.where((c) => c.isSystem).length, greaterThanOrEqualTo(7));
      expect(state.paymentMethods.where((m) => m.isSystem).length, greaterThanOrEqualTo(5));
      expect(state.exchangeRates['SGD'], isNotNull);

      // 2. Update profile preferences & default revenue
      await notifier.setDefaultMonthlyRevenue(6200.0);
      await notifier.setThemeMode(ThemeMode.dark);
      await notifier.setLocale(const Locale('zh'));
      state = container.read(financeUiProvider);
      expect(state.defaultMonthlyRevenue, 6200.0);

      // 3. Monthly revenue override & revert
      final monthKey = state.selectedMonthKey;
      await notifier.setMonthlyRevenueOverride(monthKey, 7500.0, note: 'Bonus');
      expect(container.read(financeUiProvider).monthlyRevenue, 7500.0);
      await notifier.clearMonthlyRevenueOverride(monthKey);
      expect(container.read(financeUiProvider).monthlyRevenue, 6200.0);

      // 4. Custom category & payment method CRUD
      await notifier.addCategory(
        name: 'Coffee Smoke',
        icon: Icons.local_cafe_outlined,
        color: const Color(0xFFC84B31),
      );
      final customCat = container
          .read(financeUiProvider)
          .categories
          .firstWhere((c) => c.name == 'Coffee Smoke');

      await notifier.addPaymentMethod(
        name: 'GrabPay Smoke',
        icon: Icons.qr_code_scanner_rounded,
      );
      final customPm = container
          .read(financeUiProvider)
          .paymentMethods
          .firstWhere((m) => m.name == 'GrabPay Smoke');

      // 5. Daily expense create, update, and verify Monthly View math
      await notifier.addExpense(
        scope: ExpenseScope.daily,
        amount: 24.50,
        currency: 'MYR',
        exchangeRate: 1.0,
        categoryId: customCat.id,
        paymentMethodId: customPm.id,
        date: DateTime.now(),
        title: 'Flat white & toast',
        note: 'Morning coffee',
      );
      state = container.read(financeUiProvider);
      expect(state.dailyExpensesInSelectedMonth.length, 1);
      expect(state.monthlyDailySpending, closeTo(24.50, 0.001));
      final dailyExp = state.dailyExpensesInSelectedMonth.first;
      expect(dailyExp.title, 'Flat white & toast');
      expect(dailyExp.note, 'Morning coffee');

      // 6. Travel shared group create, regenerate invite, foreign-currency expense, verify Daily isolation
      await notifier.addGroup(
        name: 'SG Smoke Trip',
        description: 'Live API verification',
        mode: GroupMode.shared,
        currency: 'SGD',
        budgetAmount: 800.0,
      );
      state = container.read(financeUiProvider);
      final group = state.groups.firstWhere((g) => g.name == 'SG Smoke Trip');
      expect(group.inviteCode, isNotNull);
      expect(group.inviteCode!.length, 6);
      final initialCode = group.inviteCode!;

      await notifier.regenerateInviteCode(group.id);
      expect(
        container.read(financeUiProvider).groupById(group.id)?.inviteCode,
        isNot(equals(initialCode)),
      );

      final sgdToMyr = container.read(financeUiProvider).rateBetween('SGD', 'MYR');
      await notifier.addExpense(
        scope: ExpenseScope.group,
        groupId: group.id,
        amount: 50.0,
        currency: 'SGD',
        exchangeRate: sgdToMyr,
        categoryId: customCat.id,
        paymentMethodId: customPm.id,
        date: DateTime.now(),
        note: 'Marina Bay lunch',
      );

      state = container.read(financeUiProvider);
      // Daily spending must remain strictly isolated from Group expenses!
      expect(state.monthlyDailySpending, closeTo(24.50, 0.001));
      expect(state.spentForGroup(state.groupById(group.id)!), closeTo(50.0, 0.01));

      // 7. Live FX conversion endpoint
      final conversion = await api.convertCurrency(
        from: 'SGD',
        to: 'MYR',
        amount: 100.0,
      );
      expect(conversion.convertedAmount, greaterThan(100.0));

      // 8. Full pull-to-refresh from backend confirms persistence across endpoints
      await notifier.refreshAllData();
      state = container.read(financeUiProvider);
      expect(state.dailyExpensesInSelectedMonth.length, 1);
      expect(state.groups.any((g) => g.id == group.id), isTrue);

      // 9. Clean up created resources & sign out
      await notifier.deleteExpense(dailyExp.id);
      await notifier.deleteGroup(group.id);
      await notifier.deleteCategory(customCat.id);
      await notifier.deletePaymentMethod(customPm.id);
      await notifier.signOut();

      expect(container.read(financeUiProvider).isAuthenticated, isFalse);
      expect(await storage.loadSession(), isNull);
    },
    skip: !_runLiveApiTest,
  );
}
