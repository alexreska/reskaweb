class Booking {
  final int id;
  final int eventId;
  final int seats;
  final String status;
  final DateTime eventDate;
  final String venueName;

  /// 🔥 NEW — image URL dell’evento
  final String eventImage;

  Booking({
    required this.id,
    required this.eventId,
    required this.seats,
    required this.status,
    required this.eventDate,
    required this.venueName,
    required this.eventImage,
  });
}
