import 'package:mobile/core/resources/data_state.dart';
import 'package:mobile/core/usecase/use_case.dart';
import 'package:mobile/features/events/data/repositories/mec_shortcode_events_repository_impl.dart';
import 'package:mobile/features/events/domain/entities/mec_shortcode_event_entity.dart';

class GetMecShortcodeEventsUseCase
    implements UseCase<DataState<List<MECShortCodeEventEntity>>, int> {
  final MecShortcodeEventsRepositoryImpl _eventsRepository;

  GetMecShortcodeEventsUseCase(this._eventsRepository);

  @override
  Future<DataState<List<MECShortCodeEventEntity>>> call(int eventCode) {
    return _eventsRepository.getMecShortcodeEvents(eventCode);
  }
}
