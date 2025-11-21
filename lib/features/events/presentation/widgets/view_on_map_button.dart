import 'package:flutter/material.dart';
import 'package:google_maps_flutter/google_maps_flutter.dart';
import 'package:mobile/features/events/domain/entities/mec_shortcode_event_entity.dart';
import 'package:mobile/features/map/presentation/widgets/common_view_on_map.dart';
// CommonViewOnMap handles analytics and map launching; no direct imports needed here.

class ViewOnMapButton extends StatelessWidget {
  final MECShortCodeEventEntity event;

  /// Height of the preview map. Default 160.
  final double height;

  const ViewOnMapButton({
    super.key,
    required this.event,
    this.height = 160,
  });

  LatLng? _eventLatLng() {
    if (event.locations.isEmpty) return null;
    final loc = event.locations.entries.first.value;
    final lat = double.tryParse(loc.latitude);
    final lng = double.tryParse(loc.longitude);
    if (lat == null || lng == null) return null;
    return LatLng(lat, lng);
  }


  @override
  Widget build(BuildContext context) {
    final latLng = _eventLatLng();

    final place = event.locations.isNotEmpty ? event.locations.entries.first.value : null;
    final placeName = place?.name ?? event.title;
    final placeAddress = (place != null && place.address.isNotEmpty) ? place.address : null;

    return CommonViewOnMap(
      latLng: latLng,
      title: placeName,
      snippet: placeAddress,
      analyticsEvent: 'View Event Location',
      analyticsProperties: {
        'event_id': event.id,
        'event_title': event.title,
      },
      height: height,
    );
  }
}
