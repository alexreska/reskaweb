import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:jetlag_widgets/jetlag_widgets.dart';
import 'package:mobile/core/utils/posthog_analytics.dart';
import 'package:mobile/features/events/presentation/bloc/disco/remote_disco_mec_events_bloc.dart';
import 'package:mobile/features/events/presentation/bloc/events/remote/remote_mec_events_event.dart';
import 'package:mobile/features/events/presentation/bloc/loyalties/remote_loyalties_mec_events_bloc.dart';
import 'package:mobile/features/events/presentation/widgets/disco/horizontal_disco_list.dart';
import 'package:mobile/features/events/presentation/widgets/partners/horizontal_loyalties_list.dart';
import 'package:mobile/features/memberships/domain/entities/membership_levels.dart';
import 'package:mobile/features/memberships/presentation/widgets/membership_only.dart';
import 'package:mobile/features/scaffold/presentation/widgets/home_section.dart';
import 'package:mobile/features/map/presentation/views/map_home_view.dart';
import 'package:mobile/features/map/presentation/bloc/map_markers_cubit.dart';
import 'package:mobile/features/sponsors/presentation/bloc/sponsors/remote/remote_sponsors_bloc.dart';
import 'package:mobile/features/sponsors/presentation/bloc/sponsors/remote/remote_sponsors_event.dart';
import 'package:mobile/features/sponsors/presentation/widgets/horizontal_sponsors_list.dart';
import 'package:mobile/injected_container.dart';
import 'package:mobile/l10n/generated/localizations.dart';

class HomeView extends StatefulWidget {
  const HomeView({super.key});

  @override
  State<HomeView> createState() => _HomeViewState();
}

class _HomeViewState extends State<HomeView> {
  @override
  void initState() {
    super.initState();
    injector<PosthogAnalytics>().trackScreenView('Home View');
  }

  Future<void> _refreshAll() async {
    callback(BuildContext context) {
      BlocProvider.of<RemoteDiscoMecEventsBloc>(context)
          .add(const GetMecShortcodeEvents());

      BlocProvider.of<RemoteLoyaltiesMecEventsBloc>(context)
          .add(const GetMecShortcodeEvents());
      BlocProvider.of<RemoteSponsorsBloc>(context)
          .add(const RefreshRemoteSponsors());
    }

    await requestDuration(() => callback(context));
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final fallbackL10n = lookupAppLocalizations(const Locale('en'));
    final l10n = AppLocalizations.of(context) ?? fallbackL10n;

    return Scaffold(
      extendBody: true,
      backgroundColor: theme.colorScheme.surface,
      body: SafeArea(
        // allow content to extend behind the status bar/notch for the header image
        top: false,
        child: RefreshIndicator(
          onRefresh: _refreshAll,
          child: SingleChildScrollView(
            physics: const AlwaysScrollableScrollPhysics(),
            // Apply an additional +2 font size delta only on the Home screen
            child: Builder(builder: (context) {
              final baseTheme = Theme.of(context);
              return Theme(
                data: baseTheme.copyWith(
                  textTheme: baseTheme.textTheme.apply(fontSizeDelta: 6.0),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    // Top header image with centered Jetlag logo that fills the notch area
                    Builder(builder: (context) {
                      final double topPad = MediaQuery.of(context).padding.top;
                      final double headerHeight = (topPad > 0 ? topPad : 0) + 180.0;
                      return SizedBox(
                        height: headerHeight,
                        width: double.infinity,
                        child: Stack(
                          children: [
                            Positioned.fill(
                              child: Semantics(
                                label: 'JetLag Crew header banner',
                                child: Image.asset(
                                  'assets/header.png',
                                  fit: BoxFit.cover,
                                ),
                              ),
                            ),
                            // Centered logo positioned below the status bar
                            Positioned(
                              top: topPad + 24,
                              left: 0,
                              right: 0,
                              child: Center(
                                child: Semantics(
                                  label: 'JetLag Crew logo',
                                  child: Image.asset(
                                    'assets/brand/white-logo.png',
                                    height: 72,
                                    fit: BoxFit.contain,
                                  ),
                                ),
                              ),
                            ),
                          ],
                        ),
                      );
                    }),
                    const SizedBox(height: 16),
                    // Reordered sections: Upcoming Events -> Map -> Dinners -> Sponsors
                        HomeSection(
                          title: l10n.upcomingEvents, // "UPCOMING EVENTS" → "UPCOMING" red
                          redWordIndices: const [0],
                          bottomSizeHeight: 24,
                          child: const HorizontalDiscoList(),
                        ),
                    HomeSection(
                      title: l10n.exploreEventsOnMap, // "EXPLORE EVENTS ON MAP" → "EXPLORE" and "EVENTS" red
                      redWordIndices: const [0, 1],
                      bottomSizeHeight: 24,
                      child: BlocProvider<MapMarkersCubit>(
                        create: (_) => injector<MapMarkersCubit>(),
                        child: const MapHomeView(),
                      ),
                    ),
                    MembershipOnly(
                      allowedMembershipLevels: [MembershipLevel.jetQueen],
                      child: HomeSection(
                        title: l10n.loyaltyJetQueenDinners, // "YOUR EXCLUSIVE DINNERS" → "YOUR" red
                        redWordIndices: const [0],
                        bottomSizeHeight: 24,
                        child: const HorizontalLoyaltiesList(),
                      ),
                    ),
                    MembershipOnly(
                      allowedMembershipLevels: [
                        MembershipLevel.cabinKing,
                        MembershipLevel.jetQueen,
                      ],
            child: HomeSection(
              title: l10n.ourExclusiveApprovedVenues, // "YOUR CARD BENEFITS" → "YOUR" and "CARD" red
                          redWordIndices: const [0, 1], // "YOUR CARD" in red
                          bottomSizeHeight: 32,
                          child: const HorizontalSponsorsList(),
                        ),
                    ),
                  ],
                ),
              );
            }),
          ),
        ),
      ),
    );
  }
}
