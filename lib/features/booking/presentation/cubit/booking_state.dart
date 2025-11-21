import '../../domain/entities/booking.dart';

abstract class BookingState {}

class BookingInitial extends BookingState {}

class BookingLoading extends BookingState {}

class BookingLoaded extends BookingState {
  final List<Booking> bookings;

  BookingLoaded(this.bookings);
}

class BookingActionSuccess extends BookingState {
  final String message;

  BookingActionSuccess(this.message);
}

class BookingEmpty extends BookingState {}

class BookingError extends BookingState {
  final String message;

  BookingError(this.message);
}
