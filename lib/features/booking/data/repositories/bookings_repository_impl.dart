import '../dto/booking_dto.dart';
import '../sources/remote/bookings_api_service.dart';
import '../../domain/repositories/bookings_repository.dart';

class BookingsRepositoryImpl implements BookingsRepository {
  final BookingsApiService api;

  BookingsRepositoryImpl(this.api);

  @override
  Future<BookingCreateResponseDto> createBooking({
    required int eventId,
    required int seats,
    String? note,
  }) async {
    return api.createBooking(eventId: eventId, seats: seats, note: note);
  }

  @override
  Future<List<BookingDto>> getMyBookings() async {
    return api.getMyBookings();
  }

  @override
  Future<BookingCancelResponseDto> cancelBooking({
    required int bookingId,
  }) async {
    return api.cancelBooking(bookingId: bookingId);
  }
}
