import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:logger/logger.dart';
import 'package:mobile/configs/errors/errors.dart';
import 'package:mobile/core/constants/mec_events_codes.dart';
import 'package:mobile/core/resources/data_state.dart';
import 'package:mobile/features/events/domain/usecases/get_mec_short_code_events_use_case.dart';
import 'package:mobile/features/events/presentation/bloc/events/remote/remote_mec_events_event.dart';
import 'package:mobile/features/events/presentation/bloc/events/remote/remote_mec_events_state.dart';

class RemoteDiscoMecEventsBloc
    extends Bloc<RemoteMecEventsEvent, RemoteMecEventsState> {
  final GetMecShortcodeEventsUseCase getMecShortcodeEvents;

  RemoteDiscoMecEventsBloc({
    required this.getMecShortcodeEvents,
  }) : super(const RemoteMecEventsLoading()) {
    on<GetMecShortcodeEvents>(onGetEvents);
  }

  Future<void> onGetEvents(
      GetMecShortcodeEvents event, Emitter<RemoteMecEventsState> emit) async {
    emit(const RemoteMecEventsLoading());
    final datastate = await getMecShortcodeEvents(discoEventsCode);
    if (datastate is DataSuccess &&
        datastate.data != null &&
        datastate.data!.isNotEmpty) {
      Logger().i(datastate.data);
      emit(RemoteMecEventsSuccess(datastate.data!));
    }
    if (datastate is DataFailed) {
      emit(
        RemoteMecEventsFailed(
          JetLagException(
            'Error occurred while fetching events',
          ),
        ),
      );
    }
  }
}
