import 'package:dio/dio.dart';
import 'package:logger/logger.dart';
import 'package:flutter/foundation.dart';

/// Debug logging interceptor for detailed network analysis
class DebugLoggingInterceptor extends Interceptor {
  DebugLoggingInterceptor({this.duplicateWindowMs = 800, this.compact = true});

  /// Time window to suppress verbose duplicate logs (milliseconds)
  final int duplicateWindowMs;

  /// When true, print a one-line summary instead of multi-line block for duplicates
  final bool compact;

  final Logger _logger = Logger(
    printer: PrettyPrinter(
      methodCount: 0,
      errorMethodCount: 5,
      lineLength: 140,
      colors: true,
      printEmojis: true,
      dateTimeFormat: DateTimeFormat.dateAndTime,
    ),
  );

  static final Map<String, DateTime> _recentRequests = {};
  static final Map<String, int> _duplicateCounters = {};

  bool _isDuplicate(String signature) {
    final now = DateTime.now();
    final last = _recentRequests[signature];
    if (last != null &&
        now.difference(last).inMilliseconds < duplicateWindowMs) {
      _recentRequests[signature] = now; // update timestamp
      _duplicateCounters[signature] = (_duplicateCounters[signature] ?? 1) + 1;
      return true;
    }
    _recentRequests[signature] = now;
    _duplicateCounters.remove(signature);
    return false;
  }

  Map<String, dynamic> _sanitizeHeaders(Map<String, dynamic> headers) {
    final sanitized = Map<String, dynamic>.from(headers);
    if (sanitized.containsKey('Authorization')) {
      sanitized['Authorization'] = '[REDACTED]';
    }
    return sanitized;
  }

  dynamic _sanitizeData(dynamic data) {
    if (data is Map<String, dynamic>) {
      final sanitized = Map<String, dynamic>.from(data);
      const sensitiveKeys = ['password', 'token', 'secret', 'access_token'];
      for (final key in sensitiveKeys) {
        if (sanitized.containsKey(key)) {
          sanitized[key] = '[REDACTED]';
        }
      }
      return sanitized;
    }
    return data;
  }

  @override
  void onRequest(RequestOptions options, RequestInterceptorHandler handler) {
    if (!kDebugMode) {
      handler.next(options);
      return;
    }

    final signature =
        '${options.method}|${options.uri}|${options.data.hashCode}|${options.queryParameters.hashCode}';
    final duplicate = _isDuplicate(signature);

    if (duplicate && compact) {
      final count =
          _duplicateCounters[signature] ?? 2; // at least 2 occurrences
      _logger.d(
          '🔁 ${options.method} ${options.uri} (duplicate x$count within ${duplicateWindowMs}ms suppressed)');
      handler.next(options);
      return;
    }

    _logger.d('''
🚀 REQUEST ${options.method} ${options.uri}
Headers: ${_sanitizeHeaders(options.headers)}
Query: ${options.queryParameters.isEmpty ? '{}' : options.queryParameters}
Data: ${_sanitizeData(options.data)}
''');
    handler.next(options);
  }

  @override
  void onResponse(Response response, ResponseInterceptorHandler handler) {
    if (!kDebugMode) {
      handler.next(response);
      return;
    }
    final req = response.requestOptions;
    final signature =
        '${req.method}|${req.uri}|${req.data.hashCode}|${req.queryParameters.hashCode}';
    final duplicate = _duplicateCounters.containsKey(signature);

    if (duplicate && compact) {
      _logger.i(
          '✅ ${req.method} ${req.uri} -> ${response.statusCode} (duplicate batch)');
      handler.next(response);
      return;
    }

    final dataStr = response.data.toString();
    final truncated =
        dataStr.length > 600 ? '${dataStr.substring(0, 600)}…' : dataStr;
    _logger.i('''
✅ RESPONSE ${response.statusCode} ${req.method} ${req.uri}
Data: $truncated
''');
    handler.next(response);
  }

  @override
  void onError(DioException err, ErrorInterceptorHandler handler) {
    if (!kDebugMode) {
      handler.next(err);
      return;
    }
    final req = err.requestOptions;
    _logger.e('''
❌ ERROR ${err.response?.statusCode ?? '-'} ${req.method} ${req.uri}
Type: ${err.type} | Msg: ${err.message}
Body: ${_sanitizeData(err.response?.data)}
''');
    handler.next(err);
  }
}
