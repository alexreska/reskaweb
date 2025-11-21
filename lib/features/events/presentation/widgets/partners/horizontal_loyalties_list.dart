import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_staggered_animations/flutter_staggered_animations.dart';
import 'package:go_router/go_router.dart';
import 'package:jetlag_widgets/jetlag_widgets.dart';
import 'package:mobile/features/events/domain/entities/mec_shortcode_event_entity.dart';
import 'package:mobile/features/events/presentation/bloc/events/remote/remote_mec_events_event.dart';
import 'package:mobile/features/events/presentation/bloc/events/remote/remote_mec_events_state.dart';
import 'package:mobile/features/events/presentation/bloc/loyalties/remote_loyalties_mec_events_bloc.dart';
import 'package:mobile/features/events/presentation/widgets/horizontal_event_card.dart';

class HorizontalLoyaltiesList extends StatefulWidget {
  const HorizontalLoyaltiesList({super.key});

  @override
  State<HorizontalLoyaltiesList> createState() =>
      _HorizontalLoyaltiesListState();
}

class _HorizontalLoyaltiesListState extends State<HorizontalLoyaltiesList> {
  @override
  void initState() {
    super.initState();
    context.read<RemoteLoyaltiesMecEventsBloc>().add(
      const GetMecShortcodeEvents(),
    );
  }

  @override
  Widget build(BuildContext context) {
    return BlocBuilder<RemoteLoyaltiesMecEventsBloc, RemoteMecEventsState>(
      builder: (_, state) {
        // Calculate a more appropriate height
        // Image (180) + Date/Time row (20) + Title (2 lines ≈ 80) + Padding (16) = 296
        final double listHeight = 296.0;

        if (state is RemoteMecEventsSuccess && state.events.isNotEmpty) {
          return SizedBox(
            height: listHeight,
            child: AnimationLimiter(
              child: ListView.builder(
                scrollDirection: Axis.horizontal,
                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                physics: const BouncingScrollPhysics(),
                itemCount: state.events.length,
                itemBuilder: (context, index) {
                  return RepaintBoundary(
                    child: AnimationConfiguration.staggeredList(
                      position: index,
                      duration: const Duration(milliseconds: 375),
                      child: SlideAnimation(
                        horizontalOffset: 50.0,
                        child: FadeInAnimation(
                          child: HorizontalEventCard(
                            event: state.events[index],
                            onTap: (e) => GoRouter.of(context).goNamed(
                              'dinner-details',
                              pathParameters: {'id': e.id.toString()},
                            ),
                          ),
                        ),
                      ),
                    ),
                  );
                },
              ),
            ),
          );
        }

        return HorizontalListView<MECShortCodeEventEntity>(
          height: listHeight,
          items: state is RemoteMecEventsSuccess ? state.events : null,
          isLoading: state is RemoteMecEventsLoading,
          errorMessage: state is RemoteMecEventsFailed
              ? state.exception.message
              : null,
          emptyMessage: 'No events found',
          itemBuilder: (context, event) =>
              HorizontalEventCard(event: event, onTap: (e) => {}),
        );
      },
    );
  }
}
