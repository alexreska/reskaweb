import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_staggered_animations/flutter_staggered_animations.dart';
import 'package:go_router/go_router.dart';
import 'package:jetlag_widgets/jetlag_widgets.dart';
import 'package:mobile/features/sponsors/presentation/bloc/sponsors/remote/remote_sponsors_bloc.dart';
import 'package:mobile/features/sponsors/presentation/bloc/sponsors/remote/remote_sponsors_event.dart';
import 'package:mobile/features/sponsors/presentation/bloc/sponsors/remote/remote_sponsors_state.dart';
import 'package:sanitize_html/sanitize_html.dart';

class SponsorsListView extends StatelessWidget {
  const SponsorsListView({super.key});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    BlocProvider.of<RemoteSponsorsBloc>(context)
        .add(const FetchRemoteSponsors());

    return RefreshIndicator(
      onRefresh: () async {
        callback(BuildContext context) {
          BlocProvider.of<RemoteSponsorsBloc>(context)
              .add(const RefreshRemoteSponsors());
        }

        await requestDuration(() => callback(context));
      },
      child: Scaffold(
        appBar: AppBar(
          title: Text(
            'Our Partners',
            style: theme.textTheme.headlineMedium?.copyWith(
              fontWeight: FontWeight.bold,
              color: theme.colorScheme.onSurface,
            ),
          ),
          elevation: 0,
        ),
        body: BlocBuilder<RemoteSponsorsBloc, RemoteSponsorsState>(
          builder: (_, state) {
            if (state is RemoteSponsorsLoading) {
              return const Center(child: CircularProgressIndicator());
            }

            if (state is RemoteSponsorsError) {
              return Center(
                child: TextButton(
                  onPressed: () => context
                      .read<RemoteSponsorsBloc>()
                      .add(const FetchRemoteSponsors()),
                  child: const Text('Retry'),
                ),
              );
            }

            if (state is RemoteSponsorsFetched) {
              final sponsors = state.sponsors;
              if (sponsors.isEmpty) {
                return const Center(child: Text('No sponsors'));
              }

              return AnimationLimiter(
                child: ListView.builder(
                  padding: const EdgeInsets.symmetric(vertical: 8),
                  itemCount: sponsors.length,
                  itemBuilder: (context, index) {
                    final sponsor = sponsors[index];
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
                                'sponsor-details',
                                pathParameters: {
                                  'id': sponsor.sponsor.id.toString()
                                },
                              ),
                              child: Row(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  // Large Image with Hero animation
                                  Hero(
                                    tag: 'sponsor-image-${sponsor.sponsor.id}',
                                    child: ClipRRect(
                                      borderRadius: BorderRadius.circular(8),
                                      child: SizedBox(
                                        width: 100,
                                        height: 100,
                                        child: OptimizedNetworkImage(
                                          imageUrl: sponsor
                                              .featuredImage.guid['rendered'],
                                          fit: BoxFit.cover,
                                          errorWidget: Container(
                                            color: theme
                                                .colorScheme.surfaceContainer,
                                            child: Center(
                                              child: Icon(
                                                Icons.broken_image,
                                                color: theme.colorScheme.error,
                                              ),
                                            ),
                                          ),
                                          loadingWidget: Container(
                                            color: theme
                                                .colorScheme.surfaceContainer,
                                            child: const Center(
                                              child: SizedBox(
                                                width: 24,
                                                height: 24,
                                                child:
                                                    CircularProgressIndicator(
                                                        strokeWidth: 2),
                                              ),
                                            ),
                                          ),
                                          fadeInDuration:
                                              const Duration(milliseconds: 300),
                                        ),
                                      ),
                                    ),
                                  ),
                                  const SizedBox(width: 12),
                                  Expanded(
                                    child: Column(
                                      crossAxisAlignment:
                                          CrossAxisAlignment.start,
                                      children: [
                                        // Title
                                        Text(
                                          sanitizeHtml(
                                              sponsor.sponsor.title.rendered),
                                          style: theme.textTheme.titleMedium
                                              ?.copyWith(
                                            fontWeight: FontWeight.w600,
                                          ),
                                          maxLines: 2,
                                          overflow: TextOverflow.ellipsis,
                                        ),
                                        const SizedBox(height: 4),

                                        // Website/Address info
                                        if (sponsor.sponsor.customFields.website
                                            .isNotEmpty) ...[
                                          Row(
                                            children: [
                                              Icon(
                                                Icons.language,
                                                color:
                                                    theme.colorScheme.primary,
                                                size: 14,
                                              ),
                                              const SizedBox(width: 4),
                                              Expanded(
                                                child: Text(
                                                  sanitizeHtml(sponsor.sponsor
                                                      .customFields.website),
                                                  style: theme.textTheme.titleSmall?.copyWith(
                                                    color: theme.colorScheme.primary,
                                                    fontWeight: FontWeight.w500,
                                                  ),
                                                  maxLines: 1,
                                                  overflow:
                                                      TextOverflow.ellipsis,
                                                ),
                                              ),
                                            ],
                                          ),
                                          const SizedBox(height: 2),
                                        ],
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
