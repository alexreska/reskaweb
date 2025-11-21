import 'package:mobile/core/resources/data_state.dart';
import 'package:mobile/features/authentication/domain/entities/wp_jwt_response_entity.dart';
import 'package:mobile/features/authentication/domain/repositories/authentication_repository.dart';
import 'package:mobile/configs/errors/errors.dart'; // Import JetLagException

class ValidateTokenUseCase {
  final AuthenticationRepository _authenticationRepository;

  ValidateTokenUseCase(this._authenticationRepository);

  Future<DataState<WpJwtResponseEntity>> call({
    required String token,
  }) async {
    try {
      final dataState = await _authenticationRepository.validateToken(token);
      // Propagate DataFailed if repository returned it
      if (dataState is DataFailed) {
        return dataState;
      }
      return dataState; // This will be DataSuccess
    } catch (e) {
      // Catch any other exceptions and wrap them
      return DataFailed(JetLagException(
          'ValidateTokenUseCase Error: ${e.toString()}',
          originalError: e));
    }
  }
}
