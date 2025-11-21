import 'dart:async';
import 'package:dio/dio.dart';
import 'package:logger/logger.dart';
import 'package:injectable/injectable.dart';
import 'package:mobile/core/utils/posthog_analytics.dart';
import 'package:mobile/injected_container.dart';
import '../../features/authentication/data/source/local/jwt_local_service.dart';
import '../../configs/errors/errors.dart';
import '../../core/constants/dio_cache_options.dart';
import '../../core/constants/endpoints.dart';
import '../../core/resources/secure_storage.dart';

@injectable
class AuthInterceptor extends Interceptor {
  final JwtLocalService _jwtLocalService;

  AuthInterceptor(this._jwtLocalService);

  // Concurrency guard so only one refresh occurs at a time
  static Future<String?>? _refreshingTokenFuture;

  /// Check if an endpoint can work without authentication
  bool _isPublicEndpoint(RequestOptions options) {
    const publicPaths = [
      '/wp-json/mecexternal/v1/events',
      '/mecexternal/v1/events',
      '/wp-json/wp/v2/posts',
      '/wp-json/wp/v2/pages',
    ];

    final candidates = <String?>[options.path, options.uri.path]
        .whereType<String>()
        .map((p) => p.toLowerCase())
        .toList(growable: false);

    return publicPaths.any((publicPath) =>
        candidates.any((candidate) => candidate.contains(publicPath)));   
  }

  Future<String?> _refreshToken([Logger? logger]) async {
    // If another call already started refreshing, await it
    if (_refreshingTokenFuture != null) return _refreshingTokenFuture;
    final completer = Completer<String?>();
    _refreshingTokenFuture = completer.future;
    try {
      // Get the current token to attempt validation refresh
      final currentToken = await _jwtLocalService.getToken();
      if (currentToken.isEmpty) {
        logger?.i('JWT refresh failed: No existing token to refresh');
        completer.complete(null);
        return null;
      }

      final dio = Dio(BaseOptions(
        baseUrl: wpJwtApiUrl,
        connectTimeout: const Duration(seconds: 10),
        receiveTimeout: const Duration(seconds: 10),
      ));
      
      // Try validating the token - some JWT plugins extend expiry on validation
      final resp = await dio.post('/token/validate', 
        options: Options(headers: {
          'Authorization': 'Bearer $currentToken',
          'skip-auth': 'true', // Prevent circular interceptor calls
        })
      );
      
      if (resp.statusCode == 200 && resp.data is Map) {
        // If validation succeeds, the token might have been refreshed
        if (resp.data['token'] != null) {
          final newToken = resp.data['token'] as String;
          await _jwtLocalService.saveToken(newToken);
          logger?.i('JWT refresh succeeded via validation');
          injector<PosthogAnalytics>().trackEvent('jwt_refresh_success');
          completer.complete(newToken);
          return newToken;
        } else {
          // Token is still valid, no refresh needed
          logger?.i('JWT token validated successfully, no refresh needed');
          completer.complete(currentToken);
          return currentToken;
        }
      } else {
        // Log as debug for expected 403 responses, warning for others
        if (resp.statusCode == 403) {
          logger?.d('JWT refresh failed: token expired/invalid (expected)');
        } else {
          logger?.w('JWT refresh failed: status=${resp.statusCode}');
        }
        // Token is invalid, clear it and force re-login
        await _jwtLocalService.deleteToken();
        try {
          // Clear secure storage and caches to remove any stale data tied to the session
          try {
            injector<SecureStorage>().deleteAll();
          } catch (_) {}
          try {
            baseCacheStore.clean();
            eventsCacheStore.clean();
          } catch (_) {}
        } catch (_) {}
        
        // Only track unexpected refresh failures in analytics
        if (resp.statusCode != 403) {
          injector<PosthogAnalytics>().trackEvent('jwt_refresh_failed', properties: {
            'status': '${resp.statusCode}',
          });
        }
        completer.complete(null);
        return null;
      }
    } catch (e) {
      // Log as warning instead of error for expected token expiry scenarios
      if (e.toString().contains('403') || e.toString().contains('expired')) {
        logger?.w('JWT refresh failed (token expired/invalid)');
      } else {
        logger?.e('JWT refresh exception: $e');
      }
      
      // Clear invalid token and force re-login
      await _jwtLocalService.deleteToken();
      try {
        injector<SecureStorage>().deleteAll();
      } catch (_) {}
      try {
        baseCacheStore.clean();
        eventsCacheStore.clean();
      } catch (_) {}
      injector<PosthogAnalytics>().trackEvent('jwt_refresh_exception', properties: {
        'error': e.toString(),
      });
      completer.complete(null);
      return null;
    } finally {
      // Reset guard after listeners received result
      _refreshingTokenFuture = null;
    }
  }

  @override
  void onRequest(
      RequestOptions options, RequestInterceptorHandler handler) async {
    // Skip token injection for auth endpoints to avoid circular calls
    if (options.path.contains('/wp-json/jwt-auth/') ||
        options.headers.containsKey('skip-auth')) {
      handler.next(options);
      return;
    }

    // Check if this is a public endpoint that can work without auth
  final isPublicEndpoint = _isPublicEndpoint(options);
    if (isPublicEndpoint) {
      // Try with auth first, but allow fallback to no auth
      options.extra['allow_unauthenticated'] = true;
    }

    try {
      final token = await _jwtLocalService.getToken();
      
      // [CYBER OFFICER] Protocol: Validate token format before usage
      if (token.isNotEmpty) {
        final parts = token.split('.');
        if (parts.length != 3) {
          final logger = injector<Logger>();
          logger.e('Security: Invalid JWT format detected (parts=${parts.length}). Aborting request and clearing session.');
          
          // Security Action: Invalidate session immediately
          await _jwtLocalService.deleteToken();
          try {
            injector<SecureStorage>().deleteAll();
          } catch (_) {}
          
          handler.reject(DioException(
            requestOptions: options,
            error: 'Security: Invalid JWT Token Format',
            type: DioExceptionType.cancel,
            message: 'Session validation failed. Please log in again.',
          ));
          return;
        }
      }

      final host = options.uri.host.toLowerCase();
      final isTrustedHost =
          host == 'jetlagcrew.com' || host.endsWith('.jetlagcrew.com');
      injector<PosthogAnalytics>().trackEvent('Founded Jwt Token', properties: {
        "token": token.isNotEmpty ? 'yes' : 'no',
        "endpoint": options.path,
        "method": options.method,
        "trusted_host": isTrustedHost,
      });
      if (token.isNotEmpty && isTrustedHost) {
        options.headers['Authorization'] = 'Bearer $token';
      }
    } catch (e) {
      // Only track unexpected exceptions (not missing token cases)
      injector<PosthogAnalytics>()
          .trackEvent('Jwt Token Retrieval Exception', properties: {
        "error": e.toString(),
        "endpoint": options.path,
        "method": options.method,
      });
    }

    handler.next(options);
  }

  @override
  void onError(DioException err, ErrorInterceptorHandler handler) async {
    // Log network errors for debugging (especially useful for emulators)
    injector<PosthogAnalytics>().trackEvent('Network Error', properties: {
      "error_type": err.type.toString(),
      "status_code": err.response?.statusCode.toString() ?? 'null',
      "endpoint": err.requestOptions.path,
      "method": err.requestOptions.method,
      "message": err.message ?? 'Unknown error',
    });

    // Detect TLS / certificate / handshake issues early and provide clearer user-facing message
    final underlying = err.error;
    if (underlying != null) {
      final text = underlying.toString().toLowerCase();
      final isHandshake = text.contains('handshake') ||
          text.contains('certificate') ||
          text.contains('tls') ||
          text.contains('ssl');
      if (isHandshake) {
        handler.reject(DioException(
          requestOptions: err.requestOptions,
          response: err.response,
          type: err.type,
          error: ErrorFactory.fromDioException(err),
          message:
              'Secure connection failed (SSL/TLS). Please retry in a moment. If the issue persists, update the app or contact support.',
        ));
        return;
      }
    }

    // Handle connection errors (common in emulators)
    if (err.type == DioExceptionType.connectionTimeout ||
        err.type == DioExceptionType.receiveTimeout ||
        err.type == DioExceptionType.sendTimeout ||
        err.type == DioExceptionType.connectionError) {
      handler.reject(DioException(
        requestOptions: err.requestOptions,
        response: err.response,
        type: err.type,
        error: ErrorFactory.fromDioException(err),
        message:
            'Network error occurred. Please check your connection and try again.',
      ));
      return;
    }

    // Handle 401 and 403 errors with better error messages
    if (err.response?.statusCode == 401) {
      handler.reject(DioException(
        requestOptions: err.requestOptions,
        response: err.response,
        type: err.type,
        error: ErrorFactory.tokenError(
          message: 'Your session has expired. Please log in again.',
          originalError: err,
        ),
      ));
      return;
    }

    if (err.response?.statusCode == 403) {
      // Skip refresh attempts for auth endpoints to avoid circular calls
      if (err.requestOptions.path.contains('/wp-json/jwt-auth/') ||
          err.requestOptions.headers.containsKey('skip-auth')) {
        handler.reject(DioException(
          requestOptions: err.requestOptions,
          response: err.response,
          type: err.type,
          error: ErrorFactory.fromDioException(err),
        ));
        return;
      }

      final data = err.response?.data;
      final alreadyRetried = err.requestOptions.extra['jwtRetried'] == true;
      final allowUnauthenticated = err.requestOptions.extra['allow_unauthenticated'] == true;
      final isExpired = data is Map &&
          (data['code'] == 'jwt_auth_invalid_token' ||
              (data['message'] is String &&
                  (data['message'] as String).toLowerCase().contains('expired token')));

      // For public endpoints, try without authentication first
      if (isExpired && allowUnauthenticated && !alreadyRetried) {
        try {
          Logger? logger;
          try { logger = injector<Logger>(); } catch (_) { logger = null; }
          logger?.i('Trying public access for endpoint: ${err.requestOptions.path}');
          
          final original = err.requestOptions;
          original.headers.remove('Authorization');
          original.extra['jwtRetried'] = true;
          original.extra.remove('allow_unauthenticated'); // Prevent loops
          
          final retryDio = Dio(BaseOptions(
            baseUrl: original.uri.origin,
            connectTimeout: const Duration(seconds: 10),
            receiveTimeout: const Duration(seconds: 10),
          ));
          final response = await retryDio.request(
            original.path,
            data: original.data,
            queryParameters: original.queryParameters,
            options: Options(
              method: original.method,
              headers: original.headers,
              responseType: original.responseType,
              contentType: original.contentType,
            ),
          );
          handler.resolve(response);
          return;
        } catch (publicErr) {
          // Public access failed, continue to JWT refresh attempt
        }
      }

      // Attempt silent refresh if token explicitly expired and we have not retried yet
      try {
        if (isExpired && !alreadyRetried) {
          Logger? logger;
          try { logger = injector<Logger>(); } catch (_) { logger = null; }
            
          final newToken = await _refreshToken(logger);
          if (newToken != null && newToken.isNotEmpty) {
            // Clone and retry the original request with new token
            final original = err.requestOptions;
            original.headers['Authorization'] = 'Bearer $newToken';
            original.extra['jwtRetried'] = true;
            try {
              final retryDio = Dio(BaseOptions(
                baseUrl: original.uri.origin,
                connectTimeout: const Duration(seconds: 10),
                receiveTimeout: const Duration(seconds: 10),
              ));
              final response = await retryDio.request(
                original.path,
                data: original.data,
                queryParameters: original.queryParameters,
                options: Options(
                  method: original.method,
                  headers: original.headers,
                  responseType: original.responseType,
                  contentType: original.contentType,
                  followRedirects: original.followRedirects,
                  receiveTimeout: original.receiveTimeout,
                  sendTimeout: original.sendTimeout,
                ),
                cancelToken: original.cancelToken,
                onReceiveProgress: original.onReceiveProgress,
                onSendProgress: original.onSendProgress,
              );
              handler.resolve(response);
              return;
            } catch (retryErr) {
              logger?.e('Retry after refresh failed: $retryErr');
              // Fall through to normal rejection below
            }
          } else {
              // Refresh failed, clear token and force re-login; also purge caches and secure storage
              await _jwtLocalService.deleteToken();
              try {
                injector<SecureStorage>().deleteAll();
              } catch (_) {}
              try {
                baseCacheStore.clean();
                eventsCacheStore.clean();
              } catch (_) {}
              injector<PosthogAnalytics>().trackEvent('jwt_cleared_unrecoverable');
              logger?.i('JWT token and caches cleared due to refresh failure');
          }
        }
      } catch (_) {
        // Ignore refresh pipeline exceptions; proceed with normal handling
      }
      handler.reject(DioException(
        requestOptions: err.requestOptions,
        response: err.response,
        type: err.type,
        error: ErrorFactory.fromDioException(err),
      ));
      return;
    }

    // For other errors, let them pass through
    handler.next(err);
  }
}
