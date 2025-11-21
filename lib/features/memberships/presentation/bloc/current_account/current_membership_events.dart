abstract class CurrentMembershipEvents {}

class CurrentMembershipFetchEvent extends CurrentMembershipEvents {
  final String bearerToken;
  final int userId;

  CurrentMembershipFetchEvent(this.bearerToken, this.userId);
}

class CurrentMembershipUnFetchEvent extends CurrentMembershipEvents {

  CurrentMembershipUnFetchEvent();
}
