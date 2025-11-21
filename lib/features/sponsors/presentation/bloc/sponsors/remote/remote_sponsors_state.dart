import 'package:mobile/features/sponsors/domain/entities/sponsor_with_featured_entity.dart';

abstract class RemoteSponsorsState {
  const RemoteSponsorsState();
}

class RemoteSponsorsUnFetched extends RemoteSponsorsState {
  const RemoteSponsorsUnFetched();
}

class RemoteSponsorsLoading extends RemoteSponsorsState {
  const RemoteSponsorsLoading();
}

class RemoteSponsorsFetched extends RemoteSponsorsState {
  final List<SponsorWithFeaturedEntity> sponsors;

  const RemoteSponsorsFetched(this.sponsors);
}

class RemoteSponsorsError extends RemoteSponsorsState {
  final String message;

  const RemoteSponsorsError(this.message);
}
