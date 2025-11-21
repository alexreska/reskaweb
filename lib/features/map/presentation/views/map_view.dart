import 'package:flutter/material.dart';
import 'package:mobile/features/map/presentation/widgets/map_with_carousel.dart';
import 'package:mobile/features/map/utilities.dart';

class EventsMapView extends StatelessWidget {
  const EventsMapView({super.key});

  @override
  Widget build(BuildContext context) {
    

    return Scaffold(
      extendBody: true,
      extendBodyBehindAppBar: true,
      body: MapWithCarousel(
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
        },
      ),
    );
  }
}
