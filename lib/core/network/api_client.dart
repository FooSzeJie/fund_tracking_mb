import 'package:dio/dio.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../config/app_env.dart';
import '../storage/auth_session_storage.dart';

/// Shared Dio HTTP client configured from the active `AppEnv` (`dev` or `prod`).
/// Automatically attaches `Authorization: Bearer <accessToken>` from encrypted
/// session storage when present, and enables request logging only when
/// `env.enableLogging` is `true` (disabled in `prod`).
final apiDioProvider = Provider<Dio>((ref) {
  final env = ref.watch(appEnvProvider);
  final sessionStorage = ref.watch(authSessionStorageProvider);

  final dio = Dio(
    BaseOptions(
      baseUrl: env.apiBaseUrl,
      connectTimeout: const Duration(seconds: 15),
      receiveTimeout: const Duration(seconds: 20),
      headers: const {
        'Accept': 'application/json',
        'Content-Type': 'application/json',
      },
    ),
  );

  dio.interceptors.add(
    InterceptorsWrapper(
      onRequest: (options, handler) async {
        final session = await sessionStorage.loadSession();
        final token = session?.accessToken;
        if (token != null && token.isNotEmpty) {
          options.headers['Authorization'] = 'Bearer $token';
        }
        handler.next(options);
      },
    ),
  );

  if (env.enableLogging) {
    dio.interceptors.add(
      LogInterceptor(
        requestBody: true,
        responseBody: true,
        logPrint: (obj) => debugPrint(obj.toString()),
      ),
    );
  }

  return dio;
});
