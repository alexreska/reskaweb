import 'package:flutter/foundation.dart';

class BookingDto {
  final int id; // booking_id
  final int eventId; // event_id
  final int seats; // seats
  final String status; // status
  final DateTime eventDate; // start_date
  final String venueName; // event_title
  final String eventImage; // event_image

  BookingDto({
    required this.id,
    required this.eventId,
    required this.seats,
    required this.status,
    required this.eventDate,
    required this.venueName,
    required this.eventImage,
  });

  factory BookingDto.fromJson(Map<String, dynamic> json) {
    debugPrint("🔥 BookingDto.fromJson → $json");

    final rawDate = json['start_date']?.toString() ?? '';
    DateTime parsedDate;

    try {
      parsedDate = DateTime.parse(rawDate);
    } catch (e) {
      debugPrint("⚠️ Invalid date format in start_date: $rawDate");
      parsedDate = DateTime.now();
    }

    return BookingDto(
      id: _toInt(json['booking_id']),
      eventId: _toInt(json['event_id']),
      seats: _toInt(json['seats']),
      status: (json['status'] ?? 'confirmed') as String,
      eventDate: parsedDate,
      venueName: (json['event_title'] ?? '') as String,
      eventImage: (json['event_image'] ?? '') as String,
    );
  }
}

/// ---------------------------------------------------------
/// SAFE INT PARSER
/// ---------------------------------------------------------
int _toInt(dynamic value) {
  if (value is int) return value;
  if (value is String) return int.tryParse(value) ?? 0;
  return 0;
}

/// ---------------------------------------------------------
/// CREATE BOOKING RESPONSE DTO
/// ---------------------------------------------------------
class BookingCreateResponseDto {
  final bool success;
  final int bookingId;
  final int? limit;
  final int? used;
  final int? available;

  BookingCreateResponseDto({
    required this.success,
    required this.bookingId,
    this.limit,
    this.used,
    this.available,
  });

  factory BookingCreateResponseDto.fromJson(Map<String, dynamic> json) {
    return BookingCreateResponseDto(
      success: json['success'] == true,
      bookingId: _toInt(json['booking_id']),
      limit: json['limit'] != null ? _toInt(json['limit']) : null,
      used: json['used'] != null ? _toInt(json['used']) : null,
      available: json['available'] != null ? _toInt(json['available']) : null,
    );
  }
}

/// ---------------------------------------------------------
/// CANCEL BOOKING RESPONSE DTO
/// ---------------------------------------------------------
class BookingCancelResponseDto {
  final bool success;

  BookingCancelResponseDto({required this.success});

  factory BookingCancelResponseDto.fromJson(Map<String, dynamic> json) {
    return BookingCancelResponseDto(success: json['success'] == true);
  }
}
