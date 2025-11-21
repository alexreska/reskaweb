import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:jetlag_widgets/jetlag_widgets.dart';
import 'package:mobile/core/utils/posthog_analytics.dart';
import 'package:mobile/core/widgets/gradient_button.dart';
import 'package:mobile/features/account/presentation/bloc/current_account/current_account_bloc.dart';
import 'package:mobile/features/account/presentation/bloc/current_account/current_account_events.dart';
import 'package:mobile/features/account/presentation/bloc/current_account/current_account_states.dart';
import 'package:mobile/features/authentication/presentation/bloc/authentication/authentication_bloc.dart';
import 'package:mobile/features/authentication/presentation/bloc/authentication/authentication_events.dart';
import 'package:mobile/features/authentication/presentation/bloc/authentication/authentication_states.dart';
import 'package:mobile/features/memberships/presentation/bloc/current_account/current_membership_bloc.dart';
import 'package:mobile/features/memberships/presentation/bloc/current_account/current_membership_events.dart';
import 'package:mobile/features/memberships/presentation/bloc/current_account/current_membership_states.dart';
import 'package:mobile/features/memberships/presentation/widgets/my_passport.dart';
import 'package:mobile/injected_container.dart';
import 'package:mobile/l10n/generated/localizations.dart';
import 'package:package_info_plus/package_info_plus.dart';
import 'package:url_launcher/url_launcher.dart';

class ProfileView extends StatefulWidget {
  const ProfileView({super.key});

  @override
  State<ProfileView> createState() => _ProfileViewState();
}

class _ProfileViewState extends State<ProfileView> {
  bool _isDeleting = false;

  @override
  Widget build(BuildContext context) {
    final fallbackL10n = lookupAppLocalizations(const Locale('en'));
    final l10n = AppLocalizations.of(context) ?? fallbackL10n;

    return SafeArea(
      child: LayoutBuilder(
        builder: (context, constraints) {
          return SingleChildScrollView(
            padding: const EdgeInsets.all(15.0),
            child: ConstrainedBox(
              constraints: BoxConstraints(minHeight: constraints.maxHeight),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  BlocConsumer<AuthenticationBloc, AuthenticationState>(
                    listener: (context, authState) {
                      if (authState is Unauthenticated) {
                        GoRouter.of(context).go('/');
                      } else if (authState is AuthenticationError) {
                        showSnackBar(context, authState.message);
                      }
                    },
                    builder: (context, authState) {
                      if (authState is! Authenticated) {
                        return const Center(child: CircularProgressIndicator());
                      }

                      return BlocConsumer<
                        CurrentAccountBloc,
                        CurrentAccountStates
                      >(
                        listenWhen: (previous, current) => previous != current,
                        listener: (context, accountState) {
                          if (accountState is CurrentAccountUnFetched) {
                            context.read<CurrentAccountBloc>().add(
                              CurrentAccountFetchEvent(authState.token),
                            );
                          } else if (accountState is CurrentAccountFetched) {
                            final membershipState = context
                                .read<CurrentMembershipBloc>()
                                .state;

                            if (membershipState is! CurrentMembershipFetched &&
                                membershipState is! CurrentMembershipLoading) {
                              context.read<CurrentMembershipBloc>().add(
                                CurrentMembershipFetchEvent(
                                  authState.token,
                                  accountState.data.id,
                                ),
                              );
                            }
                          } else if (accountState is CurrentAccountError) {
                            showSnackBar(context, accountState.message);
                          }
                        },
                        builder: (context, accountState) {
                          if (accountState is! CurrentAccountFetched) {
                            return const Center(
                              child: CircularProgressIndicator(),
                            );
                          }

                          return BlocConsumer<
                            CurrentMembershipBloc,
                            CurrentMembershipStates
                          >(
                            listener: (context, membershipState) {
                              if (membershipState is CurrentMembershipError) {
                                showSnackBar(context, membershipState.message);
                              }
                            },
                            builder: (context, membershipState) {
                              if (membershipState is CurrentMembershipLoading) {
                                return const Center(
                                  child: CircularProgressIndicator(),
                                );
                              } else if (membershipState
                                  is CurrentMembershipError) {
                                return Center(
                                  child: Text(
                                    "No membership data available, looks like you don't have a membership yet.",
                                    style: Theme.of(
                                      context,
                                    ).textTheme.bodyLarge,
                                  ),
                                );
                              } else if (membershipState
                                  is CurrentMembershipFetched) {
                                final membership = membershipState.data;
                                final bool isVenue =
                                    membership.id.toString() == '5';

                                return Column(
                                  crossAxisAlignment:
                                      CrossAxisAlignment.stretch,
                                  children: [
                                    MyPassport(
                                      membership: membership,
                                      user: accountState.data,
                                    ),

                                    const SizedBox(height: 24),

                                    // --------------------------------------------------
                                    // 🔥 UPDATED VENUE MODE BUTTONS
                                    // --------------------------------------------------
                                    if (isVenue) ...[
                                      JetlagButton(
                                        expanded: true,
                                        label: "Scan Jetlag Card",
                                        onPressed: () {
                                          GoRouter.of(
                                            context,
                                          ).go('/scan-membership');
                                        },
                                      ),
                                      const SizedBox(height: 14),

                                      JetlagButton(
                                        expanded: true,
                                        label: "Scan Event Ticket",
                                        onPressed: () {
                                          GoRouter.of(
                                            context,
                                          ).go('/scan-ticket');
                                        },
                                      ),
                                      const SizedBox(height: 32),
                                    ] else ...[
                                      SizedBox(
                                        width: double.infinity,
                                        child: GradientButton.red(
                                          onPressed: () {
                                            GoRouter.of(
                                              context,
                                            ).go('/my-bookings');
                                          },
                                          child: Row(
                                            mainAxisAlignment:
                                                MainAxisAlignment.center,
                                            children: [
                                              const Icon(
                                                Icons.event_available,
                                                color: Colors.white,
                                              ),
                                              const SizedBox(width: 8),
                                              Text(
                                                'My Bookings',
                                                style: Theme.of(context)
                                                    .textTheme
                                                    .titleSmall
                                                    ?.copyWith(
                                                      fontSize: 18,
                                                      fontWeight:
                                                          FontWeight.w600,
                                                      color: Colors.white,
                                                    ),
                                              ),
                                            ],
                                          ),
                                        ),
                                      ),
                                      const SizedBox(height: 32),
                                    ],

                                    _buildLogoutButton(context),
                                    const SizedBox(height: 20),
                                    _buildDeleteAccount(context, l10n),
                                    const SizedBox(height: 8),
                                    _buildAppVersion(),
                                  ],
                                );
                              }

                              return const Center(
                                child: Text('No membership data available'),
                              );
                            },
                          );
                        },
                      );
                    },
                  ),
                ],
              ),
            ),
          );
        },
      ),
    );
  }

  // --------------------------------------------------
  // LOGOUT BUTTON
  // --------------------------------------------------
  Widget _buildLogoutButton(BuildContext context) {
    return Center(
      child: BlocConsumer<AuthenticationBloc, AuthenticationState>(
        listener: (context, state) {
          if (state is AuthenticationError) {
            showSnackBar(context, state.message);
          }
          if (state is Unauthenticated) {
            GoRouter.of(context).go('/');
          }
        },
        builder: (context, state) {
          return SizedBox(
            width: double.infinity,
            child: TextButton.icon(
              label: Text(
                'Logout',
                style: Theme.of(context).textTheme.bodyLarge?.copyWith(
                  fontSize: 16,
                  fontWeight: FontWeight.bold,
                ),
              ),
              icon: state is AuthenticationLoading
                  ? const SizedBox(
                      width: 24,
                      height: 24,
                      child: CircularProgressIndicator(strokeWidth: 2),
                    )
                  : const Icon(Icons.logout),
              onPressed: state is AuthenticationLoading
                  ? null
                  : () {
                      injector<PosthogAnalytics>().trackEvent('Logout');
                      injector<PosthogAnalytics>().resetUser();
                      BlocProvider.of<AuthenticationBloc>(
                        context,
                      ).add(const LoggedOut());
                    },
            ),
          );
        },
      ),
    );
  }

  // --------------------------------------------------
  // DELETE ACCOUNT
  // --------------------------------------------------
  Widget _buildDeleteAccount(BuildContext context, AppLocalizations l10n) {
    return Center(
      child: TextButton(
        onPressed: _isDeleting
            ? null
            : () async {
                final confirm = await showDialog<bool>(
                  context: context,
                  builder: (ctx) => AlertDialog(
                    title: const Text('Delete account'),
                    content: const Text(
                      'This will permanently delete your account. This action cannot be undone.',
                    ),
                    actions: [
                      TextButton(
                        onPressed: () => Navigator.of(ctx).pop(false),
                        child: const Text('Cancel'),
                      ),
                      TextButton(
                        onPressed: () => Navigator.of(ctx).pop(true),
                        style: TextButton.styleFrom(
                          foregroundColor: Colors.red,
                        ),
                        child: const Text('Delete'),
                      ),
                    ],
                  ),
                );

                if (!mounted || confirm != true) return;

                setState(() => _isDeleting = true);

                try {
                  final opened = await launchUrl(
                    Uri.https('jetlagcrew.com', '/delete-account'),
                    mode: LaunchMode.inAppWebView,
                  );

                  // Check mounted immediately after async operation
                  if (!mounted) return;

                  if (opened) {
                    injector<PosthogAnalytics>().trackEvent(
                      'OpenDeleteAccountWeb',
                    );
                    // ignore: use_build_context_synchronously
                    showSnackBar(context, l10n.deleteAccountPageOpened);
                  } else {
                    // ignore: use_build_context_synchronously
                    showSnackBar(context, l10n.errorOpeningWebPage);
                  }
                } finally {
                  if (mounted) setState(() => _isDeleting = false);
                }
              },
        child: _isDeleting
            ? const SizedBox(
                width: 16,
                height: 16,
                child: CircularProgressIndicator(strokeWidth: 2),
              )
            : const Text('Delete account'),
      ),
    );
  }

  // --------------------------------------------------
  // APP VERSION
  // --------------------------------------------------
  Widget _buildAppVersion() {
    return FutureBuilder<PackageInfo>(
      future: PackageInfo.fromPlatform(),
      builder: (context, snapshot) {
        if (!snapshot.hasData) return const SizedBox(height: 20);
        final info = snapshot.data!;
        return Padding(
          padding: const EdgeInsets.only(bottom: 20.0),
          child: Text(
            'Jetlag\'s app, version ${info.version} (${info.buildNumber})',
            textAlign: TextAlign.center,
          ),
        );
      },
    );
  }
}
