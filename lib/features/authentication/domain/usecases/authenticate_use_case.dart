import 'package:mobile/core/resources/data_state.dart';
import 'package:mobile/features/authentication/domain/entities/wp_jwt_response_entity.dart';
import 'package:mobile/features/authentication/domain/repositories/authentication_repository.dart';
import 'package:mobile/configs/errors/errors.dart';

class AuthenticateUseCase {
  final AuthenticationRepository _authenticationRepository;

  AuthenticateUseCase(this._authenticationRepository);

  Future<DataState<WpJwtSuccessResponseEntity>> call({
    required String username,
    required String password,
  }) async {
    try {
      final dataState =
          await _authenticationRepository.authenticate(username, password);
      // Propagate DataFailed if repository returned it
      if (dataState is DataFailed) {
        return dataState;
      }
      return dataState; // This will be DataSuccess
    } catch (e) {
      // Catch any other exceptions and wrap them
      return DataFailed(JetLagException(
          'AuthenticateUseCase Error: ${e.toString()}',
          originalError: e));
    }
  }
}
