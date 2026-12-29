import 'dart:async';
import 'dart:convert';
import 'dart:io';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:personal_finance_tracking_mobile/core/config/app_env.dart';
import 'package:personal_finance_tracking_mobile/core/network/api_client.dart';
import 'package:personal_finance_tracking_mobile/core/network/finance_api_service.dart';
import 'package:personal_finance_tracking_mobile/core/state/finance_ui_provider.dart';
import 'package:personal_finance_tracking_mobile/core/storage/auth_session_storage.dart';

/// Offline integration tests exercising the real [apiDioProvider], [DioFinanceApiClient],
/// and [FinanceUiNotifier] over loopback HTTP against a local stub [HttpServer].
///
/// Covers JWT single-flight refresh rotation (concurrent 401s), refresh failure
/// auto-sign-out, outgoing decimal precision & empty title/note serialization,
/// ProblemDetail/500/connection error handling, and optimistic rollback.
void main() {
  late HttpOverrides? previousOverrides;

  setUp(() {
    previousOverrides = HttpOverrides.current;
    // Restore real loopback sockets inside `flutter test`.
    HttpOverrides.global = null;
  });

  tearDown(() {
    HttpOverrides.global = previousOverrides;
  });

  Future<HttpServer> startStubServer(
    Future<void> Function(HttpRequest req, String body) handler,
  ) async {
    final server = await HttpServer.bind(InternetAddress.loopbackIPv4, 0);
    unawaited(() async {
      await for (final req in server) {
        final body = await utf8.decoder.bind(req).join();
        await handler(req, body);
      }
    }());
    return server;
  }

  Future<void> writeJson(
    HttpResponse res,
    int statusCode,
    Object payload,
  ) async {
    res.statusCode = statusCode;
    res.headers.contentType = ContentType.json;
    res.write(jsonEncode(payload));
    await res.close();
  }

  const testMobileApiKey = 'pft_mb_test_key_integration_01';

  ProviderContainer createContainer({
    required String baseUrl,
    required InMemoryAuthSessionStorage storage,
    AppBootstrapData? bootstrap,
  }) {
    return ProviderContainer(
      overrides: [
        appEnvProvider.overrideWithValue(
          AppEnv.parse(
            envName: 'dev',
            apiBaseUrl: baseUrl,
            apiKey: testMobileApiKey,
            enableLogging: 'false',
          ),
        ),
        authSessionStorageProvider.overrideWithValue(storage),
        if (bootstrap != null)
          appBootstrapDataProvider.overrideWithValue(bootstrap),
      ],
    );
  }

  test(
    'Single-flight JWT refresh rotates tokens once across concurrent 401 requests and retries cleanly',
    () async {
      var refreshCalls = 0;
      final seenAuthHeaders = <String>[];
      final seenApiKeys = <String?>[];

      final server = await startStubServer((req, body) async {
        seenApiKeys.add(req.headers.value('X-API-Key'));
        final path = req.uri.path;
        if (path == '/api/v1/auth/refresh') {
          refreshCalls++;
          // Simulate brief latency so concurrent 401 callers coalesce onto the same Completer.
          await Future<void>.delayed(const Duration(milliseconds: 40));
          final decoded = jsonDecode(body) as Map<String, dynamic>;
          expect(decoded['refreshToken'], 'refresh-v1');
          await writeJson(req.response, 200, {
            'tokenType': 'Bearer',
            'accessToken': 'access-v2',
            'expiresIn': 900,
            'refreshToken': 'refresh-v2',
            'user': {
              'id': 'user-1',
              'email': 'alex@example.com',
              'displayName': 'Alex',
              'baseCurrency': 'MYR',
              'defaultMonthlyRevenue': 5000.0,
              'themeMode': 'SYSTEM',
              'language': 'en',
            },
          });
          return;
        }

        final auth = req.headers.value(HttpHeaders.authorizationHeader) ?? '';
        seenAuthHeaders.add('$path|$auth');
        if (auth != 'Bearer access-v2') {
          await writeJson(req.response, 401, {
            'title': 'Unauthorized',
            'status': 401,
            'detail': 'Access token expired',
          });
          return;
        }

        if (path == '/api/v1/users/me') {
          await writeJson(req.response, 200, {
            'id': 'user-1',
            'email': 'alex@example.com',
            'displayName': 'Alex',
            'baseCurrency': 'MYR',
            'defaultMonthlyRevenue': 5000.0,
            'themeMode': 'SYSTEM',
            'language': 'en',
          });
        } else {
          await writeJson(req.response, 200, <Object>[]);
        }
      });
      addTearDown(() => server.close(force: true));

      final storage = InMemoryAuthSessionStorage();
      await storage.saveSession(
        const StoredAuthSession(
          isAuthenticated: true,
          userId: 'user-1',
          userName: 'Alex',
          userEmail: 'alex@example.com',
          accessToken: 'access-v1-expired',
          refreshToken: 'refresh-v1',
        ),
      );

      final container = createContainer(
        baseUrl: 'http://127.0.0.1:${server.port}/api/v1',
        storage: storage,
      );
      addTearDown(container.dispose);

      final api = container.read(financeApiClientProvider);

      // Fire 3 concurrent protected requests using the expired access token.
      final results = await Future.wait<Object>([
        api.getMe(),
        api.listCategories(),
        api.listPaymentMethods(),
      ]);

      expect((results[0] as UserProfileDto).email, 'alex@example.com');
      expect(results[1], isA<List<CategoryDto>>());
      expect(results[2], isA<List<PaymentMethodDto>>());

      // Single-flight mutex guarantees `/auth/refresh` was invoked exactly once,
      // and every outgoing request (including `/auth/refresh`) carried X-API-Key.
      expect(refreshCalls, 1);
      expect(seenApiKeys, isNotEmpty);
      expect(seenApiKeys.every((k) => k == testMobileApiKey), isTrue);
      expect(
        seenAuthHeaders.where((h) => h.endsWith('Bearer access-v2')).length,
        3,
      );

      final persisted = await storage.loadSession();
      expect(persisted?.accessToken, 'access-v2');
      expect(persisted?.refreshToken, 'refresh-v2');
    },
  );

  test(
    'Unrecoverable 401 clears stored session, emits session-expired event, and signs FinanceUiNotifier out',
    () async {
      final server = await startStubServer((req, body) async {
        if (req.uri.path == '/api/v1/auth/refresh') {
          await writeJson(req.response, 401, {
            'title': 'Unauthorized',
            'status': 401,
            'detail': 'Refresh token revoked',
          });
          return;
        }
        await writeJson(req.response, 401, {
          'title': 'Unauthorized',
          'status': 401,
          'detail': 'Token invalid',
        });
      });
      addTearDown(() => server.close(force: true));

      final storage = InMemoryAuthSessionStorage();
      const initialSession = StoredAuthSession(
        isAuthenticated: true,
        userId: 'user-1',
        userName: 'Alex',
        userEmail: 'alex@example.com',
        accessToken: 'bad-access',
        refreshToken: 'revoked-refresh',
      );
      await storage.saveSession(initialSession);

      final container = createContainer(
        baseUrl: 'http://127.0.0.1:${server.port}/api/v1',
        storage: storage,
        bootstrap: const AppBootstrapData(
          session: initialSession,
          preferences: StoredUserPreferences(
            themeMode: ThemeMode.system,
            localeCode: 'en',
            baseCurrency: 'MYR',
            defaultMonthlyRevenue: 5000.0,
          ),
        ),
      );
      addTearDown(container.dispose);

      var expiredEventCount = 0;
      final sub = container
          .read(sessionExpiredEventsProvider)
          .stream
          .listen((_) => expiredEventCount++);
      addTearDown(sub.cancel);

      // Instantiate notifier (starts authenticated from bootstrap and triggers refreshAllData).
      expect(container.read(financeUiProvider).isAuthenticated, isTrue);

      await Future<void>.delayed(const Duration(milliseconds: 200));

      expect(expiredEventCount, greaterThanOrEqualTo(1));
      expect(await storage.loadSession(), isNull);
      final state = container.read(financeUiProvider);
      expect(state.isAuthenticated, isFalse);
      expect(state.accessToken, isNull);
      expect(state.userEmail, isEmpty);
    },
  );

  test(
    'DioFinanceApiClient rounds money to 2dp, exchangeRate to 6dp, and omits empty title/note on create',
    () async {
      final capturedBodies = <String, Map<String, dynamic>>{};

      final server = await startStubServer((req, body) async {
        final decoded = body.isNotEmpty
            ? jsonDecode(body) as Map<String, dynamic>
            : <String, dynamic>{};
        capturedBodies['${req.method} ${req.uri.path}'] = decoded;

        if (req.uri.path.startsWith('/api/v1/expenses')) {
          await writeJson(req.response, 201, {
            'id': 'exp-1',
            'usageMode': decoded['usageMode'] ?? 'DAILY',
            'groupId': decoded['groupId'],
            'paidByUserId': 'user-1',
            'paidByDisplayName': 'Alex',
            'category': {
              'id': 'cat-1',
              'name': 'Food & Beverage',
              'icon': 'restaurant',
              'color': '#C84B31',
            },
            'paymentMethod': {
              'id': 'pm-1',
              'name': 'Cash',
              'icon': 'payments',
            },
            'amount': decoded['amount'],
            'currency': decoded['currency'],
            'exchangeRate': decoded['exchangeRate'] ?? 1.0,
            'baseCurrency': 'MYR',
            'baseAmount': 34.60,
            'expenseDate': decoded['expenseDate'],
            'title': decoded['title'],
            'note': decoded['note'],
          });
          return;
        }
        await writeJson(req.response, 404, {'detail': 'Not found'});
      });
      addTearDown(() => server.close(force: true));

      final storage = InMemoryAuthSessionStorage();
      await storage.saveSession(
        const StoredAuthSession(
          isAuthenticated: true,
          userId: 'user-1',
          userName: 'Alex',
          userEmail: 'alex@example.com',
          accessToken: 'valid-token',
          refreshToken: 'valid-refresh',
        ),
      );

      final container = createContainer(
        baseUrl: 'http://127.0.0.1:${server.port}/api/v1',
        storage: storage,
      );
      addTearDown(container.dispose);

      final api = container.read(financeApiClientProvider);

      // Create with high-precision floats and whitespace-only title/note
      await api.createExpense(
        usageMode: 'DAILY',
        categoryId: 'cat-1',
        paymentMethodId: 'pm-1',
        amount: 10.126,
        currency: 'sgd',
        exchangeRate: 3.4600040828048177,
        expenseDate: DateTime(2026, 12, 27),
        title: '   ',
        note: '   ',
      );

      final createBody = capturedBodies['POST /api/v1/expenses']!;
      expect(createBody['amount'], 10.13);
      expect(createBody['currency'], 'SGD');
      expect(createBody['exchangeRate'], 3.460004);
      expect(createBody.containsKey('title'), isFalse);
      expect(createBody.containsKey('note'), isFalse);

      // Update explicitly clears title & note by sending nulls
      await api.updateExpense(
        id: 'exp-1',
        usageMode: 'DAILY',
        categoryId: 'cat-1',
        paymentMethodId: 'pm-1',
        amount: 19.994,
        currency: 'MYR',
        expenseDate: DateTime(2026, 12, 27),
        title: '',
        note: '',
      );

      final updateBody = capturedBodies['PUT /api/v1/expenses/exp-1']!;
      expect(updateBody['amount'], 19.99);
      expect(updateBody.containsKey('title'), isTrue);
      expect(updateBody['title'], isNull);
      expect(updateBody.containsKey('note'), isTrue);
      expect(updateBody['note'], isNull);
    },
  );

  test(
    'Server 500 error rolls back optimistic setBaseCurrency and hides stack traces',
    () async {
      final server = await startStubServer((req, body) async {
        final path = req.uri.path;
        if (req.method == 'PATCH' && path == '/api/v1/users/me') {
          await writeJson(req.response, 500, {
            'title': 'Internal Server Error',
            'status': 500,
            'detail': 'An unexpected error occurred.',
          });
          return;
        }
        if (path == '/api/v1/users/me') {
          await writeJson(req.response, 200, {
            'id': 'user-1',
            'email': 'alex@example.com',
            'displayName': 'Alex',
            'baseCurrency': 'MYR',
            'defaultMonthlyRevenue': 5000.0,
            'themeMode': 'SYSTEM',
            'language': 'en',
          });
        } else if (path == '/api/v1/categories' ||
            path == '/api/v1/payment-methods' ||
            path == '/api/v1/groups') {
          await writeJson(req.response, 200, <Object>[]);
        } else if (path == '/api/v1/expenses') {
          await writeJson(req.response, 200, {
            'content': <Object>[],
            'page': 0,
            'size': 100,
            'totalElements': 0,
            'totalPages': 0,
            'last': true,
          });
        } else if (path.startsWith('/api/v1/monthly-revenues/')) {
          await writeJson(req.response, 200, {
            'yearMonth': path.split('/').last,
            'amount': 5000.0,
            'currency': 'MYR',
            'isDefault': true,
            'note': '',
          });
        } else if (path == '/api/v1/exchange/rates') {
          await writeJson(req.response, 200, {
            'base': 'MYR',
            'rates': {'MYR': 1.0, 'SGD': 0.3},
            'updatedAt': DateTime.now().toIso8601String(),
          });
        } else {
          await writeJson(req.response, 200, <String, dynamic>{});
        }
      });
      addTearDown(() => server.close(force: true));

      final storage = InMemoryAuthSessionStorage();
      const session = StoredAuthSession(
        isAuthenticated: true,
        userId: 'user-1',
        userName: 'Alex',
        userEmail: 'alex@example.com',
        accessToken: 'valid-token',
        refreshToken: 'valid-refresh',
      );
      await storage.saveSession(session);

      final container = createContainer(
        baseUrl: 'http://127.0.0.1:${server.port}/api/v1',
        storage: storage,
        bootstrap: const AppBootstrapData(
          session: session,
          preferences: StoredUserPreferences(
            themeMode: ThemeMode.system,
            localeCode: 'en',
            baseCurrency: 'MYR',
            defaultMonthlyRevenue: 5000.0,
          ),
        ),
      );
      addTearDown(container.dispose);

      // Allow initial bootstrap hydration microtask to settle before mutating.
      container.read(financeUiProvider);
      await Future<void>.delayed(const Duration(milliseconds: 50));

      final notifier = container.read(financeUiProvider.notifier);
      await expectLater(
        () => notifier.setBaseCurrency('USD'),
        throwsA(
          isA<ApiException>()
              .having((e) => e.statusCode, 'statusCode', 500)
              .having(
                (e) => e.message,
                'message',
                'An unexpected error occurred.',
              ),
        ),
      );

      // Optimistic baseCurrency rolled back to MYR in both memory and storage.
      expect(container.read(financeUiProvider).baseCurrency, 'MYR');
      expect((await storage.loadPreferences()).baseCurrency, 'MYR');
    },
  );

  test(
    'Unreachable server produces clean connection error ApiException',
    () async {
      // Bind then immediately close a port so connections fail fast with connection refused.
      final tempServer =
          await HttpServer.bind(InternetAddress.loopbackIPv4, 0);
      final closedPort = tempServer.port;
      await tempServer.close(force: true);

      final storage = InMemoryAuthSessionStorage();
      final container = createContainer(
        baseUrl: 'http://127.0.0.1:$closedPort/api/v1',
        storage: storage,
      );
      addTearDown(container.dispose);

      final api = container.read(financeApiClientProvider);
      await expectLater(
        () => api.login(email: 'a@example.com', password: 'Password123!'),
        throwsA(
          isA<ApiException>()
              .having((e) => e.isNetworkError, 'isNetworkError', isTrue)
              .having(
                (e) => e.message,
                'message',
                contains('Unable to reach the server'),
              ),
        ),
      );
    },
  );

  test(
    'Register retries once with the same Idempotency-Key after a mid-flight connection drop and signs in seamlessly',
    () async {
      final seenIdempotencyKeys = <String?>[];
      var registerAttempts = 0;

      final server = await startStubServer((req, body) async {
        final path = req.uri.path;
        if (req.method == 'POST' && path == '/api/v1/auth/register') {
          registerAttempts++;
          final key = req.headers.value('Idempotency-Key');
          seenIdempotencyKeys.add(key);

          if (registerAttempts == 1) {
            // Simulate server committing user during cold start while the mobile
            // socket drops before the 201 response reaches the device.
            final socket = await req.response.detachSocket(writeHeaders: false);
            socket.destroy();
            return;
          }

          // Second attempt arrives with the same Idempotency-Key and receives
          // the replayed session instead of 409 Conflict.
          expect(key, isNotNull);
          expect(key, seenIdempotencyKeys.first);
          await writeJson(req.response, 201, {
            'tokenType': 'Bearer',
            'accessToken': 'replayed-access-token',
            'expiresIn': 900,
            'refreshToken': 'replayed-refresh-token',
            'user': {
              'id': 'user-cold-1',
              'email': 'coldstart@example.com',
              'displayName': 'Jayden',
              'baseCurrency': 'MYR',
              'defaultMonthlyRevenue': 3000.0,
              'themeMode': 'SYSTEM',
              'language': 'en',
            },
          });
          return;
        }

        if (path == '/api/v1/users/me') {
          await writeJson(req.response, 200, {
            'id': 'user-cold-1',
            'email': 'coldstart@example.com',
            'displayName': 'Jayden',
            'baseCurrency': 'MYR',
            'defaultMonthlyRevenue': 3000.0,
            'themeMode': 'SYSTEM',
            'language': 'en',
          });
        } else if (path == '/api/v1/categories' ||
            path == '/api/v1/payment-methods' ||
            path == '/api/v1/groups' ||
            path == '/api/v1/fixed-expenses') {
          await writeJson(req.response, 200, <Object>[]);
        } else if (path == '/api/v1/expenses') {
          await writeJson(req.response, 200, {
            'content': <Object>[],
            'page': 0,
            'size': 100,
            'totalElements': 0,
            'totalPages': 0,
            'last': true,
          });
        } else if (path.startsWith('/api/v1/monthly-revenues/')) {
          await writeJson(req.response, 200, {
            'yearMonth': path.split('/').last,
            'amount': 3000.0,
            'currency': 'MYR',
            'isDefault': true,
            'note': '',
          });
        } else if (path == '/api/v1/exchange/rates') {
          await writeJson(req.response, 200, {
            'base': 'MYR',
            'rates': {'MYR': 1.0},
            'updatedAt': DateTime.now().toIso8601String(),
          });
        } else {
          await writeJson(req.response, 200, <String, dynamic>{});
        }
      });
      addTearDown(() => server.close(force: true));

      final storage = InMemoryAuthSessionStorage();
      final container = createContainer(
        baseUrl: 'http://127.0.0.1:${server.port}/api/v1',
        storage: storage,
      );
      addTearDown(container.dispose);

      final notifier = container.read(financeUiProvider.notifier);
      await notifier.register(
        displayName: 'Jayden',
        email: 'coldstart@example.com',
        password: 'password123',
        baseCurrency: 'MYR',
        defaultMonthlyRevenue: 3000.0,
        idempotencyKey: 'idem-mobile-retry-123456',
      );

      expect(registerAttempts, 2);
      expect(seenIdempotencyKeys, [
        'idem-mobile-retry-123456',
        'idem-mobile-retry-123456',
      ]);
      final state = container.read(financeUiProvider);
      expect(state.isAuthenticated, isTrue);
      expect(state.userEmail, 'coldstart@example.com');
      expect(state.accessToken, 'replayed-access-token');
    },
  );

  test(
    'warmUp pings /actuator/health without Bearer auth and debounces repeat calls',
    () async {
      var healthCalls = 0;
      final seenAuthHeaders = <String?>[];

      final server = await startStubServer((req, body) async {
        if (req.uri.path == '/actuator/health') {
          healthCalls++;
          seenAuthHeaders.add(req.headers.value(HttpHeaders.authorizationHeader));
          await writeJson(req.response, 200, {'status': 'UP'});
          return;
        }
        await writeJson(req.response, 404, {'detail': 'Not found'});
      });
      addTearDown(() => server.close(force: true));

      final storage = InMemoryAuthSessionStorage();
      await storage.saveSession(
        const StoredAuthSession(
          isAuthenticated: true,
          userId: 'user-1',
          userName: 'Alex',
          userEmail: 'alex@example.com',
          accessToken: 'should-not-be-sent',
          refreshToken: 'refresh-1',
        ),
      );

      final container = createContainer(
        baseUrl: 'http://127.0.0.1:${server.port}/api/v1',
        storage: storage,
      );
      addTearDown(container.dispose);

      final api = container.read(financeApiClientProvider);
      await api.warmUp();
      await api.warmUp();

      expect(healthCalls, 1);
      expect(seenAuthHeaders, [null]);
    },
  );

  test(
    'refreshAllData uses single GET /api/v1/bootstrap request, caches snapshot for instant cold start, and clears on signOut',
    () async {
      final requestedPaths = <String>[];

      final server = await startStubServer((req, body) async {
        requestedPaths.add(req.uri.path);
        if (req.uri.path == '/api/v1/bootstrap') {
          await writeJson(req.response, 200, {
            'profile': {
              'id': 'user-snap-1',
              'email': 'snap@example.com',
              'displayName': 'Jayden',
              'baseCurrency': 'MYR',
              'defaultMonthlyRevenue': 5000.0,
              'themeMode': 'LIGHT',
              'language': 'en',
              'spendingWarningMode': 'PERCENT',
              'spendingWarningValue': 80.0,
            },
            'categories': [
              {
                'id': 'cat-1',
                'name': 'Food & Beverage',
                'icon': 'restaurant',
                'color': '#C84B31',
                'isSystem': true,
                'isArchived': false,
              },
            ],
            'paymentMethods': [
              {
                'id': 'pm-1',
                'name': 'TNG',
                'icon': 'qr_code',
                'isSystem': true,
                'isArchived': false,
              },
            ],
            'groups': [
              {
                'id': 'grp-1',
                'name': 'Tokyo Trip',
                'description': 'Winter holiday',
                'mode': 'PERSONAL',
                'currency': 'JPY',
                'budgetAmount': 100000.0,
                'totalSpent': 5000.0,
                'remainingAmount': 95000.0,
                'isArchived': false,
                'ownerId': 'user-snap-1',
                'role': 'OWNER',
                'memberCount': 1,
                'createdAt': '2026-12-01T00:00:00Z',
                'updatedAt': '2026-12-20T00:00:00Z',
              },
            ],
            'dailyExpenses': [
              {
                'id': 'exp-daily-1',
                'usageMode': 'DAILY',
                'paidByUserId': 'user-snap-1',
                'paidByDisplayName': 'Jayden',
                'category': {
                  'id': 'cat-1',
                  'name': 'Food & Beverage',
                  'icon': 'restaurant',
                  'color': '#C84B31',
                },
                'paymentMethod': {
                  'id': 'pm-1',
                  'name': 'TNG',
                  'icon': 'qr_code',
                },
                'amount': 25.50,
                'currency': 'MYR',
                'exchangeRate': 1.0,
                'baseCurrency': 'MYR',
                'baseAmount': 25.50,
                'expenseDate': '2026-12-29',
                'title': 'Nasi Lemak',
                'note': '',
              },
            ],
            'groupExpenses': [
              {
                'id': 'exp-grp-1',
                'usageMode': 'GROUP',
                'groupId': 'grp-1',
                'paidByUserId': 'user-snap-1',
                'paidByDisplayName': 'Jayden',
                'category': {
                  'id': 'cat-1',
                  'name': 'Food & Beverage',
                  'icon': 'restaurant',
                  'color': '#C84B31',
                },
                'paymentMethod': {
                  'id': 'pm-1',
                  'name': 'TNG',
                  'icon': 'qr_code',
                },
                'amount': 5000.0,
                'currency': 'JPY',
                'exchangeRate': 0.03,
                'baseCurrency': 'MYR',
                'baseAmount': 150.0,
                'groupCurrency': 'JPY',
                'groupAmount': 5000.0,
                'expenseDate': '2026-12-28',
                'title': 'Ramen',
                'note': '',
              },
            ],
            'groupSettlements': <String, dynamic>{},
            'monthlyRevenue': {
              'yearMonth': '2026-12',
              'amount': 6200.0,
              'currency': 'MYR',
              'isDefault': false,
              'note': 'Bonus',
            },
            'fixedExpenses': <Object>[],
            'exchangeRates': {
              'base': 'MYR',
              'rates': {'MYR': 1.0, 'JPY': 33.33},
              'updatedAt': '2026-12-29T00:00:00Z',
            },
          });
          return;
        }
        if (req.uri.path == '/api/v1/auth/logout') {
          req.response.statusCode = 204;
          await req.response.close();
          return;
        }
        await writeJson(req.response, 404, {'detail': 'Not found'});
      });
      addTearDown(() => server.close(force: true));

      final storage = InMemoryAuthSessionStorage();
      const session = StoredAuthSession(
        isAuthenticated: true,
        userId: 'user-snap-1',
        userName: 'Jayden',
        userEmail: 'snap@example.com',
        accessToken: 'valid-token',
        refreshToken: 'valid-refresh',
      );
      await storage.saveSession(session);

      final container = createContainer(
        baseUrl: 'http://127.0.0.1:${server.port}/api/v1',
        storage: storage,
        bootstrap: const AppBootstrapData(session: session),
      );
      addTearDown(container.dispose);

      // Trigger initial build + microtask refreshAllData
      container.read(financeUiProvider);
      await Future<void>.delayed(const Duration(milliseconds: 120));

      // Exactly 1 HTTP call (/api/v1/bootstrap) hydrated all state!
      expect(requestedPaths, ['/api/v1/bootstrap']);
      final hydrated = container.read(financeUiProvider);
      expect(hydrated.categories.length, 1);
      expect(hydrated.groups.length, 1);
      expect(hydrated.expenses.length, 2);
      expect(hydrated.spendingWarningMode, SpendingWarningMode.percent);

      // Snapshot persisted locally scoped to user-snap-1
      final savedSnapshot = await storage.loadSnapshot();
      expect(savedSnapshot, isNotNull);
      expect(savedSnapshot!.userId, 'user-snap-1');

      // Simulated cold restart: new container renders cached data on Frame 1
      // immediately (synchronously) before any network call finishes.
      final coldRestartContainer = createContainer(
        baseUrl: 'http://127.0.0.1:1/api/v1',
        storage: storage,
        bootstrap: AppBootstrapData(
          session: session,
          snapshot: savedSnapshot,
        ),
      );
      addTearDown(coldRestartContainer.dispose);

      final instantState = coldRestartContainer.read(financeUiProvider);
      expect(instantState.categories.single.name, 'Food & Beverage');
      expect(instantState.groups.single.name, 'Tokyo Trip');
      expect(instantState.expenses.length, 2);
      expect(instantState.spendingWarningMode, SpendingWarningMode.percent);
      expect(instantState.spendingWarningValue, 80.0);

      // User isolation: a different user session must NEVER hydrate user-snap-1's cache.
      final otherUserContainer = createContainer(
        baseUrl: 'http://127.0.0.1:1/api/v1',
        storage: storage,
        bootstrap: AppBootstrapData(
          session: const StoredAuthSession(
            isAuthenticated: true,
            userId: 'user-other-2',
            userName: 'Other',
            userEmail: 'other@example.com',
            accessToken: 'other-token',
          ),
          snapshot: savedSnapshot,
        ),
      );
      addTearDown(otherUserContainer.dispose);
      expect(otherUserContainer.read(financeUiProvider).expenses, isEmpty);
      expect(otherUserContainer.read(financeUiProvider).groups, isEmpty);

      // Sign out clears cached snapshot on disk
      await container.read(financeUiProvider.notifier).signOut();
      expect(await storage.loadSnapshot(), isNull);
    },
  );
}
