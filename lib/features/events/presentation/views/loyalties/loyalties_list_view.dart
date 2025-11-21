import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_staggered_animations/flutter_staggered_animations.dart';
import 'package:go_router/go_router.dart';
import 'package:intl/intl.dart';
import 'package:jetlag_widgets/jetlag_widgets.dart';
import 'package:http/http.dart' as http;

import 'package:mobile/core/constants/endpoints.dart';
import 'package:mobile/features/events/presentation/bloc/events/remote/remote_mec_events_event.dart';
import 'package:mobile/features/events/presentation/bloc/events/remote/remote_mec_events_state.dart';
import 'package:mobile/features/events/presentation/bloc/loyalties/remote_loyalties_mec_events_bloc.dart';
import 'package:mobile/features/memberships/domain/entities/membership_levels.dart';
import 'package:mobile/features/memberships/presentation/widgets/membership_only.dart';
import 'package:mobile/features/sponsors/presentation/views/sponsors_list_view.dart';
import 'package:mobile/l10n/generated/localizations.dart';

/// NECESSARIO PER IL REFRESH AUTOMATICO
final RouteObserver<PageRoute> routeObserver = RouteObserver<PageRoute>();

class LoyaltiesListView extends StatefulWidget {
  const LoyaltiesListView({super.key});

  @override
  State<LoyaltiesListView> createState() => _LoyaltiesListViewState();
}

class _LoyaltiesListViewState extends State<LoyaltiesListView> with RouteAware {
  /// 📌 Aggiorna gli eventi
  void _refreshEvents() {
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;
      context.read<RemoteLoyaltiesMecEventsBloc>().add(
        const GetMecShortcodeEvents(),
      );
    });
  }

  @override
  void initState() {
    super.initState();
    _refreshEvents(); // refresh automatico quando entri nella pagina
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();

    final route = ModalRoute.of(context);
    if (route is PageRoute) {
      routeObserver.subscribe(this, route);
    }
  }

  @override
  void dispose() {
    final route = ModalRoute.of(context);
    if (route is PageRoute) {
      routeObserver.unsubscribe(this);
    }
    super.dispose();
  }

  /// 🔥 Viene chiamato AUTOMATICAMENTE quando torni su questa pagina
  @override
  void didPopNext() {
    _refreshEvents();
    super.didPopNext();
  }

  /// --------------------------------------------------------
  /// CALL seats availability
  /// --------------------------------------------------------
  Future<int?> fetchSeats(int eventId) async {
    final url = Uri.parse(
      "${jetlagApiUrl}event-full?event_id=$eventId",
    );
    final r = await http.get(url);

    if (r.statusCode == 200) {
      final decoded = jsonDecode(r.body);
      return decoded["available"];
    }
    return null;
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final fallbackL10n = lookupAppLocalizations(const Locale('en'));
    final l10n = AppLocalizations.of(context) ?? fallbackL10n;

    return RefreshIndicator(
      onRefresh: () async {
        _refreshEvents();
      },
      child: MembershipOnly(
        allowedMembershipLevels: [MembershipLevel.jetQueen],
        noMembershipWidget: SponsorsListView(),
        child: Scaffold(
          appBar: AppBar(
            title: Text(
              l10n.loyaltyJetQueenDinners,
              style: theme.textTheme.headlineMedium?.copyWith(
                fontWeight: FontWeight.bold,
                color: theme.colorScheme.onSurface,
              ),
            ),
            elevation: 0,
          ),
          body: BlocBuilder<RemoteLoyaltiesMecEventsBloc, RemoteMecEventsState>(
            builder: (_, state) {
              if (state is RemoteMecEventsLoading) {
                return const Center(child: CircularProgressIndicator());
              }

              if (state is RemoteMecEventsFailed) {
                return Center(
                  child: TextButton(
                    onPressed: () => _refreshEvents(),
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
                                  'dinner-details',
                                  pathParameters: {'id': event.id.toString()},
                                ),
                                child: Row(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    // IMAGE
                                    ClipRRect(
                                      borderRadius: BorderRadius.circular(8),
                                      child: SizedBox(
                                        width: 100,
                                        height: 100,
                                        child: OptimizedNetworkImage(
                                          imageUrl: event.featuredImage.large,
                                          fit: BoxFit.cover,
                                        ),
                                      ),
                                    ),
                                    const SizedBox(width: 8),

                                    // TEXTS
                                    Expanded(
                                      child: Column(
                                        crossAxisAlignment:
                                            CrossAxisAlignment.start,
                                        children: [
                                          // Title
                                          Text(
                                            event.title,
                                            maxLines: 1,
                                            overflow: TextOverflow.ellipsis,
                                            style: theme.textTheme.titleMedium
                                                ?.copyWith(
                                                  fontWeight: FontWeight.w600,
                                                ),
                                          ),

                                          // Date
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
                                                  style: theme
                                                      .textTheme
                                                      .titleSmall
                                                      ?.copyWith(
                                                        color: theme
                                                            .colorScheme
                                                            .primary,
                                                        fontWeight:
                                                            FontWeight.w500,
                                                      ),
                                                ),
                                              ],
                                            ),
                                          ),

                                          const SizedBox(height: 6),

                                          /// SEATS AVAILABLE (LIVE)
                                          FutureBuilder<int?>(
                                            future: fetchSeats(event.id),
                                            builder: (context, snap) {
                                              if (!snap.hasData) {
                                                return Text(
                                                  "Loading seats...",
                                                  style: theme
                                                      .textTheme
                                                      .bodySmall
                                                      ?.copyWith(
                                                        color: Colors.white70,
                                                      ),
                                                );
                                              }

                                              final seats = snap.data ?? 0;

                                              return Text(
                                                "$seats seats available",
                                                style: theme
                                                    .textTheme
                                                    .titleSmall
                                                    ?.copyWith(
                                                      color: Colors.white,
                                                      fontWeight:
                                                          FontWeight.w600,
                                                    ),
                                              );
                                            },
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
      ),
    );
  }
}
