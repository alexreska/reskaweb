import 'dart:async';
import 'dart:math' as math;

import 'package:dio/dio.dart';

class RetryInterceptor extends Interceptor {
  final Dio _dio;
  final int maxRetries;
  final Duration delayFactor;

  RetryInterceptor(this._dio, {this.maxRetries = 3, this.delayFactor = const Duration(milliseconds: 300)});

  bool _shouldRetry(DioException err) {
    final options = err.requestOptions;
    // Only retry GET requests by default (idempotent)
    if (options.method.toUpperCase() != 'GET') return false;

    // Retry on timeout/connection errors or 5xx status codes
    if (err.type == DioExceptionType.connectionTimeout ||
        err.type == DioExceptionType.receiveTimeout ||
        err.type == DioExceptionType.sendTimeout ||
        err.type == DioExceptionType.connectionError ||
        err.type == DioExceptionType.unknown) {
      return true;
    }

    final statusCode = err.response?.statusCode ?? 0;
    if (statusCode >= 500 && statusCode < 600) return true;

    return false;
  }

  @override
  void onError(DioException err, ErrorInterceptorHandler handler) async {
    try {
      if (!_shouldRetry(err)) {
        return handler.next(err);
      }

      // Track retry count in request extras
      final reqOptions = err.requestOptions;
      int retryCount = (reqOptions.extra['retry_count'] as int?) ?? 0;
      if (retryCount >= maxRetries) {
        return handler.next(err);
      }

      retryCount += 1;
      reqOptions.extra['retry_count'] = retryCount;

      // backoff with jitter
      final jitter = math.Random().nextInt(100);
      final waitMs = delayFactor.inMilliseconds * retryCount + jitter;
      await Future.delayed(Duration(milliseconds: waitMs));

      // Perform the retry with the same requestOptions
      final Response response = await _dio.fetch(reqOptions);
      return handler.resolve(response);
    } catch (e) {
      // If retry also failed, forward the original error
      return handler.next(err);
    }
  }
}
