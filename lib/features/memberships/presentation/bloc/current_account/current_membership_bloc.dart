
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:logger/logger.dart';
import 'package:mobile/core/resources/data_state.dart';
import 'package:mobile/features/memberships/data/models/pmpro_membership_response_model.dart';
import 'package:mobile/features/memberships/domain/repositories/pmpro_membership_repository.dart';
import 'package:mobile/features/memberships/presentation/bloc/current_account/current_membership_events.dart';
import 'package:mobile/features/memberships/presentation/bloc/current_account/current_membership_states.dart';
import 'package:mobile/injected_container.dart';

class CurrentMembershipBloc extends Bloc<CurrentMembershipEvents, CurrentMembershipStates> {

  final PmproMembershipRepository repository;

  CurrentMembershipBloc({required this.repository}) : super(CurrentMembershipUnFetched()) {
    on<CurrentMembershipUnFetchEvent>((event, emit) async {
      emit(CurrentMembershipUnFetched());
    });
    on<CurrentMembershipFetchEvent>((event, emit) async {
      emit(CurrentMembershipLoading());
      injector<Logger>().i('CurrentMembershipBloc: Fetching current user info');
      try {
        final result = await repository.getCurrentUserMembership(event.bearerToken, event.userId);
        if (result is DataFailed) {
          injector<Logger>().e('CurrentMembershipBloc: Failed to fetch current membership info: ${result.exception}');
          emit(CurrentMembershipError(result.exception.toString()));
          return;
        }
        injector<Logger>().i('CurrentMembershipBloc: ${result.data}');
        emit(CurrentMembershipFetched(result.data as PmproMembershipResponseModel));
      } catch (e) {
        injector<Logger>().e('CurrentMembershipBloc: Error fetching current user info: $e');
        emit(CurrentMembershipError(e.toString()));
      }
    });
  }
}
