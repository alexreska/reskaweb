import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:logger/logger.dart';
import 'package:mobile/core/resources/data_state.dart';
import 'package:mobile/features/account/domain/usecases/get_current_user_use_case.dart';
import 'package:mobile/features/account/presentation/bloc/current_account/current_account_events.dart';
import 'package:mobile/features/account/presentation/bloc/current_account/current_account_states.dart';
import 'package:mobile/injected_container.dart';

class CurrentAccountBloc
    extends Bloc<CurrentAccountEvents, CurrentAccountStates> {
  final GetCurrentUserUseCase _getCurrentUserUseCase; // Updated dependency

  CurrentAccountBloc(
      {required GetCurrentUserUseCase
          getCurrentUserUseCase}) // Updated constructor
      : _getCurrentUserUseCase = getCurrentUserUseCase,
        super(CurrentAccountUnFetched()) {
    on<CurrentAccountUnFetchEvent>((event, emit) async {
      emit(CurrentAccountUnFetched());
    });
    on<CurrentAccountFetchEvent>((event, emit) async {
      emit(CurrentAccountLoading());
      injector<Logger>().i('CurrentAccountBloc: Fetching current user info');
      try {
        // Using the use case
        final result = await _getCurrentUserUseCase.call(event.bearerToken);
        if (result is DataFailed) {
          injector<Logger>().e(
              'CurrentAccountBloc: Failed to fetch current user info: ${result.exception}');
          emit(CurrentAccountError(result.exception.toString()));
          return;
        }
        // result.data is now WpUserResponseEntity
        injector<Logger>().i('CurrentAccountBloc: ${result.data}');
        // Ensure result.data is not null before passing to CurrentAccountFetched
        if (result.data != null) {
          emit(CurrentAccountFetched(result.data!));
        } else {
          // Handle case where data is null, though DataSuccess should imply non-null data
          injector<Logger>().e('CurrentAccountBloc: Fetched data is null');
          emit(CurrentAccountError("Fetched data is null"));
        }
      } catch (e) {
        injector<Logger>()
            .e('CurrentAccountBloc: Error fetching current user info: $e');
        emit(CurrentAccountError(e.toString()));
      }
    });
  }
}
