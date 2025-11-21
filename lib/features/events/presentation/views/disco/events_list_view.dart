import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_html/flutter_html.dart';
import 'package:flutter_staggered_animations/flutter_staggered_animations.dart';
import 'package:go_router/go_router.dart';
import 'package:intl/intl.dart';
import 'package:jetlag_widgets/jetlag_widgets.dart';
import 'package:mobile/features/events/presentation/bloc/disco/remote_disco_mec_events_bloc.dart';
import 'package:mobile/features/events/presentation/bloc/events/remote/remote_mec_events_event.dart';
import 'package:mobile/features/events/presentation/bloc/events/remote/remote_mec_events_state.dart';
import 'package:mobile/l10n/generated/localizations.dart';

class EventsListView extends StatelessWidget {
  const EventsListView({super.key});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final fallbackL10n = lookupAppLocalizations(const Locale('en'));

    final l10n = AppLocalizations.of(context) ?? fallbackL10n;

    BlocProvider.of<RemoteDiscoMecEventsBloc>(
      context,
    ).add(const GetMecShortcodeEvents());
    return RefreshIndicator(
      onRefresh: () async {
        callback(BuildContext context) {
          BlocProvider.of<RemoteDiscoMecEventsBloc>(
            context,
          ).add(const GetMecShortcodeEvents());
        }

        await requestDuration(() => callback(context));
      },
      child: Scaffold(
        appBar: AppBar(
          title: Text(
            l10n.exclusiveParties,
            style: theme.textTheme.headlineMedium?.copyWith(
              fontWeight: FontWeight.bold,
              color: theme.colorScheme.onSurface,
            ),
          ),
          elevation: 0,
        ),
        body: BlocBuilder<RemoteDiscoMecEventsBloc, RemoteMecEventsState>(
          builder: (_, state) {
            if (state is RemoteMecEventsLoading) {
              return const Center(child: CircularProgressIndicator());
            }

            if (state is RemoteMecEventsFailed) {
              return Center(
                child: TextButton(
                  onPressed: () => context.read<RemoteDiscoMecEventsBloc>().add(
                    const GetMecShortcodeEvents(),
                  ),
                  child: Text(l10n.retry),
                ),
              );
            }

            if (state is RemoteMecEventsSuccess) {
              final events = state.events;
              if (events.isEmpty) {
                return Center(child: Text(l10n.noEvents));
              }

              return AnimationLimiter(
                child: ListView.builder(
                  padding: const EdgeInsets.symmetric(vertical: 8),
                  itemCount: events.length,
                  itemBuilder: (context, index) {
                    final event = events[index];
                    final DateTime eventDate = DateTime.parse(
                      event.start.toString(),
                    );
                    final String formattedDateTime = DateFormat(
                      'EEE, MMM d • h:mm a',
                    ).format(eventDate);
                    return AnimationConfiguration.staggeredList(
                      position: index,
                      duration: const Duration(milliseconds: 375),
                      child: SlideAnimation(
                        verticalOffset: 50.0,
                        child: FadeInAnimation(
                          child: Padding(
                            padding: const EdgeInsets.fromLTRB(16, 8, 16, 16),
                            child: GestureDetector(
                              onTap: () => GoRouter.of(context).goNamed(
                                'event-details',
                                pathParameters: {'id': event.id.toString()},
                              ),
                              child: Row(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  // Large Image
                                  ClipRRect(
                                    borderRadius: BorderRadius.circular(8),
                                    child: SizedBox(
                                      width: 100, // Set the width of the image
                                      height:
                                          100, // Set the height of the image
                                      child: OptimizedNetworkImage(
                                        imageUrl: event.featuredImage.large,
                                        fit: BoxFit.cover,
                                        errorWidget: Container(
                                          color: theme
                                              .colorScheme
                                              .surfaceContainer,
                                          child: Center(
                                            child: Icon(
                                              Icons.broken_image,
                                              color: theme.colorScheme.error,
                                            ),
                                          ),
                                        ),
                                        loadingWidget: Container(
                                          color: theme
                                              .colorScheme
                                              .surfaceContainer,
                                          child: const Center(
                                            child: SizedBox(
                                              width: 24,
                                              height: 24,
                                              child: CircularProgressIndicator(
                                                strokeWidth: 2,
                                              ),
                                            ),
                                          ),
                                        ),
                                        fadeInDuration: const Duration(
                                          milliseconds: 300,
                                        ),
                                      ),
                                    ),
                                  ),
                                  const SizedBox(width: 8),
                                  Expanded(
                                    child: Column(
                                      crossAxisAlignment:
                                          CrossAxisAlignment.start,
                                      children: [
                                        // Title and badge
                                        Row(
                                          crossAxisAlignment:
                                              CrossAxisAlignment.start,
                                          mainAxisAlignment:
                                              MainAxisAlignment.spaceBetween,
                                          children: [
                                            Expanded(
                                              child: Html(
                                                data: event.title,
                                                style: {
                                                  "body": Style(
                                                    margin: Margins.zero,
                                                    padding: HtmlPaddings.zero,
                                                    fontSize: FontSize(22),
                                                    fontWeight: FontWeight.w500,
                                                    maxLines: 1,
                                                    textOverflow:
                                                        TextOverflow.ellipsis,
                                                  ),
                                                },
                                              ),
                                            ),
                                          ],
                                        ),

                                        // Date with calendar icon
                                        Padding(
                                          padding: const EdgeInsets.only(
                                            top: 4.0,
                                          ),
                                          child: Row(
                                            children: [
                                              Icon(
                                                Icons.calendar_today,
                                                color:
                                                    theme.colorScheme.primary,
                                                size: 12,
                                              ),
                                              const SizedBox(width: 4),
                                              Text(
                                                formattedDateTime,
                                                style: TextStyle(
                                                  fontSize: 16,
                                                  color:
                                                      theme.colorScheme.primary,
                                                  fontWeight: FontWeight.w500,
                                                ),
                                              ),
                                            ],
                                          ),
                                        ),
                                      ],
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ),
                        ),
                      ),
                    );
                  },
                ),
              );
            }
            return const SizedBox.shrink();
          },
        ),
      ),
    );
  }
}
