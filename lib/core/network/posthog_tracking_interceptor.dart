import 'package:dio/dio.dart';
import 'package:mobile/core/utils/posthog_analytics.dart';

/// PostHog tracking interceptor that logs all API calls, responses, and errors
class PosthogTrackingInterceptor extends Interceptor {
  final PosthogAnalytics _posthogAnalytics;

  PosthogTrackingInterceptor(this._posthogAnalytics);

  @override
  void onRequest(RequestOptions options, RequestInterceptorHandler handler) {
    final startTime = DateTime.now();
    options.extra['start_time'] = startTime;

    // Track API request initiation
    _posthogAnalytics.trackEvent(
      'API Request Initiated',
      properties: {
        'method': options.method,
        'endpoint': _sanitizeUrl(options.uri.toString()),
        'path': options.path,
        'timestamp': startTime.millisecondsSinceEpoch,
        'has_auth_header': options.headers.containsKey('Authorization'),
        'content_type': options.contentType ?? 'unknown',
        'request_id': _generateRequestId(options),
      },
    );

    handler.next(options);
  }

  @override
  void onResponse(Response response, ResponseInterceptorHandler handler) {
    final endTime = DateTime.now();
    final startTime = response.requestOptions.extra['start_time'] as DateTime?;
    final duration =
        startTime != null ? endTime.difference(startTime).inMilliseconds : 0;

    // Track successful API response
    _posthogAnalytics.trackEvent(
      'API Request Success',
      properties: {
        'method': response.requestOptions.method,
        'endpoint': _sanitizeUrl(response.requestOptions.uri.toString()),
        'path': response.requestOptions.path,
        'status_code': response.statusCode ?? 0,
        'response_time_ms': duration,
        'response_size_bytes': _getResponseSize(response),
        'timestamp': endTime.millisecondsSinceEpoch,
        'request_id': _generateRequestId(response.requestOptions),
        'cache_hit': response.extra['dio_cache_key'] != null,
      },
    );

    handler.next(response);
  }

  @override
  void onError(DioException err, ErrorInterceptorHandler handler) {
    final endTime = DateTime.now();
    final startTime = err.requestOptions.extra['start_time'] as DateTime?;
    final duration =
        startTime != null ? endTime.difference(startTime).inMilliseconds : 0;

    // Determine error category
    final errorCategory = _categorizeError(err);
    final isNetworkError = _isNetworkError(err);
    final isClientError = _isClientError(err);
    final isServerError = _isServerError(err);

    // Track API error
    _posthogAnalytics.trackEvent(
      'API Request Error',
      properties: {
        'method': err.requestOptions.method,
        'endpoint': _sanitizeUrl(err.requestOptions.uri.toString()),
        'path': err.requestOptions.path,
        'error_type': err.type.toString(),
        'error_category': errorCategory,
        'status_code': err.response?.statusCode ?? 0,
        'error_message': _sanitizeErrorMessage(err.message) ?? 'Unknown error',
        'response_time_ms': duration,
        'timestamp': endTime.millisecondsSinceEpoch,
        'request_id': _generateRequestId(err.requestOptions),
        'is_network_error': isNetworkError,
        'is_client_error': isClientError,
        'is_server_error': isServerError,
        'retry_count': err.requestOptions.extra['retry_count'] ?? 0,
      },
    );

    // Track specific error types for better analytics
    if (isNetworkError) {
      _posthogAnalytics.trackEvent(
        'Network Error',
        properties: {
          'endpoint': _sanitizeUrl(err.requestOptions.uri.toString()),
          'error_type': err.type.toString(),
          'message': _sanitizeErrorMessage(err.message) ?? 'Unknown error',
        },
      );
    }

    if (err.response?.statusCode == 401) {
      _posthogAnalytics.trackEvent(
        'Authentication Error',
        properties: {
          'endpoint': _sanitizeUrl(err.requestOptions.uri.toString()),
          'status_code': 401,
        },
      );
    }

    if (err.response?.statusCode == 403) {
      _posthogAnalytics.trackEvent(
        'Authorization Error',
        properties: {
          'endpoint': _sanitizeUrl(err.requestOptions.uri.toString()),
          'status_code': 403,
        },
      );
    }

    if (err.response?.statusCode != null && err.response!.statusCode! >= 500) {
      _posthogAnalytics.trackEvent(
        'Server Error',
        properties: {
          'endpoint': _sanitizeUrl(err.requestOptions.uri.toString()),
          'status_code': err.response!.statusCode ?? 0,
          'error_message':
              _sanitizeErrorMessage(err.message) ?? 'Unknown error',
        },
      );
    }

    handler.next(err);
  }

  /// Generate a unique request ID for tracking
  String _generateRequestId(RequestOptions options) {
    return '${options.method}_${options.path}_${DateTime.now().millisecondsSinceEpoch}';
  }

  /// Sanitize URL to remove sensitive information
  String _sanitizeUrl(String url) {
    try {
      final uri = Uri.parse(url);
      final sanitizedQuery = <String, String>{};

      // Remove sensitive query parameters
      uri.queryParameters.forEach((key, value) {
        if (!_isSensitiveParameter(key)) {
          sanitizedQuery[key] = value;
        } else {
          sanitizedQuery[key] = '[REDACTED]';
        }
      });

      return uri.replace(queryParameters: sanitizedQuery).toString();
    } catch (e) {
      return url.replaceAll(
          RegExp(r'(token|key|password|secret)=([^&]+)', caseSensitive: false),
          r'$1=[REDACTED]');
    }
  }

  /// Check if parameter contains sensitive information
  bool _isSensitiveParameter(String key) {
    final sensitiveKeys = [
      'token',
      'key',
      'password',
      'secret',
      'auth',
      'bearer'
    ];
    return sensitiveKeys
        .any((sensitive) => key.toLowerCase().contains(sensitive));
  }

  /// Sanitize error message to remove sensitive information
  String? _sanitizeErrorMessage(String? message) {
    if (message == null) return null;

    // Remove potential tokens, passwords, etc. from error messages
    return message
        .replaceAll(
            RegExp(r'token["\s:=]+[a-zA-Z0-9._-]+', caseSensitive: false),
            'token=[REDACTED]')
        .replaceAll(RegExp(r'password["\s:=]+[^\s"]+', caseSensitive: false),
            'password=[REDACTED]')
        .replaceAll(RegExp(r'bearer\s+[a-zA-Z0-9._-]+', caseSensitive: false),
            'bearer [REDACTED]');
  }

  /// Get response size in bytes
  int _getResponseSize(Response response) {
    try {
      if (response.data is String) {
        return (response.data as String).length;
      } else if (response.data is List<int>) {
        return (response.data as List<int>).length;
      } else if (response.data is Map || response.data is List) {
        // Estimate size for JSON objects
        return response.data.toString().length;
      }
      return 0;
    } catch (e) {
      return 0;
    }
  }

  /// Categorize error for better analytics
  String _categorizeError(DioException err) {
    switch (err.type) {
      case DioExceptionType.connectionTimeout:
      case DioExceptionType.sendTimeout:
      case DioExceptionType.receiveTimeout:
        return 'timeout';
      case DioExceptionType.badCertificate:
        return 'certificate';
      case DioExceptionType.connectionError:
        return 'connection';
      case DioExceptionType.badResponse:
        final statusCode = err.response?.statusCode;
        if (statusCode != null) {
          if (statusCode >= 400 && statusCode < 500) {
            return 'client_error';
          } else if (statusCode >= 500) {
            return 'server_error';
          }
        }
        return 'bad_response';
      case DioExceptionType.cancel:
        return 'cancelled';
      case DioExceptionType.unknown:
        return 'unknown';
    }
  }

  /// Check if error is network-related
  bool _isNetworkError(DioException err) {
    return err.type == DioExceptionType.connectionError ||
        err.type == DioExceptionType.connectionTimeout ||
        err.type == DioExceptionType.sendTimeout ||
        err.type == DioExceptionType.receiveTimeout ||
        err.type == DioExceptionType.badCertificate ||
        (err.type == DioExceptionType.unknown &&
            err.message?.toLowerCase().contains('socket') == true);
  }

  /// Check if error is client-side (4xx)
  bool _isClientError(DioException err) {
    final statusCode = err.response?.statusCode;
    return statusCode != null && statusCode >= 400 && statusCode < 500;
  }

  /// Check if error is server-side (5xx)
  bool _isServerError(DioException err) {
    final statusCode = err.response?.statusCode;
    return statusCode != null && statusCode >= 500;
  }
}
