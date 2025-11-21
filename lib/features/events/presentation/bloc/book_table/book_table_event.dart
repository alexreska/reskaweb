abstract class BookTableEvent {
  const BookTableEvent();
}

class BookTableSubmitted extends BookTableEvent {
  final int eventId;
  final String phoneNumber;
  final int numberOfGuests;
  final String? message;

  const BookTableSubmitted({
    required this.eventId,
    required this.phoneNumber,
    required this.numberOfGuests,
    this.message,
  });
}

class BookTableReset extends BookTableEvent {
  const BookTableReset();
}
