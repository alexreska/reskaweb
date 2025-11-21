import 'package:equatable/equatable.dart';

enum MapMarkerType { disco, loyalty, sponsor }

class MapMarkerEntity extends Equatable {
  final String id;
  final double latitude;
  final double longitude;
  final String title;
  final String? snippet;
  final MapMarkerType type;
  final int? sourceId; // eventId or sponsorId
  final String? address; // optional, useful for sponsors

  const MapMarkerEntity({
    required this.id,
    required this.latitude,
    required this.longitude,
    required this.title,
    required this.type,
    this.snippet,
    this.sourceId,
    this.address,
  });

  @override
  List<Object?> get props => [id, latitude, longitude, title, snippet, type];
}
