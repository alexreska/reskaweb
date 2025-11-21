import 'package:mobile/core/resources/data_state.dart';
import 'package:mobile/features/account/domain/entities/wp_user_response_entity.dart';

abstract class WpUserRepository {
  Future<DataState<WpUserResponseEntity>> getCurrentUserInfo(String token);
}
