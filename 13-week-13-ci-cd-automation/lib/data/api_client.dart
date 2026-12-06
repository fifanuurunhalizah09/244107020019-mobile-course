import 'dart:async';

import 'package:dio/dio.dart';

import 'auth_repository.dart';
import 'token_store.dart';

/// Interceptor untuk auto-retry dengan exponential backoff sesuai Jobsheet Slide 6
class RetryInterceptor extends Interceptor {
  RetryInterceptor({
    required this.dio,
    this.maxRetries = 3,
    this.retryDelays = const [
      Duration(seconds: 1),
      Duration(seconds: 2),
      Duration(seconds: 5),
    ],
  });

  final Dio dio;
  final int maxRetries;
  final List<Duration> retryDelays;

  @override
  Future<void> onError(
    DioException err,
    ErrorInterceptorHandler handler,
  ) async {
    final extra = err.requestOptions.extra;
    final retryCount = (extra['retry_count'] as int?) ?? 0;

    // Hanya retry untuk error koneksi, timeout, atau 5xx server error
    final isRetryable =
        err.type == DioExceptionType.connectionTimeout ||
        err.type == DioExceptionType.receiveTimeout ||
        err.type == DioExceptionType.connectionError ||
        (err.response != null &&
            err.response!.statusCode != null &&
            err.response!.statusCode! >= 500);

    if (isRetryable && retryCount < maxRetries) {
      final nextCount = retryCount + 1;
      extra['retry_count'] = nextCount;

      final delayIndex = (retryCount < retryDelays.length)
          ? retryCount
          : (retryDelays.length - 1);
      final delay = retryDelays[delayIndex];

      await Future.delayed(delay);

      try {
        final response = await dio.fetch(err.requestOptions);
        return handler.resolve(response);
      } on DioException catch (nextErr) {
        return super.onError(nextErr, handler);
      } catch (e) {
        return handler.next(err);
      }
    }

    return super.onError(err, handler);
  }
}

/// Custom Cache Interceptor sederhana
class CacheInterceptor extends Interceptor {
  final Map<String, Response> _cache = {};

  @override
  void onRequest(RequestOptions options, RequestInterceptorHandler handler) {
    if (options.method.toUpperCase() == 'GET' &&
        options.extra['use_cache'] == true) {
      final cached = _cache[options.uri.toString()];
      if (cached != null) {
        return handler.resolve(cached);
      }
    }
    super.onRequest(options, handler);
  }

  @override
  void onResponse(Response response, ResponseInterceptorHandler handler) {
    if (response.requestOptions.method.toUpperCase() == 'GET') {
      _cache[response.requestOptions.uri.toString()] = response;
    }
    super.onResponse(response, handler);
  }
}

Dio buildApiClient(TokenStore store, AuthRepository auth) {
  final dio = Dio(
    BaseOptions(
      baseUrl: 'https://example-campus-api.test',
      connectTimeout: const Duration(seconds: 10),
      receiveTimeout: const Duration(seconds: 15),
      headers: {
        'Accept-Encoding': 'gzip, deflate, br',
        'Accept': 'application/json',
      },
    ),
  );

  // 1. Auth Interceptor
  dio.interceptors.add(
    InterceptorsWrapper(
      onRequest: (options, handler) async {
        final access = await store.readAccess();
        if (access != null) {
          options.headers['Authorization'] = 'Bearer $access';
        }
        handler.next(options);
      },
      onError: (e, handler) async {
        if (e.response?.statusCode == 401) {
          final refresh = await store.readRefresh();
          if (refresh == null) return handler.next(e);
          try {
            final renewed = await auth.refresh(refresh);
            await store.save(access: renewed, refresh: refresh);
            final retry = await dio.fetch(
              e.requestOptions..headers['Authorization'] = 'Bearer $renewed',
            );
            return handler.resolve(retry);
          } catch (_) {
            await store.clear();
          }
        }
        handler.next(e);
      },
    ),
  );

  // 2. Retry Interceptor
  dio.interceptors.add(RetryInterceptor(dio: dio));

  // 3. Cache Interceptor
  dio.interceptors.add(CacheInterceptor());

  return dio;
}
