// Clean, single-definition file for the membership-aware shell scaffold.
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:go_router/go_router.dart';
import 'package:mobile/core/utils/posthog_analytics.dart';
import 'package:mobile/features/account/presentation/bloc/current_account/current_account_bloc.dart';
import 'package:mobile/features/account/presentation/bloc/current_account/current_account_events.dart';
import 'package:mobile/features/account/presentation/bloc/current_account/current_account_states.dart';
import 'package:mobile/features/authentication/presentation/bloc/authentication/authentication_bloc.dart';
import 'package:mobile/features/authentication/presentation/bloc/authentication/authentication_states.dart';
import 'package:mobile/features/memberships/presentation/bloc/current_account/current_membership_bloc.dart';
import 'package:mobile/features/memberships/presentation/bloc/current_account/current_membership_events.dart';
import 'package:mobile/features/memberships/presentation/bloc/current_account/current_membership_states.dart';
import 'package:mobile/features/memberships/domain/entities/membership_levels.dart';
import 'package:mobile/injected_container.dart';
import 'package:mobile/l10n/generated/localizations.dart';

class MembershipAwareShellScaffold extends StatefulWidget {
  final StatefulNavigationShell navigationShell;
  final Map<int, List<MembershipLevel>>? allowedPerDestination;

  const MembershipAwareShellScaffold({
    super.key,
    required this.navigationShell,
    this.allowedPerDestination,
  });

  @override
  State<MembershipAwareShellScaffold> createState() =>
      _MembershipAwareShellScaffoldState();
}

class _MembershipAwareShellScaffoldState
    extends State<MembershipAwareShellScaffold> {
  @override
  Widget build(BuildContext context) {
    final fallbackL10n = lookupAppLocalizations(const Locale('en'));
    final l10n = AppLocalizations.of(context) ?? fallbackL10n;

    return MultiBlocListener(
      listeners: [
        BlocListener<AuthenticationBloc, AuthenticationState>(
          listener: (context, state) {
            if (state is Authenticated) {
              context.read<CurrentAccountBloc>().add(
                CurrentAccountFetchEvent(state.token),
              );
            } else if (state is Unauthenticated) {
              context.read<CurrentAccountBloc>().add(
                CurrentAccountUnFetchEvent(),
              );
              context.read<CurrentMembershipBloc>().add(
                CurrentMembershipUnFetchEvent(),
              );
            }
          },
        ),
        BlocListener<CurrentAccountBloc, CurrentAccountStates>(
          listener: (context, state) {
            if (state is CurrentAccountFetched) {
              final authState = context.read<AuthenticationBloc>().state;
              if (authState is Authenticated) {
                injector<PosthogAnalytics>().identifyUser(
                  userId: state.data.id.toString(),
                  email: state.data.email,
                  membershipName: '',
                );
                context.read<CurrentMembershipBloc>().add(
                  CurrentMembershipFetchEvent(authState.token, state.data.id),
                );
              }
            }
          },
        ),
        BlocListener<CurrentMembershipBloc, CurrentMembershipStates>(
          listener: (context, state) {
            if (state is CurrentMembershipFetched) {
              final authState = context.read<AuthenticationBloc>().state;
              if (authState is Authenticated) {
                final accountState = context.read<CurrentAccountBloc>().state;
                if (accountState is CurrentAccountFetched) {
                  injector<PosthogAnalytics>().identifyUser(
                    userId: accountState.data.id.toString(),
                    email: accountState.data.email,
                    membershipName: state.data.name,
                    membershipId: int.tryParse(state.data.id),
                  );
                }
              }
            }
          },
        ),
      ],
      child: BlocBuilder<CurrentMembershipBloc, CurrentMembershipStates>(
        builder: (context, membershipState) {
          return Scaffold(
            body: widget.navigationShell,
            bottomNavigationBar: _buildNavigationBar(
              context,
              l10n,
              membershipState,
            ),
          );
        },
      ),
    );
  }

  Widget _buildNavigationBar(
    BuildContext context,
    AppLocalizations l10n, [
    CurrentMembershipStates? membershipStateExternal,
  ]) {
    final authState = BlocProvider.of<AuthenticationBloc>(context).state;
    final isAuthenticated = authState is Authenticated;

    final List<NavigationDestination> destinations;
    final List<int> shellIndices;

    if (!isAuthenticated) {
      destinations = [
        NavigationDestination(
          label: l10n.home,
          icon: const Icon(Icons.home_rounded),
        ),
        NavigationDestination(label: l10n.map, icon: const Icon(Icons.map)),
        NavigationDestination(
          label: l10n.parties,
          icon: const Icon(Icons.event),
        ),
        NavigationDestination(
          label: '',
          icon: SizedBox(
            width: 80,
            height: 80,
            child: Stack(
              alignment: Alignment.center,
              children: [
                SvgPicture.asset(
                  'assets/button-background.svg',
                  width: 80,
                  height: 80,
                ),
                SvgPicture.asset(
                  'assets/button-signin.svg',
                  width: 66,
                  height: 66,
                ),
              ],
            ),
          ),
        ),
      ];

      shellIndices = [0, 2, 1, -1];
    } else {
      destinations = [
        NavigationDestination(
          label: l10n.home,
          icon: const Icon(Icons.home_rounded),
        ),
        NavigationDestination(label: l10n.map, icon: const Icon(Icons.map)),
        NavigationDestination(
          label: '',
          icon: SizedBox(
            width: 80,
            height: 80,
            child: Stack(
              alignment: Alignment.center,
              children: [
                SvgPicture.asset(
                  'assets/button-background.svg',
                  width: 80,
                  height: 80,
                ),
                SvgPicture.asset(
                  'assets/button-signed.svg',
                  width: 66,
                  height: 66,
                ),
              ],
            ),
          ),
        ),
        NavigationDestination(
          label: l10n.benefits,
          icon: const Icon(Icons.redeem),
        ),
        NavigationDestination(
          label: l10n.loyalty,
          icon: const Icon(Icons.restaurant),
        ),
      ];

      shellIndices = [0, 2, 5, 3, 4];
    }

    int selectedPosition = 0;
    final currentShellIndex = widget.navigationShell.currentIndex;

    for (int i = 0; i < shellIndices.length; i++) {
      if (shellIndices[i] == currentShellIndex) {
        selectedPosition = i;
        break;
      }
    }

    return Theme(
      data: Theme.of(context).copyWith(
        navigationBarTheme: NavigationBarThemeData(
          labelTextStyle: MaterialStateProperty.resolveWith((states) {
            final isSelected = states.contains(MaterialState.selected);
            return TextStyle(
              color: isSelected ? const Color(0xffd30000) : Colors.white,
              fontWeight: FontWeight.w500,
              fontSize: 12,
            );
          }),
          iconTheme: MaterialStateProperty.resolveWith((states) {
            final isSelected = states.contains(MaterialState.selected);
            return IconThemeData(
              color: isSelected ? const Color(0xffd30000) : Colors.white,
              size: 24,
            );
          }),
        ),
      ),
      child: NavigationBar(
        backgroundColor: const Color(0xff131313),
        selectedIndex: selectedPosition,
        destinations: destinations,
        labelBehavior: NavigationDestinationLabelBehavior.alwaysShow,
        height: 80,
        indicatorColor: Colors.transparent,

        // ⭐ FIX IMPORTANTE — FORZA SEMPRE INITIAL LOCATION TRUE
        onDestinationSelected: (int navIndex) {
          final shellIndex = shellIndices[navIndex];

          if (shellIndex == -1) {
            context.go('/sign-in');
            return;
          }

          widget.navigationShell.goBranch(
            shellIndex,
            initialLocation: true, // <<— QUI IL FIX
          );
        },
      ),
    );
  }
}
