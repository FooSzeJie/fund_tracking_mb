import 'dart:async';

import 'package:dio/dio.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../config/app_env.dart';
import '../storage/auth_session_storage.dart';

/// Typed API exception extracted from Spring Boot RFC 7807 `ProblemDetail` payloads
/// or network/timeout failures.
class ApiException implements Exception {
  const ApiException({
    required this.message,
    this.statusCode,
    this.fieldErrors = const {},
    this.isTimeout = false,
    this.isNetworkError = false,
  });

  final String message;
  final int? statusCode;
  final Map<String, String> fieldErrors;
  final bool isTimeout;
  final bool isNetworkError;

  bool get isUnauthorized => statusCode == 401;
  bool get isForbidden => statusCode == 403;
  bool get isNotFound => statusCode == 404;
  bool get isConflict => statusCode == 409;
  bool get isTransientConnectionFailure => isTimeout || isNetworkError;

  factory ApiException.fromDio(DioException error) {
    final statusCode = error.response?.statusCode;
    final data = error.response?.data;

    if (data is Map<String, dynamic>) {
      final detail = (data['detail'] as String?)?.trim();
      final title = (data['title'] as String?)?.trim();
      final rawErrors = data['errors'];
      final fieldErrors = <String, String>{};
      if (rawErrors is Map) {
        for (final entry in rawErrors.entries) {
          fieldErrors[entry.key.toString()] = entry.value.toString();
        }
      }

      String message;
      if (fieldErrors.isNotEmpty) {
        message = fieldErrors.values.first;
      } else if (detail != null && detail.isNotEmpty) {
        message = detail;
      } else if (title != null && title.isNotEmpty) {
        message = title;
      } else {
        message = 'Request failed (HTTP ${statusCode ?? '?'})';
      }

      return ApiException(
        message: message,
        statusCode: statusCode,
        fieldErrors: fieldErrors,
      );
    }

    switch (error.type) {
      case DioExceptionType.connectionTimeout:
      case DioExceptionType.sendTimeout:
      case DioExceptionType.receiveTimeout:
        return const ApiException(
          message: 'Connection timed out. Please check your server and network.',
          isTimeout: true,
        );
      case DioExceptionType.connectionError:
        return const ApiException(
          message: 'Unable to reach the server. Make sure the backend is running.',
          isNetworkError: true,
        );
      case DioExceptionType.cancel:
        return const ApiException(message: 'Request was cancelled.');
      default:
        return ApiException(
          message: statusCode != null
              ? 'Server returned HTTP $statusCode.'
              : 'Network request failed. Please try again.',
          statusCode: statusCode,
          isNetworkError: statusCode == null,
        );
    }
  }

  @override
  String toString() => message;
}

/// Broadcast stream signaling that a refresh token was rejected/expired so the
/// app can cleanly sign out and route back to `/login`.
final sessionExpiredEventsProvider = Provider<StreamController<void>>((ref) {
  final controller = StreamController<void>.broadcast();
  ref.onDispose(controller.close);
  return controller;
});

bool _isPublicAuthPath(String path) {
  return path.endsWith('/auth/login') ||
      path.endsWith('/auth/register') ||
      path.endsWith('/auth/refresh') ||
      path.endsWith('/auth/forgot-password') ||
      path.endsWith('/auth/reset-password');
}

/// Shared Dio HTTP client configured from the active `AppEnv` (`dev` or `prod`).
/// - Attaches `Authorization: Bearer <accessToken>` on protected endpoints
/// - Performs single-flight JWT refresh token rotation on HTTP `401`
/// - Clears stored session and emits a session-expired event when refresh fails
/// - Enables request logging only when `env.enableLogging` is `true`
final apiDioProvider = Provider<Dio>((ref) {
  final env = ref.watch(appEnvProvider);
  final sessionStorage = ref.watch(authSessionStorageProvider);
  final sessionExpiredEvents = ref.watch(sessionExpiredEventsProvider);

  final baseOptions = BaseOptions(
    baseUrl: env.apiBaseUrl,
    connectTimeout: const Duration(seconds: 20),
    sendTimeout: const Duration(seconds: 20),
    receiveTimeout: const Duration(seconds: 45),
    headers: {
      'Accept': 'application/json',
      'Content-Type': 'application/json',
      if (env.apiKey.isNotEmpty) 'X-API-Key': env.apiKey,
    },
  );

  final dio = Dio(baseOptions);
  final refreshDio = Dio(baseOptions);

  Completer<String?>? activeRefresh;

  Future<String?> refreshAccessToken() async {
    if (activeRefresh != null) {
      return activeRefresh!.future;
    }
    final completer = Completer<String?>();
    activeRefresh = completer;

    try {
      final session = await sessionStorage.loadSession();
      final currentRefresh = session?.refreshToken;
      if (session == null || currentRefresh == null || currentRefresh.isEmpty) {
        await sessionStorage.clearSession();
        if (!sessionExpiredEvents.isClosed) sessionExpiredEvents.add(null);
        completer.complete(null);
        return null;
      }

      final response = await refreshDio.post<Map<String, dynamic>>(
        '/auth/refresh',
        data: {'refreshToken': currentRefresh},
      );
      final body = response.data;
      final newAccess = body?['accessToken'] as String?;
      final newRefresh = body?['refreshToken'] as String?;
      final userJson = body?['user'] as Map<String, dynamic>?;

      if (newAccess == null || newAccess.isEmpty) {
        await sessionStorage.clearSession();
        if (!sessionExpiredEvents.isClosed) sessionExpiredEvents.add(null);
        completer.complete(null);
        return null;
      }

      await sessionStorage.saveSession(
        StoredAuthSession(
          isAuthenticated: true,
          userId: (userJson?['id'] as String?) ?? session.userId,
          userName: (userJson?['displayName'] as String?) ?? session.userName,
          userEmail: (userJson?['email'] as String?) ?? session.userEmail,
          accessToken: newAccess,
          refreshToken: newRefresh ?? currentRefresh,
        ),
      );
      completer.complete(newAccess);
      return newAccess;
    } catch (_) {
      await sessionStorage.clearSession();
      if (!sessionExpiredEvents.isClosed) sessionExpiredEvents.add(null);
      completer.complete(null);
      return null;
    } finally {
      activeRefresh = null;
    }
  }

  dio.interceptors.add(
    InterceptorsWrapper(
      onRequest: (options, handler) async {
        final skipAuth = options.extra['_skipAuth'] == true;
        if (!skipAuth && !_isPublicAuthPath(options.path)) {
          final session = await sessionStorage.loadSession();
          final token = session?.accessToken;
          if (token != null && token.isNotEmpty) {
            options.headers['Authorization'] = 'Bearer $token';
          }
        }
        handler.next(options);
      },
      onError: (error, handler) async {
        final request = error.requestOptions;
        final isUnauthorized = error.response?.statusCode == 401;
        final alreadyRetried = request.extra['_authRetried'] == true;
        final skipAuth = request.extra['_skipAuth'] == true;

        if (!isUnauthorized ||
            alreadyRetried ||
            skipAuth ||
            _isPublicAuthPath(request.path)) {
          handler.next(error);
          return;
        }

        final newAccessToken = await refreshAccessToken();
        if (newAccessToken == null || newAccessToken.isEmpty) {
          handler.next(error);
          return;
        }

        request.extra['_authRetried'] = true;
        request.headers['Authorization'] = 'Bearer $newAccessToken';
        try {
          final retryResponse = await dio.fetch<dynamic>(request);
          handler.resolve(retryResponse);
        } on DioException catch (retryError) {
          handler.next(retryError);
        }
      },
    ),
  );

  if (env.enableLogging) {
    dio.interceptors.add(
      LogInterceptor(
        requestHeader: false,
        responseHeader: false,
        requestBody: true,
        responseBody: true,
        logPrint: (obj) => debugPrint(obj.toString()),
      ),
    );
  }

  return dio;
});
