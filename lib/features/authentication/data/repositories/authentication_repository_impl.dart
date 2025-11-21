import 'package:dio/dio.dart';
import 'package:logger/logger.dart';
import 'package:mobile/configs/errors/errors.dart';
import 'package:mobile/core/resources/data_state.dart';
import 'package:mobile/features/authentication/data/source/local/jwt_local_service.dart';
import 'package:mobile/features/authentication/data/source/remote/wp_jwt_api_service.dart';
import 'package:mobile/features/authentication/domain/entities/wp_jwt_response_entity.dart';
import 'package:mobile/features/authentication/domain/repositories/authentication_repository.dart';
import 'package:mobile/injected_container.dart';

class AuthenticationRepositoryImpl implements AuthenticationRepository {
  final WpJwtApiService wpJwtApiService;
  final JwtLocalService jwtLocalService;
  final Logger logger = injector<Logger>();

  AuthenticationRepositoryImpl({
    required this.wpJwtApiService,
    required this.jwtLocalService,
  });

  @override
  Future<DataState<WpJwtSuccessResponseEntity>> authenticate(
    String username,
    String password,
  ) async {
    try {
      final response = await wpJwtApiService.authenticate(
        AuthenticateBody(username: username, password: password),
      );
      logger.i('Authentication response: ${response.response}');
      if (response.response.statusCode != 200) {
        logger.e('Authentication failed: ${response.response.statusCode}');
        // Extract error message from response if available
        String errorMessage = 'Failed to authenticate';
        try {
          if (response.response.data is Map<String, dynamic>) {
            final errorMap = response.response.data as Map<String, dynamic>;
            if (errorMap.containsKey('message')) {
              errorMessage = errorMap['message'];
            } else if (errorMap.containsKey('code')) {
              errorMessage = 'Error code: ${errorMap['code']}';
            }
          }
        } catch (e) {
          logger.e('Error parsing error response: $e');
        }
        return DataFailed(JetLagException(errorMessage));
      }
      // response.data is WpJwtSuccessResponseModel
      logger.i('Token: ${response.data.token}');
      await jwtLocalService.saveToken(response.data.token);
      return DataSuccess(response.data);
    } on DioException catch (e) {
      logger.e('DioException during authentication: $e');
      String errorMessage = 'Network error occurred';

      // Try to extract error message from DioException
      try {
        if (e.response?.data != null &&
            e.response?.data is Map<String, dynamic>) {
          final errorData = e.response!.data as Map<String, dynamic>;
          if (errorData.containsKey('message')) {
            errorMessage = errorData['message'];
          } else if (errorData.containsKey('code')) {
            errorMessage = 'Error code: ${errorData['code']}';
          }
        }
      } catch (parseError) {
        logger.e('Error parsing DioException: $parseError');
      }

      return DataFailed(JetLagException(errorMessage, originalError: e));
    } catch (e) {
      logger.e('Unexpected error during authentication: $e');
      return DataFailed(
          JetLagException('An unexpected error occurred', originalError: e));
    }
  }

  @override
  Future<void> logout() async {
    await jwtLocalService.deleteToken();
    logger.i('Logged out: token deleted');
  }

  @override
  Future<DataState<WpJwtResponseEntity>> validateToken(
    // Return type updated to WpJwtResponseEntity
    String bearerToken,
  ) async {
    try {
      final response = await wpJwtApiService.validateToken(
        'Bearer $bearerToken',
      );
      logger.i('Token validation response: ${response.response.statusCode}');
      if (response.response.statusCode != 200) {
        logger.e('Token validation failed: ${response.response.statusCode}');
        String errorMessage = 'Failed to validate token';
        try {
          if (response.response.data is Map<String, dynamic>) {
            final errorMap = response.response.data as Map<String, dynamic>;
            if (errorMap.containsKey('message')) {
              errorMessage = errorMap['message'];
            } else if (errorMap.containsKey('code')) {
              errorMessage = 'Error code: ${errorMap['code']}';
            }
          }
        } catch (e) {
          logger.e('Error parsing error response: $e');
        }
        return DataFailed(JetLagException(errorMessage));
      }
      // response.data is WpJwtResponseModel
      await jwtLocalService.saveToken(
          bearerToken); // Should this token be from response.data.token? Or is bearerToken the validated one?
      logger.i('Token validated successfully');
      return DataSuccess(response.data); // Use toEntity()
    } on DioException catch (e) {
      logger.e('DioException during token validation: $e');
      String errorMessage = 'Network error occurred';

      // Try to extract error message from DioException
      try {
        if (e.response?.data != null &&
            e.response?.data is Map<String, dynamic>) {
          final errorData = e.response!.data as Map<String, dynamic>;
          if (errorData.containsKey('message')) {
            errorMessage = errorData['message'];
          } else if (errorData.containsKey('code')) {
            errorMessage = 'Error code: ${errorData['code']}';
          }
        }
      } catch (parseError) {
        logger.e('Error parsing DioException: $parseError');
      }

      return DataFailed(JetLagException(errorMessage, originalError: e));
    } catch (e) {
      logger.e('Unexpected error during token validation: $e');
      return DataFailed(
          JetLagException('An unexpected error occurred', originalError: e));
    }
  }

  @override
  Future<DataState<String>> getBearerToken() async {
    try {
      final token = await jwtLocalService.getToken();
      logger.i('Token retrieved successfully');
      return DataSuccess(token);
    } catch (e) {
      logger.e('Error while getting token: $e');
      return DataFailed(JetLagException('Not Authenticated', originalError: e));
    }
  }
}
