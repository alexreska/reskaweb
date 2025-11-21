import 'package:mobile/core/resources/data_state.dart';
import 'package:mobile/features/account/domain/entities/wp_user_response_entity.dart';
import 'package:mobile/features/account/domain/repositories/wp_user_repository.dart';
import 'package:mobile/configs/errors/errors.dart'; // Import JetLagException

class GetCurrentUserUseCase {
  final WpUserRepository _wpUserRepository;

  GetCurrentUserUseCase(this._wpUserRepository);

  Future<DataState<WpUserResponseEntity>> call(String token) async {
    try {
      // Attempt to get user info from the repository
      final dataState = await _wpUserRepository.getCurrentUserInfo(token);

      // Check if the repository call itself resulted in a DataFailed state
      if (dataState is DataFailed) {
        return dataState; // Propagate DataFailed from repository
      }

      // If it's DataSuccess, return it
      return dataState; // This will be DataSuccess<WpUserResponseEntity>
    } catch (e) {
      // Catch any other exceptions that might occur (e.g., network issues not caught by Dio in repo)
      // and wrap them in a DataFailed state with JetLagException.
      return DataFailed(JetLagException(
          'Errore nel recupero profilo.',
          originalError: e));
    }
  }
}
