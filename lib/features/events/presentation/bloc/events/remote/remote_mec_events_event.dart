abstract class RemoteMecEventsEvent {
  const RemoteMecEventsEvent();
}

class GetMecShortcodeEvents extends RemoteMecEventsEvent {
  const GetMecShortcodeEvents();
}

class GetMecShortcodeEventsById extends RemoteMecEventsEvent {
  final int id;

  const GetMecShortcodeEventsById(this.id);
}
