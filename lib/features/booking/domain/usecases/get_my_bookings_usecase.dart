import '../../data/dto/booking_dto.dart';
import '../repositories/bookings_repository.dart';

class GetMyBookingsUseCase {
  final BookingsRepository repository;

  GetMyBookingsUseCase(this.repository);

  Future<List<BookingDto>> call() {
    return repository.getMyBookings();
  }
}
