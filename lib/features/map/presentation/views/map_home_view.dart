import 'package:flutter/material.dart';
import 'package:mobile/features/map/presentation/widgets/map_with_carousel.dart';
import 'package:mobile/features/map/utilities.dart';

/// A larger, home-friendly map preview that displays upcoming event markers.
/// Designed to be embedded inside a scrollable Home page section.
class MapHomeView extends StatefulWidget {
  const MapHomeView({super.key});

  @override
  State<MapHomeView> createState() => _MapHomeViewState();
}

class _MapHomeViewState extends State<MapHomeView> {
  @override
  Widget build(BuildContext context) {
    final h = MediaQuery.of(context).size.height;
    final value = (h * 0.42).clamp(280.0, 440.0);
    return ClipRRect(
      borderRadius: BorderRadius.circular(16),
      child: MapWithCarousel(height: value, 
        onCardTap: (m) {
          if (m.sourceId != null) {
            if (m.id.contains('disco-')) {
              safePush('event-details', '/events/:id', {'id': m.sourceId.toString()}, context);
            } else if (m.id.contains('dinner-')) {
              safePush('dinner-details', '/dinners/:id', {'id': m.sourceId.toString()}, context);
            } else if (m.id.contains('sponsor-')) {
              safePush('sponsor-details', '/sponsors/:id', {'id': m.sourceId.toString()}, context);
            }
          }
        },),
    );
  }
}
