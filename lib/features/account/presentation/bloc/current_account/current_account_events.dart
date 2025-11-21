abstract class CurrentAccountEvents {}

class CurrentAccountFetchEvent extends CurrentAccountEvents {
  final String bearerToken;

  CurrentAccountFetchEvent(this.bearerToken);
}

class CurrentAccountUnFetchEvent extends CurrentAccountEvents {}

