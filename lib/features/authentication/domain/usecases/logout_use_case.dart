import 'package:mobile/features/authentication/domain/repositories/authentication_repository.dart';
import 'package:mobile/core/resources/data_state.dart';
import 'package:mobile/configs/errors/errors.dart';

class LogoutUseCase {
  final AuthenticationRepository _authenticationRepository;

  LogoutUseCase(this._authenticationRepository);

  Future<DataState<void>> call() async {
    try {
      await _authenticationRepository.logout();
      return DataSuccess(null);
    } catch (e) {
      // Catch any exceptions and wrap them
      return DataFailed(JetLagException('LogoutUseCase Error: ${e.toString()}',
          originalError: e));
    }
  }
}
