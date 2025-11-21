import 'package:mobile/configs/errors/errors.dart';
import 'package:mobile/features/events/domain/entities/mec_shortcode_event_entity.dart';

abstract class RemoteMecEventsState {
  const RemoteMecEventsState();
}

class RemoteMecEventsLoading extends RemoteMecEventsState {
  const RemoteMecEventsLoading();
}

class RemoteMecEventsSuccess extends RemoteMecEventsState {
  final List<MECShortCodeEventEntity> events;
  const RemoteMecEventsSuccess(this.events);
}

class RemoteMecEventsFailed extends RemoteMecEventsState {
  final JetLagException exception;
  const RemoteMecEventsFailed(
    this.exception,
  );
}
