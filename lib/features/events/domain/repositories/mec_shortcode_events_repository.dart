import 'package:mobile/core/resources/data_state.dart';
import 'package:mobile/features/events/domain/entities/mec_shortcode_event_entity.dart';

abstract class MecShortcodeEventsRepository {
  Future<DataState<List<MECShortCodeEventEntity>>> getMecShortcodeEvents(int eventCode);
  Future<DataState<List<MECShortCodeEventEntity>>> revalidate(int eventCode);
}
