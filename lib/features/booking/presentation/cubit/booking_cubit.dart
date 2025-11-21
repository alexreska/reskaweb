import '../../data/dto/booking_dto.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../domain/mappers/booking_mapper.dart';
import '../../domain/usecases/get_my_bookings_usecase.dart';
import '../../domain/usecases/create_booking_usecase.dart';
import '../../domain/usecases/cancel_booking_usecase.dart';

import 'booking_state.dart';

class BookingCubit extends Cubit<BookingState> {
  final GetMyBookingsUseCase getMyBookingsUseCase;
  final CreateBookingUseCase createBookingUseCase;
  final CancelBookingUseCase cancelBookingUseCase;

  BookingCubit({
    required this.getMyBookingsUseCase,
    required this.createBookingUseCase,
    required this.cancelBookingUseCase,
  }) : super(BookingInitial());

  /// LOAD BOOKINGS
  Future<void> loadBookings() async {
    emit(BookingLoading());
    try {
      final List<BookingDto> dtoList = await getMyBookingsUseCase();
      debugPrint(">>> RAW DTO LIST RUNTIME TYPE: ${dtoList.runtimeType}");
      debugPrint(">>> RAW DTO LIST CONTENT: $dtoList");

      final bookings = dtoList.map(BookingMapper.fromDto).toList();

      debugPrint(">>> ENTITIES RUNTIME TYPE: ${bookings.runtimeType}");
      debugPrint(
        ">>> FIRST ENTITY TYPE: "
        "${bookings.isNotEmpty ? bookings.first.runtimeType : "EMPTY"}",
      );

      if (bookings.isEmpty) {
        emit(BookingEmpty());
      } else {
        emit(BookingLoaded(bookings));
      }
    } catch (e, s) {
      debugPrint(">>> ERROR STACK:");
      debugPrint(s.toString());
      emit(BookingError(e.toString()));
    }
  }

  /// CREATE BOOKING
  Future<void> createBooking({
    required int eventId,
    required int seats,
    String? note,
  }) async {
    emit(BookingLoading());
    try {
      final result = await createBookingUseCase(
        eventId: eventId,
        seats: seats,
        note: note,
      );

      if (!result.success) {
        emit(BookingError('FAILED'));
        return;
      }

      emit(BookingActionSuccess('CREATED'));
      await loadBookings();
    } catch (e) {
      emit(BookingError(e.toString()));
    }
  }

  /// CANCEL BOOKING
  Future<void> cancelBooking(int bookingId) async {
    emit(BookingLoading());
    try {
      final result = await cancelBookingUseCase(bookingId: bookingId);

      if (!result.success) {
        emit(BookingError('FAILED'));
        return;
      }

      emit(BookingActionSuccess('CANCELLED'));
      await loadBookings();
    } catch (e) {
      emit(BookingError(e.toString()));
    }
  }
}
