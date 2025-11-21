import 'package:flutter/material.dart';
import 'package:google_maps_flutter/google_maps_flutter.dart';
import 'package:url_launcher/url_launcher.dart';
import 'package:mobile/core/utils/posthog_analytics.dart';
import 'package:mobile/features/map/presentation/map_style.dart';
import 'package:mobile/injected_container.dart';
import 'package:logger/logger.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/gestures.dart';

/// A small reusable map preview used across the app.
///
/// Provide the target [latLng], [title], optional [snippet], an
/// [analyticsEvent] and [analyticsProperties] for tracking. Optionally
/// provide a custom [markerIcon]. If [latLng] is null the widget shows a
/// tappable placeholder.
class CommonViewOnMap extends StatelessWidget {
  final LatLng? latLng;
  final String title;
  final String? snippet;
  final String analyticsEvent;
  final Map<String, dynamic> analyticsProperties;
  final double height;

  const CommonViewOnMap({
    super.key,
    required this.latLng,
    required this.title,
    this.snippet,
    required this.analyticsEvent,
    this.analyticsProperties = const {},
    this.height = 160,
  });

  void _trackOpen() {
    final Map<String, Object> props = {};
    analyticsProperties.forEach((k, v) {
      if (v != null) props[k] = v as Object;
    });
    injector<PosthogAnalytics>().trackEvent(
      analyticsEvent,
      properties: props.isEmpty ? null : props,
    );
    injector<Logger>().i('Opening location on map: $title');
  }

  Future<void> _openMaps(LatLng latLng) async {
    _trackOpen();

    final lat = latLng.latitude;
    final lng = latLng.longitude;

    // Try to open the Google Maps app via URL scheme (if installed).
    final Uri googleAppUri = Uri.parse('comgooglemaps://?q=$lat,$lng');
    try {
      if (await canLaunchUrl(googleAppUri)) {
        await launchUrl(googleAppUri, mode: LaunchMode.externalApplication);
        return;
      }
    } catch (_) {
      // ignore and fallback to web URL
    }

    // Fallback to Google Maps web URL
    final Uri googleWebUri = Uri.https('www.google.com', '/maps/search/', {
      'api': '1',
      'query': '$lat,$lng',
    });

    if (await canLaunchUrl(googleWebUri)) {
      await launchUrl(googleWebUri, mode: LaunchMode.externalApplication);
      return;
    }

    // Last resort: try a geo: URI (Android map handlers) — still keeps preference for map apps
    final Uri geoUri = Uri.parse('geo:$lat,$lng?q=$lat,$lng($title)');
    if (await canLaunchUrl(geoUri)) {
      await launchUrl(geoUri, mode: LaunchMode.externalApplication);
      return;
    }

    injector<Logger>().w('Could not open Google Maps for $title');
  }

  @override
  Widget build(BuildContext context) {
    if (latLng == null) {
      return LayoutBuilder(
        builder: (context, constraints) {
          final size = constraints.maxWidth.isFinite && constraints.maxWidth > 0
              ? constraints.maxWidth
              : height;

          return SizedBox(
            width: size,
            height: size,
            child: InkWell(
              onTap: () {
                _trackOpen();
                injector<Logger>().w('No valid coordinates for $title');
              },
              child: Container(
                color: Theme.of(context).colorScheme.surfaceContainerHigh,
                child: Center(
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      const Icon(Icons.location_on, size: 20),
                      const SizedBox(width: 8),
                      Text(
                        'No location',
                        style: Theme.of(context).textTheme.bodyMedium,
                      ),
                    ],
                  ),
                ),
              ),
            ),
          );
        },
      );
    }

    final marker = Marker(
      markerId: MarkerId('common-${title.hashCode}'),
      position: latLng!,
      icon: BitmapDescriptor.defaultMarker,
      infoWindow: InfoWindow(
        title: title,
        snippet: snippet ?? 'Tap to open',
        onTap: () => _openMaps(latLng!),
      ),
      onTap: () => _openMaps(latLng!),
    );

    return ClipRRect(
      borderRadius: BorderRadius.circular(12),
      child: LayoutBuilder(
        builder: (context, constraints) {
          final size = constraints.maxWidth.isFinite && constraints.maxWidth > 0
              ? constraints.maxWidth
              : height;

          return Container(
            height: size,
            width: size,
            decoration: BoxDecoration(
              color: Theme.of(context).colorScheme.surface,
              borderRadius: BorderRadius.circular(12),
              border: Border.all(
                color: Theme.of(
                  context,
                ).colorScheme.outline.withValues(alpha: 0.08),
              ),
            ),
            child: SizedBox(
              height: size,
              width: size,
              child: Stack(
                children: [
                  // Map preview
                  GoogleMap(
                    initialCameraPosition: CameraPosition(
                      target: latLng!,
                      zoom: 15,
                    ),
                    markers: {marker},
                    myLocationButtonEnabled: false,
                    compassEnabled: false,
                    liteModeEnabled: false,
                    zoomControlsEnabled: true,
                    zoomGesturesEnabled: true,
                    tiltGesturesEnabled: true,
                    // Ensure embedded maps receive gestures when hosted inside
                    // other gesture-bearing widgets (use Eager to join the
                    // gesture arena immediately and avoid platform-view
                    // recognizer assertion on iOS).
                    gestureRecognizers: <Factory<OneSequenceGestureRecognizer>>{
                      Factory<OneSequenceGestureRecognizer>(
                        () => EagerGestureRecognizer(),
                      ),
                    },
                    style: mapStyleForBrightness(Theme.of(context).brightness),
                    onTap: (_) => _openMaps(latLng!),
                    onMapCreated: (_) {},
                  ),
                  // Open maps button (right-most)
                  Positioned(
                    top: 8,
                    right: 8,
                    child: GestureDetector(
                      onTap: () => _openMaps(latLng!),
                      child: Container(
                        padding: const EdgeInsets.all(8),
                        decoration: BoxDecoration(
                          color: Theme.of(
                            context,
                          ).colorScheme.surface.withValues(alpha: 0.8),
                          shape: BoxShape.circle,
                        ),
                        child: Icon(
                          Icons.open_in_new,
                          size: 16,
                          color: Theme.of(context).colorScheme.onSurface,
                        ),
                      ),
                    ),
                  ),

                
                ],
              ),
            ),
          );
        },
      ),
    );
  }
}
