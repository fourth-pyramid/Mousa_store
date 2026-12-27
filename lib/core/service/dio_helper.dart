// ignore_for_file: avoid_classes_with_only_static_members, avoid_dynamic_calls // Static Dio client abstraction with dynamic HTTP JSON payload processing

import 'dart:async';

import 'package:dio/dio.dart';
import 'package:flutter/foundation.dart';
import 'package:mousa_store/core/config/app_env.dart';
import 'package:mousa_store/core/di/service_locator.dart';
import 'package:mousa_store/core/service/cache_helper.dart';
import 'package:mousa_store/core/service/pretty_dio_logger.dart';
import 'package:mousa_store/core/service/stability_interceptor.dart';
import 'package:mousa_store/core/utils/app_logger.dart';
import 'package:mousa_store/core/utils/error_sanitizer.dart';

class DioHelper {
  static Dio? _dio;

  /// Returns the global Dio instance, automatically initializing if needed.
  static Dio get dio {
    _dio ??= _createDio();
    return _dio!;
  }

  static set dio(Dio value) {
    _dio = value;
  }

  static VoidCallback? onSessionExpired;
  static Future<bool>? _refreshInFlight;
  static bool _isHandlingSessionExpiry = false;

  static final Map<String, dynamic> _initialHeaders = {
    'Accept': 'application/json',
  };

  static String get currentLanguage =>
      (_initialHeaders['Accept-Language'] as String?) ?? 'ar';

  static void setDeviceId(String deviceId) {
    if (deviceId.trim().isEmpty) return;
    _initialHeaders['X-Device-Id'] = deviceId;
    _dio?.options.headers['X-Device-Id'] = deviceId;
  }

  static Dio _createDio() {
    final headers = Map<String, dynamic>.from(_initialHeaders);
    headers['Accept'] = 'application/json';
    headers['X-Device-Id'] ??= CacheHelper.getDeviceId();
    headers['Accept-Language'] ??= currentLanguage;

    final client = Dio(
      BaseOptions(
        baseUrl: AppEnv.baseUrl,
        connectTimeout: Duration(milliseconds: AppEnv.apiTimeout),
        receiveTimeout: Duration(milliseconds: AppEnv.apiTimeout),
        receiveDataWhenStatusError: true,
        headers: headers,
      ),
    );

    if (getIt.isRegistered<StabilityInterceptor>()) {
      client.interceptors.add(getIt<StabilityInterceptor>());
    }
    if (kDebugMode) client.interceptors.add(PrettyDioLogger());
    client.interceptors.add(DuplicateRequestInterceptor());
    client.interceptors.add(
      InterceptorsWrapper(
        onRequest: (options, handler) async {
          if (!CacheHelper.isSecureStorageHydrated) {
            await CacheHelper.ensureSecureStorageLoaded();
          }

          options.headers['Accept'] = 'application/json';
          options.headers['X-Device-Id'] =
              (_initialHeaders['X-Device-Id'] as String?) ??
              CacheHelper.getDeviceId();
          options.headers['Accept-Language'] ??= currentLanguage;

          final authHeader = options.headers['Authorization']?.toString();
          if (authHeader == null || authHeader.trim().isEmpty) {
            final token = CacheHelper.getToken();
            if (token != null && token.isNotEmpty) {
              options.headers['Authorization'] = 'Bearer $token';
            } else {
              options.headers.remove('Authorization');
            }
          }
          handler.next(options);
        },
        onError: (e, handler) async {
          if (e.response?.statusCode == 401 &&
              !e.requestOptions.path.contains('refresh') &&
              e.requestOptions.extra['_retriedAfterRefresh'] != true) {
            final hasAccessToken = CacheHelper.getToken()?.isNotEmpty ?? false;
            final hasRefreshToken =
                CacheHelper.getRefreshToken()?.isNotEmpty ?? false;
            if (!hasAccessToken && !hasRefreshToken) {
              // Guest user: never attempt refresh or redirect to Login on 401.
              return handler.next(e);
            }

            AppLogger.debug(
              '🔄 401 Unauthorized: Attempting to refresh token...',
            );

            final isRefreshed = await refreshAccessToken();

            if (isRefreshed) {
              final newToken = CacheHelper.getToken();
              if (newToken != null && newToken.isNotEmpty) {
                AppLogger.debug(
                  '✅ Token refreshed successfully. Retrying request',
                );

                e.requestOptions.extra['_retriedAfterRefresh'] = true;
                e.requestOptions.headers['Authorization'] = 'Bearer $newToken';

                try {
                  final response = await dio.fetch<dynamic>(e.requestOptions);
                  return handler.resolve(response);
                } on DioException catch (retryError) {
                  return handler.next(retryError);
                }
              }
            } else if (!_isHandlingSessionExpiry) {
              _isHandlingSessionExpiry = true;
              AppLogger.debug(
                '❌ Failed to refresh token. Triggering session expiration',
              );
              onSessionExpired?.call();
            }
          }
          return handler.next(e);
        },
      ),
    );

    return client;
  }

  static void init() {
    _refreshInFlight = null;
    _isHandlingSessionExpiry = false;
    _dio = _createDio();
  }

  /// Clears the cached [Dio] instance so it is created lazily on the first
  /// HTTP request instead of blocking app startup.
  static void reset() {
    _refreshInFlight = null;
    _isHandlingSessionExpiry = false;
    _dio = null;
  }

  /// Ensures StabilityInterceptor is attached at the front of the interceptor pipeline.
  static void attachStabilityInterceptor(StabilityInterceptor interceptor) {
    if (_dio != null &&
        _dio!.interceptors.every((i) => i is! StabilityInterceptor)) {
      _dio!.interceptors.insert(0, interceptor);
    }
  }

  static Future<bool> refreshAccessToken() {
    final existing = _refreshInFlight;
    if (existing != null) {
      return existing;
    }

    final future = _performRefreshAccessToken();
    _refreshInFlight = future;
    return future.whenComplete(() {
      if (identical(_refreshInFlight, future)) {
        _refreshInFlight = null;
      }
    });
  }

  static Future<bool> _performRefreshAccessToken() async {
    final refreshToken = CacheHelper.getRefreshToken();
    if (refreshToken == null) {
      AppLogger.debug(
        'Refresh token expired or missing. User must login again.',
      );
      return false;
    }

    try {
      final response = await dio.post<dynamic>(
        'refresh',
        data: {'refresh_token': refreshToken},
      );

      final data = response.data as Map<String, dynamic>? ?? {};

      if (data['success'] == true ||
          data['status']?.toString().toLowerCase() == 'success' ||
          data['access_token'] != null ||
          data['token'] != null) {
        final newAccessToken = (data['access_token'] ?? data['token'])
            ?.toString();
        final newRefreshToken = data['refresh_token']?.toString();

        if (newAccessToken != null && newAccessToken.isNotEmpty) {
          setToken(newAccessToken);
          await CacheHelper.saveToken(newAccessToken);
          if (newRefreshToken != null && newRefreshToken.isNotEmpty) {
            await CacheHelper.saveRefreshToken(newRefreshToken);
          }
          AppLogger.debug('✅ Token refreshed and saved successfully');
          return true;
        }
      }

      AppLogger.debug('❌ Refresh token response invalid');
      return false;
    } on Object catch (e) {
      AppLogger.debug('❌ Error refreshing token: $e');
      return false;
    }
  }

  static void setToken(String token) {
    if (token.isEmpty) {
      clearToken();
      return;
    }
    _isHandlingSessionExpiry = false;
    _initialHeaders['Authorization'] = 'Bearer $token';
    _dio?.options.headers['Authorization'] = 'Bearer $token';
  }

  static void clearToken() {
    _initialHeaders.remove('Authorization');
    _dio?.options.headers.remove('Authorization');
  }

  static void setLanguage(String language) {
    _initialHeaders['Accept-Language'] = language;
    _dio?.options.headers['Accept-Language'] = language;
  }

  static Future<Response<dynamic>> getData({
    required String url,
    Map<String, dynamic>? query,
    String? token,
    String? language,
    CancelToken? cancelToken,
  }) async {
    try {
      return await dio.get(
        url,
        queryParameters: query,
        cancelToken: cancelToken,
        options: Options(
          headers: {
            if (token != null) 'Authorization': 'Bearer $token',
            'Accept-Language': ?language,
          },
        ),
      );
    } on DioException catch (e) {
      throw _handleError(e);
    }
  }

  static Future<Response<dynamic>> postData({
    required String url,
    required Map<String, dynamic> data,
    Map<String, dynamic>? query,
    String? token,
    String? language,
    CancelToken? cancelToken,
  }) async {
    try {
      return await dio.post(
        url,
        data: data,
        queryParameters: query,
        cancelToken: cancelToken,
        options: Options(
          headers: {
            if (token != null) 'Authorization': 'Bearer $token',
            'Accept-Language': ?language,
          },
        ),
      );
    } on DioException catch (e) {
      throw _handleError(e);
    }
  }

  static Future<Response<dynamic>> putData({
    required String url,
    required Map<String, dynamic> data,
    Map<String, dynamic>? query,
    String? token,
    String? language,
    CancelToken? cancelToken,
  }) async {
    try {
      return await dio.put(
        url,
        data: data,
        queryParameters: query,
        cancelToken: cancelToken,
        options: Options(
          headers: {
            if (token != null) 'Authorization': 'Bearer $token',
            'Accept-Language': ?language,
          },
        ),
      );
    } on DioException catch (e) {
      throw _handleError(e);
    }
  }

  static Future<Response<dynamic>> deleteData({
    required String url,
    Map<String, dynamic>? data,
    Map<String, dynamic>? query,
    String? token,
    String? language,
    CancelToken? cancelToken,
  }) async {
    try {
      return await dio.delete(
        url,
        data: data,
        queryParameters: query,
        cancelToken: cancelToken,
        options: Options(
          headers: {
            if (token != null) 'Authorization': 'Bearer $token',
            'Accept-Language': ?language,
          },
        ),
      );
    } on DioException catch (e) {
      throw _handleError(e);
    }
  }

  static CustomDioError _handleError(DioException e) {
    // Cancelled requests are intentional — not real errors
    if (e.type == DioExceptionType.cancel) {
      return CustomDioError(message: 'Request cancelled', originalException: e);
    }

    final lang = currentLanguage;
    final isAr = lang.toLowerCase().startsWith('ar');
    final fallbackMessage = isAr
        ? 'حدث خطأ، حاول مرة أخرى'
        : 'Something went wrong, please try again';
    var errorMessage = fallbackMessage;

    if (e.type == DioExceptionType.connectionTimeout ||
        e.type == DioExceptionType.sendTimeout ||
        e.type == DioExceptionType.receiveTimeout ||
        e.type == DioExceptionType.connectionError) {
      errorMessage = isAr ? 'لا يوجد اتصال بالإنترنت' : 'No Internet Connection';
    } else if (e.type == DioExceptionType.unknown &&
        e.message != null &&
        e.message!.contains('SocketException')) {
      errorMessage = isAr ? 'لا يوجد اتصال بالإنترنت' : 'No Internet Connection';
    }

    if (e.response != null && e.response?.data is Map) {
      final data = e.response!.data;

      if (data['message'] != null) {
        errorMessage = data['message'].toString();
      } else if (data['errors'] != null && data['errors'] is Map) {
        final errors = data['errors'] as Map;
        if (errors.isNotEmpty) {
          final firstKey = errors.keys.first;
          final firstErrorList = errors[firstKey];
          if (firstErrorList is List && firstErrorList.isNotEmpty) {
            errorMessage = firstErrorList.first.toString();
          } else if (firstErrorList != null) {
            errorMessage = firstErrorList.toString();
          }
        }
      }
    }

    final statusCode = e.response?.statusCode;
    final sanitized =
        (statusCode != null &&
            statusCode >= 500 &&
            (errorMessage.trim().isEmpty ||
                isTechnicalErrorMessage(errorMessage)))
        ? sanitizeErrorMessage('', languageCode: lang)
        : sanitizeErrorMessage(errorMessage, languageCode: lang);

    AppLogger.debug('🔴 Dio Error ($statusCode): $errorMessage');

    return CustomDioError(
      message: sanitized,
      statusCode: statusCode,
      originalException: e,
    );
  }
}

// ─── Duplicate Request Guard ────────────────────────────────────────────────

/// Coalesces duplicate in-flight GET requests so identical concurrent
/// calls share a single network round-trip.
class DuplicateRequestInterceptor extends Interceptor {
  final _inFlight = <String, Completer<Response<dynamic>>>{};

  static String _key(RequestOptions o) => '${o.method}::${o.uri}';

  @override
  void onRequest(RequestOptions options, RequestInterceptorHandler handler) {
    if (options.method != 'GET') {
      handler.next(options);
      return;
    }
    final key = _key(options);
    final existingCompleter = _inFlight[key];

    if (existingCompleter != null) {
      AppLogger.debug(
        '⚡ DEDUP: coalescing duplicate GET request — ${options.path}',
      );
      unawaited(
        existingCompleter.future
            .then((res) {
              handler.resolve(
                Response<dynamic>(
                  requestOptions: options,
                  data: res.data,
                  headers: res.headers,
                  statusCode: res.statusCode,
                  statusMessage: res.statusMessage,
                  isRedirect: res.isRedirect,
                  redirects: res.redirects,
                  extra: res.extra,
                ),
              );
            })
            .catchError((Object err) {
              if (err is DioException) {
                handler.reject(
                  DioException(
                    requestOptions: options,
                    error: err.error,
                    response: err.response,
                    type: err.type,
                    message: err.message,
                  ),
                );
              } else {
                handler.reject(
                  DioException(requestOptions: options, error: err),
                );
              }
            }),
      );
      return;
    }

    final completer = Completer<Response<dynamic>>();
    // Prevents unhandled asynchronous exception in Dart VM when requests fail and have no dedup listeners
    completer.future.ignore();
    _inFlight[key] = completer;
    handler.next(options);
  }

  @override
  void onResponse(
    Response<dynamic> response,
    ResponseInterceptorHandler handler,
  ) {
    final key = _key(response.requestOptions);
    final completer = _inFlight.remove(key);
    if (completer != null && !completer.isCompleted) {
      completer.complete(response);
    }
    handler.next(response);
  }

  @override
  void onError(DioException err, ErrorInterceptorHandler handler) {
    final key = _key(err.requestOptions);
    final completer = _inFlight.remove(key);
    if (completer != null && !completer.isCompleted) {
      completer.completeError(err);
    }
    handler.next(err);
  }
}

// ─── Error model ─────────────────────────────────────────────────────────────

class CustomDioError implements Exception {
  CustomDioError({
    required this.message,
    required this.originalException,
    this.statusCode,
  });
  final String message;
  final int? statusCode;
  final DioException originalException;

  @override
  String toString() => message;
}
