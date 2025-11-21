import 'package:dio/dio.dart';
import 'package:flutter/widgets.dart';
import 'package:mobile/l10n/generated/localizations.dart';

/// The base exception class for all JetLag application errors
class JetLagException implements Exception {
  final String message;
  final int? statusCode;
  final ErrorType type;
  final dynamic originalError;

  const JetLagException(
    this.message, {
    this.statusCode,
    this.type = ErrorType.unknown,
    this.originalError,
  });

  @override
  String toString() => 'JetLagException: $message (Type: ${type.name}, Code: $statusCode)';
}

/// Represents the type of error that occurred
enum ErrorType {
  // Network related errors
  network,
  connectionTimeout,
  badRequest,
  unauthorized,
  forbidden,
  notFound,
  serverError,
  
  // Authentication errors
  authenticationFailed,
  invalidCredentials,
  tokenExpired,
  
  // User related errors
  userNotFound,
  userProfileError,
  
  // Event related errors
  eventsLoadFailed,
  eventNotFound,
  
  // Membership related errors
  membershipFailed,
  membershipExpired,
  
  // Cache related errors
  cacheError,
  
  // Validation errors
  validationError,
  
  // Unknown or unclassified errors
  unknown,
}

/// Factory for creating appropriate JetLagException instances
class ErrorFactory {
  static BuildContext? _context;

  /// Set the current context for localization
  static void setContext(BuildContext context) {
    _context = context;
  }

  /// Get the localized message based on error type
  static String _getLocalizedMessage(ErrorType type, String defaultMessage, [String? additionalInfo]) {
    if (_context == null) return defaultMessage;
    
    // Fallback to English localization if the current localization is null
    final fallbackL10n = lookupAppLocalizations(const Locale('en'));
    
    final l10n = AppLocalizations.of(_context!) ?? fallbackL10n;
    switch (type) {
      case ErrorType.network:
        return l10n.errorNetwork;
      case ErrorType.connectionTimeout:
        return l10n.errorConnectionTimeout;
      case ErrorType.badRequest:
        return l10n.errorBadRequest;
      case ErrorType.unauthorized:
        return l10n.errorUnauthorized;
      case ErrorType.forbidden:
        return l10n.errorForbidden;
      case ErrorType.notFound:
        return l10n.errorNotFound;
      case ErrorType.serverError:
        return l10n.errorServer;
      case ErrorType.authenticationFailed:
        return l10n.errorAuthenticationFailed;
      case ErrorType.tokenExpired:
        return l10n.errorSessionExpired;
      case ErrorType.userNotFound:
      case ErrorType.userProfileError:
        return l10n.errorUserInfo;
      case ErrorType.eventsLoadFailed:
      case ErrorType.eventNotFound:
        return l10n.errorLoadingEvents;
      case ErrorType.membershipFailed:
      case ErrorType.membershipExpired:
        return l10n.errorMembershipInfo;
      case ErrorType.validationError:
        return l10n.errorInvalidData;
      case ErrorType.unknown:
        if (additionalInfo != null) {
          return l10n.errorUnexpected(additionalInfo);
        }
        return defaultMessage;
      default:
        return defaultMessage;
    }
  }

  /// Create exception from a DioException
  static JetLagException fromDioException(DioException error) {
    switch (error.type) {
      case DioExceptionType.connectionTimeout:
      case DioExceptionType.sendTimeout:
      case DioExceptionType.receiveTimeout:
        return JetLagException(
          _getLocalizedMessage(
            ErrorType.connectionTimeout,
            'Connection timeout. Please check your internet connection.',
          ),
          statusCode: error.response?.statusCode,
          type: ErrorType.connectionTimeout,
          originalError: error,
        );
      
      case DioExceptionType.badCertificate:
      case DioExceptionType.connectionError:
        return JetLagException(
          _getLocalizedMessage(
            ErrorType.network,
            'Network connection error. Please check your internet connection.',
          ),
          statusCode: error.response?.statusCode,
          type: ErrorType.network,
          originalError: error,
        );
      
      case DioExceptionType.badResponse:
        final statusCode = error.response?.statusCode;
        if (statusCode != null) {
          if (statusCode == 400) {
            return JetLagException(
              _getLocalizedMessage(
                ErrorType.badRequest,
                'Bad request. Please check your input.',
              ),
              statusCode: statusCode,
              type: ErrorType.badRequest,
              originalError: error,
            );
          } else if (statusCode == 401) {
            return JetLagException(
              _getLocalizedMessage(
                ErrorType.unauthorized,
                'Unauthorized. Please log in again.',
              ),
              statusCode: statusCode,
              type: ErrorType.unauthorized,
              originalError: error,
            );
          } else if (statusCode == 403) {
            return JetLagException(
              _getLocalizedMessage(
                ErrorType.forbidden,
                'Access denied. You do not have permission to access this resource.',
              ),
              statusCode: statusCode,
              type: ErrorType.forbidden,
              originalError: error,
            );
          } else if (statusCode == 404) {
            return JetLagException(
              _getLocalizedMessage(
                ErrorType.notFound,
                'Resource not found.',
              ),
              statusCode: statusCode,
              type: ErrorType.notFound,
              originalError: error,
            );
          } else if (statusCode >= 500) {
            return JetLagException(
              _getLocalizedMessage(
                ErrorType.serverError,
                'Server error. Please try again later.',
              ),
              statusCode: statusCode,
              type: ErrorType.serverError,
              originalError: error,
            );
          }
        }
        return JetLagException(
          _getLocalizedMessage(
            ErrorType.unknown,
            'Server returned an unexpected response.',
          ),
          statusCode: statusCode,
          type: ErrorType.unknown,
          originalError: error,
        );
      
      case DioExceptionType.cancel:
        return JetLagException(
          _getLocalizedMessage(
            ErrorType.unknown,
            'Request was cancelled.',
          ),
          statusCode: error.response?.statusCode,
          type: ErrorType.unknown,
          originalError: error,
        );
      
      case DioExceptionType.unknown:
      if (error.error is Exception &&
            error.error.toString().contains('SocketException')) {
          return JetLagException(
            _getLocalizedMessage(
              ErrorType.network,
              'Network connection error. Please check your internet connection.',
            ),
            statusCode: error.response?.statusCode,
            type: ErrorType.network,
            originalError: error,
          );
        }
        return JetLagException(
          _getLocalizedMessage(
            ErrorType.unknown,
            'Si è verificato un errore imprevisto. Riprova più tardi.',
          ),
          statusCode: error.response?.statusCode,
          type: ErrorType.unknown,
          originalError: error,
        );
    }
  }

  /// Create Authentication related exceptions
  static JetLagException authenticationError({String? message, dynamic originalError}) {
    return JetLagException(
      message ?? _getLocalizedMessage(
        ErrorType.authenticationFailed,
        'Authentication failed. Please check your credentials.',
      ),
      type: ErrorType.authenticationFailed,
      originalError: originalError,
    );
  }
  
  /// Create Token related exceptions
  static JetLagException tokenError({String? message, dynamic originalError}) {
    return JetLagException(
      message ?? _getLocalizedMessage(
        ErrorType.tokenExpired,
        'Your session has expired. Please log in again.',
      ),
      type: ErrorType.tokenExpired,
      originalError: originalError,
    );
  }

  /// Create User related exceptions
  static JetLagException userError({String? message, dynamic originalError}) {
    return JetLagException(
      message ?? _getLocalizedMessage(
        ErrorType.userProfileError,
        'Error fetching user information',
      ),
      type: ErrorType.userProfileError,
      originalError: originalError,
    );
  }

  /// Create Events related exceptions
  static JetLagException eventsError({String? message, dynamic originalError}) {
    return JetLagException(
      message ?? _getLocalizedMessage(
        ErrorType.eventsLoadFailed,
        'Error loading events',
      ),
      type: ErrorType.eventsLoadFailed,
      originalError: originalError,
    );
  }

  /// Create Membership related exceptions
  static JetLagException membershipError({String? message, dynamic originalError}) {
    return JetLagException(
      message ?? _getLocalizedMessage(
        ErrorType.membershipFailed,
        'Error fetching membership information',
      ),
      type: ErrorType.membershipFailed,
      originalError: originalError,
    );
  }

  /// Create Validation related exceptions
  static JetLagException validationError({String? message, dynamic originalError}) {
    return JetLagException(
      message ?? _getLocalizedMessage(
        ErrorType.validationError,
        'Invalid input data',
      ),
      type: ErrorType.validationError,
      originalError: originalError,
    );
  }
}

/// Extension to handle errors in a more semantic way
extension ErrorHandling on Exception {
  /// Convert any exception to a JetLagException
  JetLagException toJetLagException() {
    if (this is JetLagException) {
      return this as JetLagException;
    } else if (this is DioException) {
      return ErrorFactory.fromDioException(this as DioException);
    } else {
      return JetLagException(
        'Si è verificato un errore imprevisto. Riprova più tardi.',
        type: ErrorType.unknown,
        originalError: this,
      );
    }
  }
}