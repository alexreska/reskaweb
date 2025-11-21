import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:logger/logger.dart';
import 'package:mobile/core/constants/mec_events_codes.dart';
import 'package:mobile/core/resources/data_state.dart';
import 'package:mobile/features/events/domain/usecases/get_mec_short_code_events_use_case.dart';
import 'package:mobile/features/events/presentation/bloc/events/remote/remote_mec_events_event.dart';
import 'package:mobile/features/events/presentation/bloc/events/remote/remote_mec_events_state.dart';

class RemoteLoyaltiesMecEventsBloc
    extends Bloc<RemoteMecEventsEvent, RemoteMecEventsState> {
  final GetMecShortcodeEventsUseCase getMecShortcodeEvents;

  RemoteLoyaltiesMecEventsBloc({
    required this.getMecShortcodeEvents,
  }) : super(const RemoteMecEventsLoading()) {
    on<GetMecShortcodeEvents>(onGetEvents);
  }

  Future<void> onGetEvents(
      GetMecShortcodeEvents event, Emitter<RemoteMecEventsState> emit) async {
    emit(const RemoteMecEventsLoading());
    final datastate = await getMecShortcodeEvents(loyaltiesEventsCode);
    if (datastate is DataSuccess &&
        datastate.data != null &&
        datastate.data!.isNotEmpty) {
      Logger().i(datastate.data);
      emit(RemoteMecEventsSuccess(datastate.data!));
    }
    if (datastate is DataFailed) {
      emit(RemoteMecEventsFailed(datastate.exception!));
    }
  }
}
