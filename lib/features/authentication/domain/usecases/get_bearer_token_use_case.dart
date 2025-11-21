import 'package:mobile/core/resources/data_state.dart';
import 'package:mobile/features/authentication/domain/repositories/authentication_repository.dart';
import 'package:mobile/configs/errors/errors.dart';

class GetBearerTokenUseCase {
  final AuthenticationRepository _authenticationRepository;

  GetBearerTokenUseCase(this._authenticationRepository);

  Future<DataState<String>> call() async {
    try {
      final dataState = await _authenticationRepository.getBearerToken();
      // Propagate DataFailed if repository returned it
      if (dataState is DataFailed) {
        return dataState;
      }
      return dataState; // This will be DataSuccess
    } catch (e) {
      // Catch any other exceptions and wrap them
      return DataFailed(JetLagException(
          'GetBearerTokenUseCase Error: ${e.toString()}',
          originalError: e));
    }
  }
}
