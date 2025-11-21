import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:jetlag_widgets/jetlag_widgets.dart';
import 'package:logger/logger.dart';
import 'package:jetlag_widgets/_/utils/double_tap_to_exit.dart';

import 'package:mobile/features/authentication/presentation/views/forgot_password_view.dart';
import 'package:mobile/features/authentication/presentation/views/sign_in_view.dart';

import 'package:mobile/features/account/presentation/views/profile_view.dart';

import 'package:mobile/features/events/presentation/views/disco/event_details_view.dart';
import 'package:mobile/features/events/presentation/views/disco/events_list_view.dart';
import 'package:mobile/features/map/presentation/views/map_view.dart';
import 'package:mobile/features/events/presentation/views/loyalties/loyalties_details_view.dart';
import 'package:mobile/features/events/presentation/views/loyalties/loyalties_list_view.dart';

import 'package:mobile/features/memberships/presentation/bloc/current_account/current_membership_bloc.dart';
import 'package:mobile/features/memberships/presentation/bloc/current_account/current_membership_states.dart';
import 'package:mobile/features/memberships/domain/entities/membership_levels.dart';
import 'package:mobile/features/memberships/presentation/widgets/membership_scaffold.dart';

import 'package:mobile/features/scaffold/presentation/views/home_view.dart';
import 'package:mobile/features/sponsors/presentation/views/sponsor_details_view.dart';
import 'package:mobile/features/sponsors/presentation/views/sponsors_list_view.dart';

import 'package:mobile/features/booking/presentation/views/my_bookings_view.dart';

// ⭐ NEW SCANNERS
import 'package:mobile/features/memberships/presentation/views/scan_membership_view.dart';
import 'package:mobile/features/booking/presentation/views/scan_ticket_view.dart';

import 'package:mobile/injected_container.dart';
import 'package:mobile/l10n/generated/localizations.dart';

class DTTEImpl extends StatelessWidget {
  final Widget child;
  const DTTEImpl({super.key, required this.child});

  @override
  Widget build(BuildContext context) {
    return DoubleTapToExit(
      onSingleTap: () {
        injector<Logger>().d('Single tap detected');
        showSnackBar(
          context,
          AppLocalizations.of(context)!.pressBackToExit,
          style: SnackBarStyle.info,
        );
      },
      onDoubleTap: () {
        injector<Logger>().d('Double tap detected');
        SystemChannels.platform.invokeMethod('SystemNavigator.pop');
      },
      child: child,
    );
  }
}

List<RouteBase> routes(BuildContext context) {
  final membershipState = BlocProvider.of<CurrentMembershipBloc>(context).state;
  MembershipLevel currentLevel = MembershipLevel.unAuthenticated;

  if (membershipState is CurrentMembershipFetched) {
    currentLevel = getMembershipLevelFromId(membershipState.data);
  }

  final allowedPerDestination = <int, List<MembershipLevel>>{
    3: [MembershipLevel.cabinKing, MembershipLevel.jetQueen],
    4: [MembershipLevel.jetQueen],
  };

  return [
    StatefulShellRoute.indexedStack(
      builder: (context, state, navigationShell) {
        return DTTEImpl(
          child: MembershipAwareShellScaffold(
            navigationShell: navigationShell,
            allowedPerDestination: allowedPerDestination,
          ),
        );
      },
      branches: [
        /// HOME
        StatefulShellBranch(
          initialLocation: '/',
          navigatorKey: GlobalKey<NavigatorState>(debugLabel: 'Home'),
          routes: [GoRoute(path: '/', builder: (context, state) => HomeView())],
        ),

        /// EVENTS
        StatefulShellBranch(
          initialLocation: '/events',
          navigatorKey: GlobalKey<NavigatorState>(debugLabel: 'Events'),
          routes: [
            GoRoute(
              path: '/events',
              builder: (context, state) => DTTEImpl(child: EventsListView()),
              routes: [
                GoRoute(
                  name: 'event-details',
                  path: '/:id',
                  builder: (context, state) {
                    final id = state.pathParameters['id'];
                    if (id == null || id.isEmpty) {
                      return const Center(child: Text('Event not found'));
                    }
                    return EventDetailsView(id: id);
                  },
                ),
              ],
            ),
          ],
        ),

        /// MAP
        StatefulShellBranch(
          navigatorKey: GlobalKey<NavigatorState>(debugLabel: 'Map'),
          initialLocation: '/map',
          routes: [
            GoRoute(
              path: '/map',
              builder: (context, state) =>
                  const DTTEImpl(child: EventsMapView()),
            ),
          ],
        ),

        /// SPONSORS / DINNERS (membership restricted)
        StatefulShellBranch(
          navigatorKey: GlobalKey<NavigatorState>(
            debugLabel: currentLevel == MembershipLevel.jetQueen
                ? 'Loyalties'
                : 'Sponsors',
          ),
          initialLocation: currentLevel == MembershipLevel.jetQueen
              ? '/dinners'
              : '/sponsors',
          routes: [
            GoRoute(
              path: '/sponsors',
              redirect: (context, state) {
                final membershipState = BlocProvider.of<CurrentMembershipBloc>(
                  context,
                ).state;
                final level = membershipState is CurrentMembershipFetched
                    ? getMembershipLevelFromId(membershipState.data)
                    : MembershipLevel.unAuthenticated;

                if (level == MembershipLevel.cabinKing ||
                    level == MembershipLevel.jetQueen) {
                  return null;
                }
                return '/';
              },
              builder: (context, state) => DTTEImpl(child: SponsorsListView()),
              routes: [
                GoRoute(
                  name: 'sponsor-details',
                  path: '/:id',
                  builder: (context, state) {
                    final id = state.pathParameters['id'];
                    if (id == null || id.isEmpty) {
                      return const Center(child: Text('Partner not found'));
                    }
                    return SponsorDetailsView(id: id);
                  },
                ),
              ],
            ),
          ],
        ),

        /// DINNERS
        StatefulShellBranch(
          navigatorKey: GlobalKey<NavigatorState>(debugLabel: 'Dinners'),
          initialLocation: '/dinners',
          routes: [
            GoRoute(
              path: '/dinners',
              redirect: (context, state) {
                final membershipState = BlocProvider.of<CurrentMembershipBloc>(
                  context,
                ).state;
                final level = membershipState is CurrentMembershipFetched
                    ? getMembershipLevelFromId(membershipState.data)
                    : MembershipLevel.unAuthenticated;

                if (level == MembershipLevel.jetQueen) return null;
                return '/';
              },
              builder: (context, state) =>
                  const DTTEImpl(child: LoyaltiesListView()),
              routes: [
                GoRoute(
                  name: 'dinner-details',
                  path: '/:id',
                  builder: (context, state) {
                    final id = state.pathParameters['id'];
                    if (id == null || id.isEmpty) {
                      return const Center(child: Text('Dinner not found'));
                    }
                    return LoyaltiesDetailsView(id: id);
                  },
                ),
              ],
            ),
          ],
        ),

        /// PROFILE AREA
        StatefulShellBranch(
          initialLocation: '/profile',
          navigatorKey: GlobalKey<NavigatorState>(debugLabel: 'Profile'),
          routes: [
            GoRoute(
              path: '/profile',
              name: 'profile-view',
              builder: (context, state) => DTTEImpl(child: const ProfileView()),
            ),

            /// ⭐ MY BOOKINGS
            GoRoute(
              path: '/my-bookings',
              name: 'my-bookings',
              builder: (context, state) =>
                  const DTTEImpl(child: MyBookingsView()),
            ),

            /// ⭐ NEW: SCAN MEMBERSHIP
            GoRoute(
              path: '/scan-membership',
              name: 'scan-membership',
              builder: (context, state) =>
                  const DTTEImpl(child: ScanMembershipView()),
            ),

            /// ⭐ NEW: SCAN TICKET
            GoRoute(
              path: '/scan-ticket',
              name: 'scan-ticket',
              builder: (context, state) =>
                  const DTTEImpl(child: ScanTicketView()),
            ),

            /// OLD: remove /scan-qr — no longer needed
            // GoRoute(
            //   path: '/scan-qr',
            //   name: 'scan-qr',
            //   builder: (context, state) => const DTTEImpl(child: ScanQrView()),
            // ),
            GoRoute(
              path: '/forgot-password',
              builder: (context, state) =>
                  DTTEImpl(child: const ForgotPasswordView()),
            ),
            GoRoute(
              path: '/sign-in',
              name: 'sign-in',
              builder: (context, state) => DTTEImpl(child: const SignInView()),
            ),
          ],
        ),
      ],
    ),
  ];
}
