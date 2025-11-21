import '../repositories/bookings_repository.dart';

class CreateBookingUseCase {
  final BookingsRepository repository;

  CreateBookingUseCase(this.repository);

  Future call({required int eventId, required int seats, String? note}) {
    return repository.createBooking(eventId: eventId, seats: seats, note: note);
  }
}
