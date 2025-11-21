import 'package:flutter/foundation.dart';
import '../entities/booking.dart';
import '../../data/dto/booking_dto.dart';

class BookingMapper {
  static Booking fromDto(BookingDto dto) {
    debugPrint(
      '>>> USING BookingMapper FROM: domain/mappers/booking_mapper.dart',
    );

    return Booking(
      id: dto.id, // booking_id
      eventId: dto.eventId, // event_id
      seats: dto.seats,
      status: dto.status, // confirmed/pending/etc
      /// 🔥 start_date → già convertito in DateTime nel DTO
      eventDate: dto.eventDate,

      /// 🔥 venueName è "location" del JSON
      venueName: dto.venueName.isEmpty ? "JetQueen Dinner" : dto.venueName,

      /// 🔥 event_image dal DTO
      eventImage: dto.eventImage,
    );
  }
}
