import 'dart:io';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:personal_finance_tracking_mobile/core/config/app_env.dart';
import 'package:personal_finance_tracking_mobile/core/network/api_client.dart';
import 'package:personal_finance_tracking_mobile/core/network/finance_api_service.dart';
import 'package:personal_finance_tracking_mobile/core/state/finance_ui_provider.dart';
import 'package:personal_finance_tracking_mobile/core/storage/auth_session_storage.dart';

const bool _runLiveApiTest = bool.fromEnvironment('RUN_LIVE_API_TEST');
const String _liveApiBaseUrl = String.fromEnvironment(
  'LIVE_API_BASE_URL',
  defaultValue: 'http://localhost:8080/api/v1',
);
const String _liveApiKeyMobile = String.fromEnvironment(
  'API_KEY_MOBILE',
  defaultValue: '',
);

/// Helper representing an isolated mobile app client session against the live backend.
class _MobileTestClient {
  _MobileTestClient(this.storage, this.container);

  final InMemoryAuthSessionStorage storage;
  final ProviderContainer container;

  FinanceUiNotifier get notifier => container.read(financeUiProvider.notifier);
  FinanceUiState get state => container.read(financeUiProvider);
  FinanceApiClient get api => container.read(financeApiClientProvider);

  void dispose() => container.dispose();
}

/// Opt-in comprehensive live integration suite exercising the real
/// [FinanceUiNotifier], [DioFinanceApiClient], and [apiDioProvider]
/// against a running local `dev` Spring Boot + PostgreSQL backend.
///
/// Run with:
/// `flutter test --dart-define=RUN_LIVE_API_TEST=true test/live_api_integration_test.dart`
/// (Optionally override `--dart-define=LIVE_API_BASE_URL=http://localhost:8089/api/v1`.)
void main() {
  late HttpOverrides? previousOverrides;
  var emailSeq = 0;

  String uniqueEmail(String label) {
    emailSeq++;
    final ts = DateTime.now().millisecondsSinceEpoch;
    return 'mobile.it.$ts.$emailSeq.$label@example.com';
  }

  _MobileTestClient createClient({
    InMemoryAuthSessionStorage? storage,
    AppBootstrapData? bootstrap,
  }) {
    final memStorage = storage ?? InMemoryAuthSessionStorage();
    final container = ProviderContainer(
      overrides: [
        appEnvProvider.overrideWithValue(
          AppEnv.parse(
            envName: 'dev',
            apiBaseUrl: _liveApiBaseUrl,
            apiKey: _liveApiKeyMobile,
            enableLogging: 'false',
          ),
        ),
        authSessionStorageProvider.overrideWithValue(memStorage),
        if (bootstrap != null)
          appBootstrapDataProvider.overrideWithValue(bootstrap),
      ],
    );
    return _MobileTestClient(memStorage, container);
  }

  setUp(() {
    previousOverrides = HttpOverrides.current;
    // Flutter test binds a mock HttpOverrides that blocks real sockets; restore real IO.
    HttpOverrides.global = null;
  });

  tearDown(() {
    HttpOverrides.global = previousOverrides;
  });

  group(
    'Live Mobile <-> Backend Integration Suite',
    () {
      test(
        'Auth lifecycle: register, duplicate 409, logout, invalid 401, login, and cold-restart restore',
        () async {
          final client = createClient();
          addTearDown(client.dispose);

          final email = uniqueEmail('auth');

          // Register with boundary zero defaultMonthlyRevenue
          await client.notifier.register(
            displayName: 'Auth Tester',
            email: email,
            password: 'Password123!',
            baseCurrency: 'MYR',
            defaultMonthlyRevenue: 0.0,
          );

          expect(client.state.isAuthenticated, isTrue);
          expect(client.state.userId, isNotEmpty);
          expect(client.state.userEmail, email);
          expect(client.state.defaultMonthlyRevenue, 0.0);
          expect(client.state.accessToken, isNotEmpty);
          expect(client.state.refreshToken, isNotEmpty);
          expect(
            client.state.categories.where((c) => c.isSystem).length,
            greaterThanOrEqualTo(7),
          );
          expect(
            client.state.paymentMethods.where((m) => m.isSystem).length,
            greaterThanOrEqualTo(5),
          );
          expect(client.state.exchangeRates['SGD'], isNotNull);

          // Duplicate registration rejected with 409 Conflict
          final dupClient = createClient();
          addTearDown(dupClient.dispose);
          await expectLater(
            () => dupClient.notifier.register(
              displayName: 'Duplicate',
              email: email,
              password: 'Password123!',
              baseCurrency: 'MYR',
              defaultMonthlyRevenue: 1000.0,
            ),
            throwsA(
              isA<ApiException>().having((e) => e.isConflict, '409', isTrue),
            ),
          );

          // Sign out clears local storage and revokes refresh token
          await client.notifier.signOut();
          expect(client.state.isAuthenticated, isFalse);
          expect(await client.storage.loadSession(), isNull);

          // Wrong password rejected with 401 Unauthorized
          await expectLater(
            () => client.notifier.login(email: email, password: 'WrongPass!'),
            throwsA(
              isA<ApiException>()
                  .having((e) => e.isUnauthorized, '401', isTrue),
            ),
          );
          expect(client.state.isAuthenticated, isFalse);

          // Valid login succeeds and persists fresh tokens
          await client.notifier.login(email: email, password: 'Password123!');
          expect(client.state.isAuthenticated, isTrue);
          final savedSession = await client.storage.loadSession();
          final savedPrefs = await client.storage.loadPreferences();
          expect(savedSession?.accessToken, isNotEmpty);
          expect(savedSession?.refreshToken, isNotEmpty);

          // Cold-restart simulation with stored session restores authenticated data from backend
          final restarted = createClient(
            storage: client.storage,
            bootstrap: AppBootstrapData(
              session: savedSession,
              preferences: savedPrefs,
            ),
          );
          addTearDown(restarted.dispose);

          expect(restarted.state.isAuthenticated, isTrue);
          await restarted.notifier.refreshAllData();
          expect(restarted.state.userEmail, email);
          expect(restarted.state.categories, isNotEmpty);
          await restarted.notifier.signOut();
        },
      );

      test(
        'Live JWT single-flight refresh rotation and unrecoverable 401 auto sign-out',
        () async {
          final client = createClient();
          addTearDown(client.dispose);

          final email = uniqueEmail('refresh');
          await client.notifier.register(
            displayName: 'Refresh Tester',
            email: email,
            password: 'Password123!',
            baseCurrency: 'MYR',
            defaultMonthlyRevenue: 4500.0,
          );

          final originalSession = (await client.storage.loadSession())!;
          expect(originalSession.refreshToken, isNotEmpty);

          // Tamper accessToken only (simulating expiry) while keeping valid refreshToken.
          await client.storage.saveSession(
            StoredAuthSession(
              isAuthenticated: true,
              userId: originalSession.userId,
              userName: originalSession.userName,
              userEmail: originalSession.userEmail,
              accessToken: 'expired.access.token',
              refreshToken: originalSession.refreshToken,
            ),
          );

          // Fire 3 concurrent protected calls -> must coalesce to ONE /auth/refresh rotation
          // without triggering Spring Boot's refresh-token reuse revocation.
          final results = await Future.wait<Object>([
            client.api.getMe(),
            client.api.listCategories(),
            client.api.listPaymentMethods(),
          ]);

          expect((results[0] as UserProfileDto).email, email);
          expect(results[1], isA<List<CategoryDto>>());
          expect(results[2], isA<List<PaymentMethodDto>>());

          final rotatedSession = (await client.storage.loadSession())!;
          expect(rotatedSession.accessToken, isNot('expired.access.token'));
          expect(
            rotatedSession.refreshToken,
            isNot(originalSession.refreshToken),
          );

          // Now tamper BOTH tokens -> unrecoverable 401 clears storage and signs notifier out.
          await client.storage.saveSession(
            StoredAuthSession(
              isAuthenticated: true,
              userId: rotatedSession.userId,
              userName: rotatedSession.userName,
              userEmail: rotatedSession.userEmail,
              accessToken: 'bad.access.token',
              refreshToken: 'bad-refresh-token',
            ),
          );

          var expiredSignals = 0;
          final sub = client.container
              .read(sessionExpiredEventsProvider)
              .stream
              .listen((_) => expiredSignals++);
          addTearDown(sub.cancel);

          await expectLater(
            () => client.api.getMe(),
            throwsA(
              isA<ApiException>()
                  .having((e) => e.isUnauthorized, '401', isTrue),
            ),
          );

          // Allow broadcast stream listener on FinanceUiNotifier to settle.
          await Future<void>.delayed(const Duration(milliseconds: 50));
          expect(expiredSignals, greaterThanOrEqualTo(1));
          expect(await client.storage.loadSession(), isNull);
          expect(client.state.isAuthenticated, isFalse);
        },
      );

      test(
        'Profile preferences, monthly revenue overrides, and currency exchange conversions',
        () async {
          final client = createClient();
          addTearDown(client.dispose);

          await client.notifier.register(
            displayName: 'Prefs Tester',
            email: uniqueEmail('prefs'),
            password: 'Password123!',
            baseCurrency: 'MYR',
            defaultMonthlyRevenue: 5000.0,
          );

          // Update base currency -> reloads FX rates for SGD -> switch back to MYR
          await client.notifier.setBaseCurrency('SGD');
          expect(client.state.baseCurrency, 'SGD');
          expect(client.state.exchangeRatesBase, 'SGD');
          expect(client.state.exchangeRates['MYR'], greaterThan(1.0));

          await client.notifier.setBaseCurrency('MYR');
          expect(client.state.baseCurrency, 'MYR');

          // Update revenue (checks 2dp rounding), theme, and locale -> verify persistence
          await client.notifier.setDefaultMonthlyRevenue(6200.556);
          await client.notifier.setThemeMode(ThemeMode.dark);
          await client.notifier.setLocale(const Locale('zh'));

          await client.notifier.refreshAllData();
          expect(client.state.defaultMonthlyRevenue, closeTo(6200.56, 0.001));
          expect(client.state.themeMode, ThemeMode.dark);
          expect(client.state.locale.languageCode, 'zh');

          // Monthly revenue override -> shift month fallback -> delete override
          final currentMonth = client.state.selectedMonthKey;
          expect(client.state.isDefaultRevenueForSelectedMonth, isTrue);
          expect(client.state.monthlyRevenue, closeTo(6200.56, 0.001));

          await client.notifier.setMonthlyRevenueOverride(
            currentMonth,
            7800.00,
            note: 'Year-end bonus',
          );
          expect(client.state.isDefaultRevenueForSelectedMonth, isFalse);
          expect(client.state.monthlyRevenue, closeTo(7800.00, 0.001));

          client.notifier.shiftMonth(-1);
          await Future<void>.delayed(const Duration(milliseconds: 100));
          expect(client.state.isDefaultRevenueForSelectedMonth, isTrue);
          expect(client.state.monthlyRevenue, closeTo(6200.56, 0.001));

          client.notifier.shiftMonth(1);
          await client.notifier.clearMonthlyRevenueOverride(currentMonth);
          expect(client.state.isDefaultRevenueForSelectedMonth, isTrue);
          expect(client.state.monthlyRevenue, closeTo(6200.56, 0.001));

          // Direct (SGD -> MYR), cross-rate (SGD -> USD), and unknown currency (404)
          final sgdToMyr = await client.api.convertCurrency(
            from: 'SGD',
            to: 'MYR',
            amount: 50.0,
          );
          expect(sgdToMyr.convertedAmount, greaterThan(50.0));

          final sgdToUsd = await client.api.convertCurrency(
            from: 'SGD',
            to: 'USD',
            amount: 100.0,
          );
          expect(sgdToUsd.convertedAmount, greaterThan(0));

          await expectLater(
            () => client.api.convertCurrency(
              from: 'ZZZ',
              to: 'MYR',
              amount: 10.0,
            ),
            throwsA(
              isA<ApiException>().having((e) => e.isNotFound, '404', isTrue),
            ),
          );

          await client.notifier.signOut();
        },
      );

      test(
        'Categories & payment methods CRUD, duplicate 409, system 403 protection, and soft-archive snapshots',
        () async {
          final client = createClient();
          addTearDown(client.dispose);

          await client.notifier.register(
            displayName: 'Catalog Tester',
            email: uniqueEmail('catalog'),
            password: 'Password123!',
            baseCurrency: 'MYR',
            defaultMonthlyRevenue: 5000.0,
          );

          final sysCat = client.state.categories.firstWhere((c) => c.isSystem);
          final sysPm =
              client.state.paymentMethods.firstWhere((m) => m.isSystem);

          // System defaults are read-only (403 Forbidden)
          await expectLater(
            () => client.api.updateCategory(
              id: sysCat.id,
              name: 'Hacked',
              icon: sysCat.icon,
              color: sysCat.color,
            ),
            throwsA(
              isA<ApiException>().having((e) => e.isForbidden, '403', isTrue),
            ),
          );
          await expectLater(
            () => client.api.deletePaymentMethod(sysPm.id),
            throwsA(
              isA<ApiException>().having((e) => e.isForbidden, '403', isTrue),
            ),
          );

          // Create, duplicate check (409), update, and hard-delete unused custom items
          await client.notifier.addCategory(
            name: 'Coffee Lab',
            icon: Icons.local_cafe_outlined,
            color: const Color(0xFFC84B31),
          );
          await expectLater(
            () => client.notifier.addCategory(
              name: 'coffee lab',
              icon: Icons.local_cafe_outlined,
              color: const Color(0xFFC84B31),
            ),
            throwsA(
              isA<ApiException>().having((e) => e.isConflict, '409', isTrue),
            ),
          );

          final cat = client.state.categories
              .firstWhere((c) => c.name == 'Coffee Lab');
          await client.notifier.updateCategory(
            id: cat.id,
            name: 'Specialty Coffee',
            icon: Icons.pets_outlined,
            color: const Color(0xFF0F766E),
          );
          expect(
            client.state.categoryById(cat.id)?.name,
            'Specialty Coffee',
          );

          await client.notifier.addPaymentMethod(
            name: 'GrabPay IT',
            icon: Icons.qr_code_scanner_rounded,
          );
          await expectLater(
            () => client.notifier.addPaymentMethod(
              name: 'grabpay it',
              icon: Icons.qr_code_scanner_rounded,
            ),
            throwsA(
              isA<ApiException>().having((e) => e.isConflict, '409', isTrue),
            ),
          );

          final pm = client.state.paymentMethods
              .firstWhere((m) => m.name == 'GrabPay IT');
          await client.notifier.updatePaymentMethod(
            id: pm.id,
            name: 'GrabPay Wallet',
            icon: Icons.smartphone_outlined,
          );
          expect(
            client.state.paymentMethodById(pm.id)?.name,
            'GrabPay Wallet',
          );

          // Record an expense referencing both custom items, then delete them ->
          // backend soft-archives both so active lists hide them while expense keeps snapshots.
          await client.notifier.addExpense(
            scope: ExpenseScope.daily,
            amount: 15.50,
            currency: 'MYR',
            exchangeRate: 1.0,
            categoryId: cat.id,
            paymentMethodId: pm.id,
            date: DateTime.now(),
            title: 'Pour-over coffee',
            note: 'Single origin',
          );

          await client.notifier.deleteCategory(cat.id);
          await client.notifier.deletePaymentMethod(pm.id);

          await client.notifier.refreshAllData();
          expect(client.state.categories.any((c) => c.id == cat.id), isFalse);
          expect(
            client.state.paymentMethods.any((m) => m.id == pm.id),
            isFalse,
          );

          // Snapshot resolution still returns the archived category & payment method metadata!
          expect(client.state.categoryById(cat.id)?.name, 'Specialty Coffee');
          expect(
            client.state.paymentMethodById(pm.id)?.name,
            'GrabPay Wallet',
          );

          final exp = client.state.dailyExpensesInSelectedMonth.first;
          await client.notifier.deleteExpense(exp.id);
          await client.notifier.signOut();
        },
      );

      test(
        'Daily expenses: title/note separation, empty values, Unicode/special chars, precision, and Monthly View math',
        () async {
          final client = createClient();
          addTearDown(client.dispose);

          await client.notifier.register(
            displayName: 'Daily Expense Tester',
            email: uniqueEmail('daily'),
            password: 'Password123!',
            baseCurrency: 'MYR',
            defaultMonthlyRevenue: 5000.0,
          );

          final fnb = client.state.categories
              .firstWhere((c) => c.name == 'Food & Beverage');
          final bills =
              client.state.categories.firstWhere((c) => c.name == 'Bills');
          final tng =
              client.state.paymentMethods.firstWhere((m) => m.name == 'TNG');

          const specialTitle = "鸡饭 🍜 'special' <script>alert(1)</script>";
          const specialNote = 'Extra chili & "soy"';

          // 1. Unicode + special characters + >2dp rounding
          await client.notifier.addExpense(
            scope: ExpenseScope.daily,
            amount: 24.556,
            currency: 'MYR',
            exchangeRate: 1.0,
            categoryId: fnb.id,
            paymentMethodId: tng.id,
            date: DateTime.now(),
            title: specialTitle,
            note: specialNote,
          );

          // 2. Whitespace-only title & note -> persisted as empty (never baked-in placeholder)
          await client.notifier.addExpense(
            scope: ExpenseScope.daily,
            amount: 100.00,
            currency: 'MYR',
            exchangeRate: 1.0,
            categoryId: bills.id,
            paymentMethodId: tng.id,
            date: DateTime.now(),
            title: '   ',
            note: '   ',
          );

          // 3. Foreign currency with 15-decimal float exchange rate -> rounded to 6dp safely
          await client.notifier.addExpense(
            scope: ExpenseScope.daily,
            amount: 10.00,
            currency: 'SGD',
            exchangeRate: 3.333333333333333,
            categoryId: fnb.id,
            paymentMethodId: tng.id,
            date: DateTime.now(),
            title: 'Cross-border snack',
            note: 'Paid in SGD',
          );

          await client.notifier.refreshAllData();
          expect(client.state.dailyExpensesInSelectedMonth.length, 3);

          final specialExp = client.state.dailyExpensesInSelectedMonth
              .firstWhere((e) => e.title == specialTitle);
          expect(specialExp.note, specialNote);
          expect(specialExp.amount, closeTo(24.56, 0.001));

          final blankExp = client.state.dailyExpensesInSelectedMonth
              .firstWhere((e) => e.categoryId == bills.id);
          expect(blankExp.title, isEmpty);
          expect(blankExp.note, isEmpty);

          final fxExp = client.state.dailyExpensesInSelectedMonth
              .firstWhere((e) => e.currency == 'SGD');
          expect(fxExp.baseAmount, closeTo(33.33, 0.01));

          // Monthly totals: 24.56 + 100.00 + 33.33 = 157.89
          expect(client.state.monthlyDailySpending, closeTo(157.89, 0.02));
          expect(
            client.state.monthlyTotalSaved,
            closeTo(5000.0 - client.state.monthlyDailySpending, 0.01),
          );
          expect(client.state.dailyCategoryBreakdown.length, 2);

          // Update blank expense to add a title & clear note, then verify persisted
          await client.notifier.updateExpense(
            id: blankExp.id,
            scope: ExpenseScope.daily,
            amount: 120.00,
            currency: 'MYR',
            exchangeRate: 1.0,
            categoryId: bills.id,
            paymentMethodId: tng.id,
            date: blankExp.date,
            title: 'TNB Electricity',
            note: '',
          );

          await client.notifier.refreshAllData();
          final updatedBlank = client.state.expenseById(blankExp.id)!;
          expect(updatedBlank.title, 'TNB Electricity');
          expect(updatedBlank.note, isEmpty);
          expect(updatedBlank.amount, closeTo(120.00, 0.001));

          // Clean up expenses
          for (final e in List<ExpenseItem>.from(client.state.expenses)) {
            await client.notifier.deleteExpense(e.id);
          }
          expect(client.state.dailyExpensesInSelectedMonth, isEmpty);
          await client.notifier.signOut();
        },
      );

      test(
        'Multi-user travel groups, invite regeneration, FX, settlements, Daily isolation, and IDOR/Role AuthZ',
        () async {
          final owner = createClient();
          final member = createClient();
          final outsider = createClient();
          addTearDown(() {
            owner.dispose();
            member.dispose();
            outsider.dispose();
          });

          await owner.notifier.register(
            displayName: 'Owner A',
            email: uniqueEmail('owner'),
            password: 'Password123!',
            baseCurrency: 'MYR',
            defaultMonthlyRevenue: 5000.0,
          );
          await member.notifier.register(
            displayName: 'Member B',
            email: uniqueEmail('member'),
            password: 'Password123!',
            baseCurrency: 'MYR',
            defaultMonthlyRevenue: 4000.0,
          );
          await outsider.notifier.register(
            displayName: 'Outsider C',
            email: uniqueEmail('outsider'),
            password: 'Password123!',
            baseCurrency: 'MYR',
            defaultMonthlyRevenue: 3000.0,
          );

          final fnb = owner.state.categories
              .firstWhere((c) => c.name == 'Food & Beverage');
          final card = owner.state.paymentMethods
              .firstWhere((m) => m.name == 'Credit Card');

          // Owner records a Daily expense (MYR 100.00) + a custom category for IDOR checks
          await owner.notifier.addExpense(
            scope: ExpenseScope.daily,
            amount: 100.00,
            currency: 'MYR',
            exchangeRate: 1.0,
            categoryId: fnb.id,
            paymentMethodId: card.id,
            date: DateTime.now(),
            title: 'Owner private lunch',
            note: 'Daily only',
          );
          final ownerDailyExp = owner.state.dailyExpensesInSelectedMonth.first;

          await owner.notifier.addCategory(
            name: 'Owner Secret Cat',
            icon: Icons.school_outlined,
            color: const Color(0xFF7C3AED),
          );
          final ownerCustomCat = owner.state.categories
              .firstWhere((c) => c.name == 'Owner Secret Cat');

          // Owner creates a PERSONAL group + a SHARED group in SGD
          await owner.notifier.addGroup(
            name: 'Solo Kyoto Trip',
            description: 'Personal budget',
            mode: GroupMode.personal,
            currency: 'JPY',
            budgetAmount: 150000.0,
          );
          await owner.notifier.addGroup(
            name: 'SG Shared Trip',
            description: 'Weekend food crawl',
            mode: GroupMode.shared,
            currency: 'SGD',
            budgetAmount: 1000.0,
          );

          final personalGroup =
              owner.state.groups.firstWhere((g) => g.name == 'Solo Kyoto Trip');
          final sharedGroup =
              owner.state.groups.firstWhere((g) => g.name == 'SG Shared Trip');
          expect(personalGroup.inviteCode, isNull);
          expect(sharedGroup.inviteCode, matches(RegExp(r'^\d{6}$')));
          final oldCode = sharedGroup.inviteCode!;

          // Regenerate invite code -> old code invalidated (notFound)
          await owner.notifier.regenerateInviteCode(sharedGroup.id);
          final newCode = owner.state.groupById(sharedGroup.id)!.inviteCode!;
          expect(newCode, isNot(oldCode));

          expect(
            await member.notifier.joinGroupByInviteCode(oldCode),
            JoinGroupResult.notFound,
          );
          expect(
            await member.notifier.joinGroupByInviteCode('000000'),
            JoinGroupResult.notFound,
          );

          // Member joins via new code -> duplicate join returns alreadyMember
          expect(
            await member.notifier.joinGroupByInviteCode(newCode),
            JoinGroupResult.joined,
          );
          expect(
            await member.notifier.joinGroupByInviteCode(newCode),
            JoinGroupResult.alreadyMember,
          );

          final memberView = member.state.groupById(sharedGroup.id)!;
          expect(memberView.isOwner, isFalse);
          expect(memberView.memberCount, 2);

          // Both Owner (SGD 40) and Member (SGD 60) record group expenses
          final sgdToMyr = owner.state.rateBetween('SGD', 'MYR');
          await owner.notifier.addExpense(
            scope: ExpenseScope.group,
            groupId: sharedGroup.id,
            amount: 40.00,
            currency: 'SGD',
            exchangeRate: sgdToMyr,
            categoryId: fnb.id,
            paymentMethodId: card.id,
            date: DateTime.now(),
            title: 'Hawker breakfast',
            note: 'Paid by owner',
          );
          await member.notifier.addExpense(
            scope: ExpenseScope.group,
            groupId: sharedGroup.id,
            amount: 60.00,
            currency: 'SGD',
            exchangeRate: sgdToMyr,
            categoryId: fnb.id,
            paymentMethodId: card.id,
            date: DateTime.now(),
            title: 'Chilli crab dinner',
            note: 'Paid by member',
          );

          await owner.notifier.refreshAllData();
          final refreshedShared = owner.state.groupById(sharedGroup.id)!;
          expect(owner.state.spentForGroup(refreshedShared), closeTo(100.0, 0.01));
          expect(
            owner.state.spentForGroupInHomeCurrency(refreshedShared),
            closeTo(100.0 * sgdToMyr, 0.5),
          );
          expect(refreshedShared.members.length, 2);

          // Verify equal-split settlements: total 100 -> share 50 each -> Owner -10, Member +10
          final ownerSplit = refreshedShared.members
              .firstWhere((m) => m.userId == owner.state.userId);
          final memberSplit = refreshedShared.members
              .firstWhere((m) => m.userId == member.state.userId);
          expect(ownerSplit.paid, closeTo(40.0, 0.01));
          expect(ownerSplit.netBalance, closeTo(-10.0, 0.01));
          expect(memberSplit.paid, closeTo(60.0, 0.01));
          expect(memberSplit.netBalance, closeTo(10.0, 0.01));

          // STRICT Daily vs. Group separation: Owner's Monthly Daily Spending stays MYR 100.00!
          expect(owner.state.monthlyDailySpending, closeTo(100.00, 0.001));

          // --- Security & AuthZ (IDOR + Role Checks) ---
          // Member cannot edit, regenerate invite code, or delete Owner's shared group (403)
          await expectLater(
            () => member.api.updateGroup(
              id: sharedGroup.id,
              name: 'Hijacked',
              description: '',
              mode: 'SHARED',
              currency: 'SGD',
              budgetAmount: 500.0,
            ),
            throwsA(
              isA<ApiException>().having((e) => e.isForbidden, '403', isTrue),
            ),
          );
          await expectLater(
            () => member.api.regenerateInviteCode(sharedGroup.id),
            throwsA(
              isA<ApiException>().having((e) => e.isForbidden, '403', isTrue),
            ),
          );
          await expectLater(
            () => member.api.deleteGroup(sharedGroup.id),
            throwsA(
              isA<ApiException>().having((e) => e.isForbidden, '403', isTrue),
            ),
          );

          // Member cannot delete Owner's private Daily expense or custom category (404)
          await expectLater(
            () => member.api.deleteExpense(ownerDailyExp.id),
            throwsA(
              isA<ApiException>().having((e) => e.isNotFound, '404', isTrue),
            ),
          );
          await expectLater(
            () => member.api.deleteCategory(ownerCustomCat.id),
            throwsA(
              isA<ApiException>().having((e) => e.isNotFound, '404', isTrue),
            ),
          );

          // Outsider cannot read shared group expenses or settlements (403)
          await expectLater(
            () => outsider.api.listExpenses(groupId: sharedGroup.id),
            throwsA(
              isA<ApiException>().having((e) => e.isForbidden, '403', isTrue),
            ),
          );
          await expectLater(
            () => outsider.api.getGroupSettlements(sharedGroup.id),
            throwsA(
              isA<ApiException>().having((e) => e.isForbidden, '403', isTrue),
            ),
          );

          // Owner updates & deletes groups -> Daily expense remains strictly untouched!
          await owner.notifier.updateGroup(
            id: sharedGroup.id,
            name: 'SG Shared Trip Updated',
            description: 'Updated budget',
            mode: GroupMode.shared,
            currency: 'SGD',
            budgetAmount: 1200.0,
          );
          expect(
            owner.state.groupById(sharedGroup.id)?.budgetAmount,
            closeTo(1200.0, 0.01),
          );

          await owner.notifier.deleteGroup(sharedGroup.id);
          await owner.notifier.deleteGroup(personalGroup.id);
          await owner.notifier.refreshAllData();
          expect(owner.state.groups, isEmpty);
          expect(owner.state.monthlyDailySpending, closeTo(100.00, 0.001));

          // Clean up remaining owner resources & sign out all 3 users
          await owner.notifier.deleteExpense(ownerDailyExp.id);
          await owner.notifier.deleteCategory(ownerCustomCat.id);
          await owner.notifier.signOut();
          await member.notifier.signOut();
          await outsider.notifier.signOut();
        },
      );
    },
    skip: !_runLiveApiTest,
  );
}
