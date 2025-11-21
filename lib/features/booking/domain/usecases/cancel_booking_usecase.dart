import '../repositories/bookings_repository.dart';

class CancelBookingUseCase {
  final BookingsRepository repository;

  CancelBookingUseCase(this.repository);

  Future call({required int bookingId}) {
    return repository.cancelBooking(bookingId: bookingId);
  }
}
