import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_html/flutter_html.dart';
import 'package:go_router/go_router.dart';
import 'package:jetlag_widgets/jetlag_widgets.dart';
import 'package:mobile/core/utils/posthog_analytics.dart';
import 'package:mobile/features/sponsors/presentation/bloc/sponsors/remote/remote_sponsors_bloc.dart';
import 'package:mobile/features/sponsors/presentation/bloc/sponsors/remote/remote_sponsors_event.dart';
import 'package:mobile/features/sponsors/presentation/bloc/sponsors/remote/remote_sponsors_state.dart';
import 'package:mobile/injected_container.dart';
import 'package:sanitize_html/sanitize_html.dart';
import 'package:url_launcher/url_launcher.dart';
import 'package:mobile/features/sponsors/presentation/widgets/view_on_map_button.dart';

class SponsorDetailsView extends StatelessWidget {
  const SponsorDetailsView({super.key, required this.id});
  final String id;

  @override
  Widget build(BuildContext context) {
    injector<PosthogAnalytics>().trackScreenView(
      'Sponsor Details View',
      properties: {'id': id},
    );

    return RefreshIndicator(
      onRefresh: () async {
        callback(BuildContext context) {
          BlocProvider.of<RemoteSponsorsBloc>(
            context,
          ).add(const RefreshRemoteSponsors());
        }

        await requestDuration(() => callback(context));
      },
      child: BlocBuilder<RemoteSponsorsBloc, RemoteSponsorsState>(
        builder: (context, state) {
          if (state is RemoteSponsorsLoading) {
            return const Scaffold(
              body: Center(child: CircularProgressIndicator()),
            );
          } else if (state is RemoteSponsorsError) {
            return Scaffold(
              body: Center(
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Text(state.message),
                    const SizedBox(height: 16),
                    TextButton(
                      onPressed: () => context.read<RemoteSponsorsBloc>().add(
                        const FetchRemoteSponsors(),
                      ),
                      child: const Text('Retry'),
                    ),
                  ],
                ),
              ),
            );
          } else if (state is RemoteSponsorsFetched) {
            final matching = state.sponsors
                .where((element) => element.sponsor.id == int.parse(id))
                .toList();

            if (matching.isEmpty) {
              return const Scaffold(
                body: Center(child: Text('Sponsor not found')),
              );
            }

            final sponsor = matching.first;

            return Scaffold(
              extendBodyBehindAppBar: true,
              appBar: AppBar(
                elevation: 0,
                backgroundColor: Colors.transparent,
                leading: IconButton(
                  icon: Container(
                    padding: const EdgeInsets.all(8),
                    decoration: BoxDecoration(
                      color: Colors.black.withValues(alpha: 0.3),
                      shape: BoxShape.circle,
                    ),
                    child: const Icon(Icons.arrow_back, color: Colors.white),
                  ),
                  onPressed: () {
                    if (GoRouter.of(context).canPop()) {
                      GoRouter.of(context).pop();
                    } else {
                      GoRouter.of(context).go('/sponsors');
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
                      imageUrl: sponsor.featuredImage.guid['rendered'],
                      heroTag: 'sponsor-image-${sponsor.sponsor.id}',
                      title: sanitizeHtml(sponsor.sponsor.title.rendered),
                      expandedHeight: MediaQuery.of(context).size.height * 0.45,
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
                            const SizedBox(height: 28),
                            Html(
                              data: sponsor.sponsor.content.rendered,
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
                                  color: Theme.of(context).colorScheme.primary,
                                ),
                                "p": Style(margin: Margins.only(bottom: 12)),
                              },
                            ),

                            // Contact Information Section
                            if (sponsor
                                    .sponsor
                                    .customFields
                                    .website
                                    .isNotEmpty ||
                                sponsor.sponsor.customFields.phone.isNotEmpty ||
                                sponsor
                                    .sponsor
                                    .customFields
                                    .address
                                    .isNotEmpty) ...[
                              const SizedBox(height: 36),
                              Text(
                                'Contact Information',
                                style: TextStyle(
                                  fontSize: 20,
                                  fontWeight: FontWeight.w600,
                                  color: Theme.of(
                                    context,
                                  ).colorScheme.onSurface,
                                ),
                              ),
                              const SizedBox(height: 12),

                              // Website
                              if (sponsor
                                  .sponsor
                                  .customFields
                                  .website
                                  .isNotEmpty) ...[
                                ListTile(
                                  contentPadding: EdgeInsets.zero,
                                  leading: Icon(
                                    Icons.language,
                                    color: Theme.of(
                                      context,
                                    ).colorScheme.primary,
                                  ),
                                  title: Text(
                                    'Website',
                                    style: TextStyle(
                                      fontWeight: FontWeight.w500,
                                      color: Theme.of(
                                        context,
                                      ).colorScheme.onSurface,
                                    ),
                                  ),
                                  subtitle: Text(
                                    sanitizeHtml(
                                      sponsor.sponsor.customFields.website,
                                    ),
                                    style: TextStyle(
                                      fontSize: 16,
                                      color: Theme.of(
                                        context,
                                      ).colorScheme.primary,
                                    ),
                                  ),
                                  onTap: () {
                                    injector<PosthogAnalytics>().trackEvent(
                                      'Visit Sponsor Website',
                                      properties: {
                                        'sponsor_id': sponsor.sponsor.id,
                                        'sponsor_name': sanitizeHtml(
                                          sponsor.sponsor.title.rendered,
                                        ),
                                        'website': sanitizeHtml(
                                          sponsor.sponsor.customFields.website,
                                        ),
                                      },
                                    );
                                    launchUrl(
                                      Uri.parse(
                                        sponsor.sponsor.customFields.website
                                                .startsWith('http')
                                            ? sponsor
                                                  .sponsor
                                                  .customFields
                                                  .website
                                            : 'https://${sponsor.sponsor.customFields.website}',
                                      ),
                                      mode: LaunchMode.inAppBrowserView,
                                    );
                                  },
                                ),
                              ],

                              // Phone
                              if (sponsor
                                  .sponsor
                                  .customFields
                                  .phone
                                  .isNotEmpty) ...[
                                ListTile(
                                  contentPadding: EdgeInsets.zero,
                                  leading: Icon(
                                    Icons.phone,
                                    color: Theme.of(
                                      context,
                                    ).colorScheme.primary,
                                  ),
                                  title: Text(
                                    'Phone',
                                    style: TextStyle(
                                      fontWeight: FontWeight.w500,
                                      color: Theme.of(
                                        context,
                                      ).colorScheme.onSurface,
                                    ),
                                  ),
                                  subtitle: Text(
                                    sanitizeHtml(
                                      sponsor.sponsor.customFields.phone,
                                    ),
                                    style: TextStyle(
                                      color: Theme.of(
                                        context,
                                      ).colorScheme.primary,
                                    ),
                                  ),
                                  onTap: () {
                                    injector<PosthogAnalytics>().trackEvent(
                                      'Call Sponsor',
                                      properties: {
                                        'sponsor_id': sponsor.sponsor.id,
                                        'sponsor_name': sanitizeHtml(
                                          sponsor.sponsor.title.rendered,
                                        ),
                                        'phone': sanitizeHtml(
                                          sponsor.sponsor.customFields.phone,
                                        ),
                                      },
                                    );
                                    launchUrl(
                                      Uri.parse(
                                        'tel:${sponsor.sponsor.customFields.phone}',
                                      ),
                                    );
                                  },
                                ),
                              ],

                              // Address (contact section)
                              if (sponsor
                                  .sponsor
                                  .customFields
                                  .address
                                  .isNotEmpty) ...[
                                ListTile(
                                  contentPadding: EdgeInsets.zero,
                                  leading: Icon(
                                    Icons.location_on,
                                    color: Theme.of(
                                      context,
                                    ).colorScheme.primary,
                                  ),
                                  title: Text(
                                    'Address',
                                    style: TextStyle(
                                      fontWeight: FontWeight.w500,
                                      color: Theme.of(
                                        context,
                                      ).colorScheme.onSurface,
                                    ),
                                  ),
                                  subtitle: Text(
                                    sanitizeHtml(
                                      sponsor.sponsor.customFields.address,
                                    ),
                                    style: TextStyle(
                                      color: Theme.of(
                                        context,
                                      ).colorScheme.onSurface.withAlpha(179),
                                    ),
                                  ),
                                  onTap: () {
                                    injector<PosthogAnalytics>().trackEvent(
                                      'View Sponsor Location',
                                      properties: {
                                        'sponsor_id': sponsor.sponsor.id,
                                        'sponsor_name': sanitizeHtml(
                                          sponsor.sponsor.title.rendered,
                                        ),
                                        'address': sanitizeHtml(
                                          sponsor.sponsor.customFields.address,
                                        ),
                                      },
                                    );
                                    launchUrl(
                                      Uri.parse(
                                        'https://maps.google.com/?q=${Uri.encodeComponent(sponsor.sponsor.customFields.address)}',
                                      ),
                                      mode: LaunchMode.externalApplication,
                                    );
                                  },
                                ),
                                // Show a small map preview when coordinates are available
                                if (sponsor.sponsor.customFields.latitude !=
                                        0 &&
                                    sponsor.sponsor.customFields.longitude !=
                                        0) ...[
                                  SponsorViewOnMapButton(sponsor: sponsor),
                                  const SizedBox(height: 12),
                                ],
                              ],
                            ],
                          ],
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            );
          }

          return const Scaffold(body: Center(child: Text('Loading...')));
        },
      ),
    );
  }
}
