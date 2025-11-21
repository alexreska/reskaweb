import 'package:dio/dio.dart';
import 'package:logger/logger.dart';
import 'package:mobile/configs/errors/errors.dart';
import 'package:mobile/core/resources/data_state.dart';
import 'package:mobile/features/account/data/sources/remote/wp_users_api_service.dart';
import 'package:mobile/features/account/domain/entities/wp_user_response_entity.dart';
import 'package:mobile/features/account/domain/repositories/wp_user_repository.dart';
import 'package:mobile/injected_container.dart';

class WpUserRepositoryImpl implements WpUserRepository {
  final WpUsersApiService wpUsersApiService;
  final Logger logger = injector<Logger>();

  WpUserRepositoryImpl({required this.wpUsersApiService});

  @override
  Future<DataState<WpUserResponseEntity>> getCurrentUserInfo(
    String token,
  ) async {
    logger.i('Fetching current user info');
    try {
      final response = await wpUsersApiService.getMe();
      return DataSuccess(response.data);
    } on DioException catch (e) {
      logger.e('DioException: ${e.toString()}');
      logger.e('Error fetching current user info: ${e.message}');
      return DataFailed(
        JetLagException('Error fetching current user info'),
      );
    }
  }
}
