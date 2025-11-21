import '../../data/dto/booking_dto.dart';

abstract class BookingsRepository {
  Future<BookingCreateResponseDto> createBooking({
    required int eventId,
    required int seats,
    String? note,
  });

  Future<List<BookingDto>> getMyBookings();

  Future<BookingCancelResponseDto> cancelBooking({required int bookingId});
}
