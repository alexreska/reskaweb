import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_html/flutter_html.dart';
import 'package:go_router/go_router.dart';
import 'package:intl/intl.dart';
import 'package:jetlag_widgets/jetlag_widgets.dart';
import 'package:mobile/core/resources/data_state.dart';
import 'package:mobile/core/utils/posthog_analytics.dart';
import 'package:mobile/features/events/domain/entities/mec_shortcode_event_entity.dart';
import 'package:mobile/features/events/presentation/bloc/disco/remote_disco_mec_events_bloc.dart';
import 'package:mobile/features/events/presentation/bloc/events/remote/remote_mec_events_event.dart';
import 'package:mobile/features/events/presentation/bloc/events/remote/remote_mec_events_state.dart';
import 'package:mobile/features/events/presentation/widgets/disco/book_event_button.dart';
import 'package:mobile/features/events/presentation/widgets/view_on_map_button.dart';
import 'package:mobile/injected_container.dart';
import 'package:mobile/l10n/generated/localizations.dart';

class EventDetailsView extends StatelessWidget {
  const EventDetailsView({super.key, required this.id});
  final String id;

  @override
  Widget build(BuildContext context) {
    injector<PosthogAnalytics>().trackScreenView(
      'Event Details View',
      properties: {'id': id, 'type': 'disco'},
    );
    final fallbackL10n = lookupAppLocalizations(const Locale('en'));

    final l10n = AppLocalizations.of(context) ?? fallbackL10n;

    return RefreshIndicator(
      onRefresh: () async {
        callback(BuildContext context) {
          BlocProvider.of<RemoteDiscoMecEventsBloc>(
            context,
          ).add(const GetMecShortcodeEvents());
        }

        await requestDuration(() => callback(context));
      },
      child:
          BlocSelector<
            RemoteDiscoMecEventsBloc,
            RemoteMecEventsState,
            DataState<MECShortCodeEventEntity?>
          >(
            selector: (state) {
              if (state is RemoteMecEventsFailed) {
                WidgetsBinding.instance.addPostFrameCallback((_) {
                  showError(context, l10n.errorLoadingEventDetails);
                });
              }
              if (state is RemoteMecEventsSuccess) {
                final matching = state.events
                    .where((element) => element.id == int.parse(id))
                    .toList();
                return matching.isNotEmpty
                    ? DataSuccess(matching.first)
                    : DataSuccess(null);
              }
              return DataSuccess(null);
            },
            builder: (context, state) {
              if (state is RemoteMecEventsLoading) {
                return const Scaffold(
                  body: Center(child: CircularProgressIndicator()),
                );
              } else if (state is RemoteMecEventsFailed) {
                return Scaffold(
                  body: Center(child: Text(state.exception!.message)),
                );
              }

              if (state.data != null && state.data is MECShortCodeEventEntity) {
                final event = state.data as MECShortCodeEventEntity;

                return Scaffold(
                  extendBodyBehindAppBar: true,
                  appBar: AppBar(
                    elevation: 0,
                    backgroundColor: Colors.transparent,
                    leading: IconButton(
                      icon: Container(
                        padding: const EdgeInsets.all(8),
                        decoration: BoxDecoration(
                          color: Colors.black.withAlpha(78),
                          shape: BoxShape.circle,
                        ),
                        child: const Icon(
                          Icons.arrow_back,
                          color: Colors.white,
                        ),
                      ),
                      onPressed: () {
                        if (GoRouter.of(context).canPop()) {
                          GoRouter.of(context).pop();
                        } else {
                          GoRouter.of(context).go('/events');
                        }
                      },
                    ),
                  ),
                  body: CustomScrollView(
                    physics: const BouncingScrollPhysics(),
                    slivers: [
                      // Parallax Image header with title overlay
                      SliverPersistentHeader(
                        delegate: ParallaxHeaderDelegate(
                          imageUrl: event.featuredImage.large,
                          heroTag: 'event-image-${event.id}',
                          title: event.title,
                          expandedHeight:
                              MediaQuery.of(context).size.height * 0.45,
                        ),
                        pinned: true,
                      ),
                      // Content
                      SliverToBoxAdapter(
                        child: Container(
                          decoration: BoxDecoration(
                            color: Theme.of(context).colorScheme.surface,
                          ),
                          child: Padding(
                            padding: const EdgeInsets.fromLTRB(24, 20, 24, 24),
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                // Date and time
                                Row(
                                  children: [
                                    Icon(
                                      Icons.calendar_today,
                                      size: 18,
                                      color: Theme.of(
                                        context,
                                      ).colorScheme.primary,
                                    ),
                                    const SizedBox(width: 10),
                                    Text(
                                      DateFormat('EEE, MMM d • h:mm a').format(
                                        DateTime.parse(event.start.toString()),
                                      ),
                                      style: Theme.of(
                                        context,
                                      ).textTheme.bodyLarge,
                                    ),
                                  ],
                                ),
                                const SizedBox(height: 28),
                                Html(
                                  data: event.content,
                                  style: {
                                    "body": Style(
                                      fontSize: FontSize(18),
                                      lineHeight: LineHeight(1.5),
                                      color: Theme.of(
                                        context,
                                      ).colorScheme.onSurface.withAlpha(200),
                                      margin: Margins.zero,
                                      padding: HtmlPaddings.zero,
                                    ),
                                    "a": Style(
                                      color: Theme.of(
                                        context,
                                      ).colorScheme.primary,
                                    ),
                                    "p": Style(
                                      margin: Margins.only(bottom: 12),
                                    ),
                                  },
                                ),
                                const SizedBox(height: 36),

                                // View on map button
                                ViewOnMapButton(event: event),
                                const SizedBox(height: 16),
                                // Booking button
                                SizedBox(
                                  width: double.infinity,
                                  child: BookEventButton(event: event),
                                ),
                                const SizedBox(height: 16),
                              ],
                            ),
                          ),
                        ),
                      ),
                    ],
                  ),
                );
              } else {
                return Scaffold(body: Center(child: Text(l10n.noEvents)));
              }
            },
          ),
    );
  }
}
