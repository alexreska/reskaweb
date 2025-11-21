import 'package:dio/dio.dart';

import '../../dto/booking_dto.dart';

class BookingsApiService {
  final Dio dio;

  BookingsApiService(this.dio);

  // Base assoluta per gli endpoint custom Jetlag
  static const String _jetlagBase = 'https://jetlagcrew.com/wp-json/jetlag/v1';

  /// CREATE BOOKING
  Future<BookingCreateResponseDto> createBooking({
    required int eventId,
    required int seats,
    String? note,
  }) async {
    try {
      final response = await dio.post(
        '$_jetlagBase/create-booking',
        data: {
          'event_id': eventId,
          'seats': seats,
          if (note != null && note.isNotEmpty) 'note': note,
        },
      );

      final data = response.data;
      if (data is Map<String, dynamic>) {
        return BookingCreateResponseDto.fromJson(data);
      }

      throw StateError('Invalid create booking response: $data');
    } on DioException catch (e) {
      throw Exception(_extractErrorMessage(e));
    }
  }

  /// GET MY BOOKINGS
  Future<List<BookingDto>> getMyBookings() async {
    try {
      final response = await dio.get('$_jetlagBase/my-bookings');
      final data = response.data;

      // atteso: { success: true, bookings: [ {...}, {...} ] }
      if (data is Map<String, dynamic> && data['bookings'] is List) {
        final list = data['bookings'] as List;

        return list
            .whereType<Map<String, dynamic>>()
            .map(BookingDto.fromJson)
            .toList();
      }

      return <BookingDto>[];
    } on DioException catch (e) {
      throw Exception(_extractErrorMessage(e));
    }
  }

  /// CANCEL BOOKING
  Future<BookingCancelResponseDto> cancelBooking({
    required int bookingId,
  }) async {
    try {
      final response = await dio.post(
        '$_jetlagBase/cancel-booking',
        data: {'booking_id': bookingId},
      );

      final data = response.data;
      if (data is Map<String, dynamic>) {
        return BookingCancelResponseDto.fromJson(data);
      }

      throw StateError('Invalid cancel booking response: $data');
    } on DioException catch (e) {
      throw Exception(_extractErrorMessage(e));
    }
  }

  /// Extract readable error
  String _extractErrorMessage(DioException e) {
    final raw = e.response?.data;

    if (raw is Map) {
      if (raw['error'] is String) return raw['error'];
      if (raw['message'] is String) return raw['message'];
    }

    return e.message ?? 'Unknown error';
  }
}
