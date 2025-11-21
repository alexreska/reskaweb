import 'package:flutter/material.dart';
import 'package:google_maps_flutter/google_maps_flutter.dart';
// CommonViewOnMap handles analytics and map launching; no direct imports needed here.
import 'package:mobile/features/sponsors/domain/entities/sponsor_with_featured_entity.dart';
// CommonViewOnMap handles analytics and map launching; no direct imports needed here.
import 'package:mobile/features/map/presentation/widgets/common_view_on_map.dart';

class SponsorViewOnMapButton extends StatelessWidget {
  final SponsorWithFeaturedEntity sponsor;

  /// Height of the preview map. Default 160.
  final double height;

  const SponsorViewOnMapButton({
    super.key,
    required this.sponsor,
    this.height = 160,
  });

  LatLng? _sponsorLatLng() {
    final lat = sponsor.sponsor.customFields.latitude;
    final lng = sponsor.sponsor.customFields.longitude;

    // Consider 0/0 as missing coordinates
    if (lat == 0 || lng == 0) return null;
    return LatLng(lat, lng);
  }

  // Opening maps is delegated to CommonViewOnMap which handles analytics and launching.

  @override
  Widget build(BuildContext context) {
    final latLng = _sponsorLatLng();
    final placeName = sponsor.sponsor.title.rendered;
    final placeAddress = sponsor.sponsor.customFields.address.isNotEmpty
        ? sponsor.sponsor.customFields.address
        : null;

    return CommonViewOnMap(
      latLng: latLng,
      title: placeName,
      snippet: placeAddress,
      analyticsEvent: 'View Sponsor Location',
      analyticsProperties: {
        'sponsor_id': sponsor.sponsor.id,
        'sponsor_name': sponsor.sponsor.title.rendered,
      },
      height: height,
    );
  }
}
