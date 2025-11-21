import 'package:mobile/core/resources/data_state.dart';
import 'package:mobile/features/authentication/domain/entities/wp_jwt_response_entity.dart';

abstract class AuthenticationRepository {
  Future<DataState<WpJwtSuccessResponseEntity>> authenticate(
    String username,
    String password,
  );
  Future<DataState<WpJwtResponseEntity>> validateToken(String bearerToken);
  Future<void> logout();

  Future<DataState<String>> getBearerToken();
}
