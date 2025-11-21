import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_html/flutter_html.dart';
import 'package:go_router/go_router.dart';
import 'package:http/http.dart' as http;
import 'package:intl/intl.dart';
import 'package:jetlag_widgets/jetlag_widgets.dart';
import 'package:mobile/core/constants/endpoints.dart';
import 'package:mobile/core/resources/data_state.dart';
import 'package:mobile/core/utils/posthog_analytics.dart';
import 'package:mobile/features/booking/presentation/cubit/booking_cubit.dart';
import 'package:mobile/features/booking/presentation/cubit/booking_state.dart';
import 'package:mobile/features/events/domain/entities/mec_shortcode_event_entity.dart';
import 'package:mobile/features/events/presentation/bloc/events/remote/remote_mec_events_event.dart';
import 'package:mobile/features/events/presentation/bloc/events/remote/remote_mec_events_state.dart';
import 'package:mobile/features/events/presentation/bloc/loyalties/remote_loyalties_mec_events_bloc.dart';
import 'package:mobile/features/events/presentation/widgets/view_on_map_button.dart';
import 'package:mobile/features/memberships/domain/entities/membership_levels.dart';
import 'package:mobile/features/memberships/presentation/widgets/membership_only.dart';
import 'package:mobile/injected_container.dart';
import 'package:mobile/core/widgets/gradient_button.dart';
import 'package:url_launcher/url_launcher.dart';

class LoyaltiesDetailsView extends StatefulWidget {
  const LoyaltiesDetailsView({super.key, required this.id});
  final String id;

  @override
  State<LoyaltiesDetailsView> createState() => _LoyaltiesDetailsViewState();
}

class _LoyaltiesDetailsViewState extends State<LoyaltiesDetailsView> {
  late final BookingCubit _bookingCubit;

  int _availabilityReloadKey = 0;

  @override
  void initState() {
    super.initState();
    _bookingCubit = injector<BookingCubit>();
    _bookingCubit.loadBookings();

    injector<PosthogAnalytics>().trackScreenView(
      'Event Details View',
      properties: {'id': widget.id, 'type': 'loyalty'},
    );
  }

  @override
  void dispose() {
    _bookingCubit.close();
    super.dispose();
  }

  Future<Map<String, dynamic>?> fetchEventFull(int eventId) async {
    final url = Uri.parse(
      '${jetlagApiUrl}event-full?event_id=$eventId',
    );

    final response = await http.get(url);
    if (response.statusCode == 200) {
      return jsonDecode(response.body) as Map<String, dynamic>;
    }
    return null;
  }

  @override
  Widget build(BuildContext context) {
    return MembershipOnly(
      allowedMembershipLevels: [MembershipLevel.jetQueen],
      noMembershipWidget: _noMembership(context),
      child: RefreshIndicator(
        onRefresh: () async {
          context.read<RemoteLoyaltiesMecEventsBloc>().add(
            const GetMecShortcodeEvents(),
          );
          await _bookingCubit.loadBookings();
          await Future.delayed(const Duration(milliseconds: 400));
        },
        child:
            BlocSelector<
              RemoteLoyaltiesMecEventsBloc,
              RemoteMecEventsState,
              DataState<MECShortCodeEventEntity?>
            >(
              selector: (state) {
                if (state is RemoteMecEventsSuccess) {
                  final matching = state.events
                      .where((e) => e.id == int.parse(widget.id))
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

                if (state.data == null) {
                  return const Scaffold(
                    body: Center(child: Text('No events found')),
                  );
                }

                final event = state.data!;

                return Scaffold(
                  extendBodyBehindAppBar: true,
                  appBar: _appBar(context),
                  body: CustomScrollView(
                    physics: const BouncingScrollPhysics(),
                    slivers: [
                      _header(event, context),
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
                                _date(event, context),
                                const SizedBox(height: 28),
                                _htmlContent(event, context),
                                const SizedBox(height: 36),

                                BlocConsumer<BookingCubit, BookingState>(
                                  bloc: _bookingCubit,
                                  listener: (context, bState) {
                                    if (bState is BookingActionSuccess) {
                                      ScaffoldMessenger.of(
                                        context,
                                      ).showSnackBar(
                                        const SnackBar(
                                          backgroundColor: Colors.green,
                                          content: Text(
                                            'Booking successful. See you onboard!',
                                            style: TextStyle(
                                              color: Colors.white,
                                              fontWeight: FontWeight.w600,
                                            ),
                                          ),
                                        ),
                                      );

                                      showDialog(
                                        context: context,
                                        builder: (ctx) => AlertDialog(
                                          shape: RoundedRectangleBorder(
                                            borderRadius: BorderRadius.circular(
                                              16,
                                            ),
                                          ),
                                          title: const Text(
                                            'Booking confirmed',
                                          ),
                                          content: Text(
                                            'Your seat for "${event.title}" is confirmed.',
                                          ),
                                          actions: [
                                            TextButton(
                                              onPressed: () =>
                                                  Navigator.of(ctx).pop(),
                                              child: const Text("OK"),
                                            ),
                                          ],
                                        ),
                                      );

                                      setState(() {
                                        _availabilityReloadKey++;
                                      });
                                    }

                                    if (bState is BookingError) {
                                      ScaffoldMessenger.of(
                                        context,
                                      ).showSnackBar(
                                        SnackBar(
                                          backgroundColor: Colors.red,
                                          content: Text(bState.message),
                                        ),
                                      );
                                    }
                                  },
                                  builder: (context, bState) {
                                    final isLoading = bState is BookingLoading;

                                    bool alreadyBooked = false;
                                    if (bState is BookingLoaded) {
                                      alreadyBooked = bState.bookings.any(
                                        (b) => b.eventId == event.id,
                                      );
                                    }

                                    return Column(
                                      crossAxisAlignment:
                                          CrossAxisAlignment.start,
                                      children: [
                                        if (isLoading)
                                          const Padding(
                                            padding: EdgeInsets.only(
                                              bottom: 10,
                                            ),
                                            child: LinearProgressIndicator(
                                              minHeight: 3,
                                              backgroundColor: Colors.white,
                                              valueColor:
                                                  AlwaysStoppedAnimation<Color>(
                                                    Color(0xFFD30000),
                                                  ),
                                            ),
                                          ),

                                        FutureBuilder<Map<String, dynamic>?>(
                                          key: ValueKey(
                                            "availability_${event.id}_$_availabilityReloadKey",
                                          ),
                                          future: fetchEventFull(event.id),
                                          builder: (context, snap) {
                                            if (snap.connectionState ==
                                                    ConnectionState.waiting &&
                                                !snap.hasData) {
                                              return const Padding(
                                                padding: EdgeInsets.all(20),
                                                child: Center(
                                                  child:
                                                      CircularProgressIndicator(
                                                        color: Color(
                                                          0xFFD30000,
                                                        ),
                                                      ),
                                                ),
                                              );
                                            }

                                            if (!snap.hasData) {
                                              return const Text(
                                                "Seats information is temporarily unavailable.",
                                              );
                                            }

                                            final data = snap.data!;
                                            final available =
                                                data["available"] as int?;
                                            final unlimited =
                                                data["unlimited"] == true;

                                            final hasSeats =
                                                unlimited ||
                                                (available != null &&
                                                    available > 0);

                                            final canBook =
                                                hasSeats && !alreadyBooked;

                                            return Column(
                                              crossAxisAlignment:
                                                  CrossAxisAlignment.start,
                                              children: [
                                                Container(
                                                  width: double.infinity,
                                                  padding: const EdgeInsets.all(
                                                    20,
                                                  ),
                                                  decoration: BoxDecoration(
                                                    color: Colors.black
                                                        .withValues(alpha: 0.15),
                                                    borderRadius:
                                                        BorderRadius.circular(
                                                          16,
                                                        ),
                                                  ),
                                                  child: Column(
                                                    crossAxisAlignment:
                                                        CrossAxisAlignment
                                                            .start,
                                                    children: [
                                                      Text(
                                                        "Limited Spot Available",
                                                        style: Theme.of(context)
                                                            .textTheme
                                                            .titleMedium
                                                            ?.copyWith(
                                                              color:
                                                                  Colors.white,
                                                              fontSize: 20,
                                                              fontWeight:
                                                                  FontWeight
                                                                      .w600,
                                                            ),
                                                      ),
                                                      const SizedBox(height: 8),
                                                      Text(
                                                        unlimited
                                                            ? "Unlimited"
                                                            : "$available seats left",
                                                        style: const TextStyle(
                                                          color: Color(
                                                            0xFFD30000,
                                                          ),
                                                          fontSize: 22,
                                                          fontWeight:
                                                              FontWeight.bold,
                                                        ),
                                                      ),
                                                    ],
                                                  ),
                                                ),

                                                const SizedBox(height: 22),

                                                if (!alreadyBooked)
                                                  JetlagButton(
                                                    expanded: true,
                                                    label: !hasSeats
                                                        ? "Sold Out"
                                                        : isLoading
                                                        ? "Booking..."
                                                        : "Book Now",
                                                    textStyle: Theme.of(context)
                                                        .textTheme
                                                        .titleSmall
                                                        ?.copyWith(
                                                          fontSize: 20,
                                                        ),
                                                    onPressed:
                                                        !canBook || isLoading
                                                        ? null
                                                        : () {
                                                            _bookingCubit
                                                                .createBooking(
                                                                  eventId:
                                                                      event.id,
                                                                  seats: 1,
                                                                );
                                                          },
                                                  ),

                                                if (alreadyBooked)
                                                  Padding(
                                                    padding:
                                                        const EdgeInsets.only(
                                                          top: 14,
                                                        ),
                                                    child: Column(
                                                      crossAxisAlignment:
                                                          CrossAxisAlignment
                                                              .start,
                                                      children: [
                                                        Text(
                                                          'You are already booked for this event.',
                                                          style: Theme.of(context)
                                                              .textTheme
                                                              .titleMedium
                                                              ?.copyWith(
                                                                color: Colors
                                                                    .white,
                                                                fontSize: 18,
                                                                fontWeight:
                                                                    FontWeight
                                                                        .w600,
                                                              ),
                                                        ),
                                                        const SizedBox(
                                                          height: 6,
                                                        ),
                                                        GestureDetector(
                                                          onTap: () {
                                                            GoRouter.of(
                                                              context,
                                                            ).go('/profile');
                                                          },
                                                          child: Text(
                                                            'Check "My Account" for details.',
                                                            style: Theme.of(context)
                                                                .textTheme
                                                                .titleSmall
                                                                ?.copyWith(
                                                                  color: Colors
                                                                      .white,
                                                                  decoration:
                                                                      TextDecoration
                                                                          .underline,
                                                                  decorationColor:
                                                                      Colors
                                                                          .white,
                                                                  fontSize: 16,
                                                                ),
                                                          ),
                                                        ),
                                                      ],
                                                    ),
                                                  ),
                                              ],
                                            );
                                          },
                                        ),
                                      ],
                                    );
                                  },
                                ),

                                const SizedBox(height: 16),
                                ViewOnMapButton(event: event),
                                const SizedBox(height: 16),
                                _whatsapp(event, context),
                                const SizedBox(height: 16),
                              ],
                            ),
                          ),
                        ),
                      ),
                    ],
                  ),
                );
              },
            ),
      ),
    );
  }

  Widget _noMembership(BuildContext context) => Center(
    child: Column(
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        Text(
          'This event is only available for Jetlag Loyalty members.',
          style: Theme.of(context).textTheme.bodyLarge,
        ),
        const SizedBox(height: 16),
        JetlagButton(
          expanded: false,
          onPressed: () => GoRouter.of(context).go('/sponsors'),
          label: 'Our Partners',
        ),
      ],
    ),
  );

  PreferredSizeWidget _appBar(BuildContext context) => AppBar(
    elevation: 0,
    backgroundColor: Colors.transparent,
    leading: IconButton(
      icon: Container(
        padding: const EdgeInsets.all(8),
        decoration: BoxDecoration(
          color: Colors.black.withAlpha(78),
          shape: BoxShape.circle,
        ),
        child: const Icon(Icons.arrow_back, color: Colors.white),
      ),
      onPressed: () {
        if (GoRouter.of(context).canPop()) {
          GoRouter.of(context).pop();
        } else {
          GoRouter.of(context).go('/events');
        }
      },
    ),
  );

  SliverPersistentHeader _header(
    MECShortCodeEventEntity event,
    BuildContext context,
  ) => SliverPersistentHeader(
    delegate: ParallaxHeaderDelegate(
      imageUrl: event.featuredImage.large,
      heroTag: 'partner-image-${event.id}',
      title: event.title,
      expandedHeight: MediaQuery.of(context).size.height * 0.45,
    ),
    pinned: true,
  );

  Widget _date(MECShortCodeEventEntity event, BuildContext context) => Row(
    children: [
      Icon(
        Icons.calendar_today,
        size: 18,
        color: Theme.of(context).colorScheme.primary,
      ),
      const SizedBox(width: 10),
      Text(
        DateFormat(
          'EEE, MMM d • h:mm a',
        ).format(DateTime.parse(event.start.toString())),
        style: Theme.of(context).textTheme.titleSmall,
      ),
    ],
  );

  Widget _htmlContent(MECShortCodeEventEntity event, BuildContext context) =>
      Html(
        data: event.content,
        style: {
          'body': Style(
            fontSize: FontSize(18),
            lineHeight: LineHeight(1.5),
            color: Theme.of(context).colorScheme.onSurface.withAlpha(200),
            margin: Margins.zero,
            padding: HtmlPaddings.zero,
          ),
        },
      );

  Widget _whatsapp(
    MECShortCodeEventEntity event,
    BuildContext context,
  ) => SizedBox(
    width: double.infinity,
    child: GradientButton.whatsapp(
      onPressed: () {
        launchUrl(
          Uri.https('api.whatsapp.com', '/send', {
            'phone': '971585698021',
            'text':
                'I would like to book for ${event.title} on ${DateFormat('EEE, MMM d • h:mm a').format(DateTime.parse(event.start.toString()))}',
          }),
          mode: LaunchMode.externalApplication,
        );
      },
      child: Row(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          const Icon(Icons.chat, color: Colors.white),
          const SizedBox(width: 8),
          Text(
            'Contact us on WhatsApp',
            style: Theme.of(context).textTheme.titleSmall,
          ),
        ],
      ),
    ),
  );
}
