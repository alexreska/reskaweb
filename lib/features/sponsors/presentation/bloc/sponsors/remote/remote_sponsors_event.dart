abstract class RemoteSponsorsEvent {
  const RemoteSponsorsEvent();
}

class FetchRemoteSponsors extends RemoteSponsorsEvent {
  const FetchRemoteSponsors();
}

class RefreshRemoteSponsors extends RemoteSponsorsEvent {
  const RefreshRemoteSponsors();
}
