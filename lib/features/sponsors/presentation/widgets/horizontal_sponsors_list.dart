import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:jetlag_widgets/jetlag_widgets.dart';
import 'package:mobile/features/sponsors/domain/entities/sponsor_with_featured_entity.dart';
import 'package:mobile/features/sponsors/presentation/bloc/sponsors/remote/remote_sponsors_bloc.dart';
import 'package:mobile/features/sponsors/presentation/bloc/sponsors/remote/remote_sponsors_event.dart';
import 'package:mobile/features/sponsors/presentation/bloc/sponsors/remote/remote_sponsors_state.dart';
import 'package:mobile/features/sponsors/presentation/widgets/horizontal_sponsors_card.dart';

class HorizontalSponsorsList extends StatefulWidget {
  const HorizontalSponsorsList({super.key});

  @override
  State<HorizontalSponsorsList> createState() => _HorizontalSponsorsListState();
}

class _HorizontalSponsorsListState extends State<HorizontalSponsorsList> {
  @override
  void initState() {
    super.initState();
    BlocProvider.of<RemoteSponsorsBloc>(context)
        .add(const FetchRemoteSponsors());
  }

  @override
  Widget build(BuildContext context) {
    return BlocBuilder<RemoteSponsorsBloc, RemoteSponsorsState>(
      builder: (_, state) {
        final double listHeight = 256.0;
        return HorizontalListView<SponsorWithFeaturedEntity>(
          height: listHeight,
          items: state is RemoteSponsorsFetched ? state.sponsors : null,
          isLoading: state is RemoteSponsorsLoading,
          errorMessage: state is RemoteSponsorsError ? state.message : null,
          emptyMessage: 'No sponors found',
          itemBuilder: (context, sponsor) => HorizontalSponsorsCard(
            sponsor: sponsor,
            onTap: (e) => GoRouter.of(context)
                .goNamed('sponsor-details', pathParameters: {
              'id': e.sponsor.id.toString(),
            }),
          ),
        );
      },
    );
  }
}
