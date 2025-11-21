abstract class AuthenticationEvent{
  const AuthenticationEvent();
}

class AppBootstrap extends AuthenticationEvent {
  const AppBootstrap();
}

class LoggedIn extends AuthenticationEvent {
  final String username;
  final String password;

  const LoggedIn(this.username, this.password);
}

class LoggedOut extends AuthenticationEvent {
  const LoggedOut();
}

class CheckAuthenticationState extends AuthenticationEvent {
  const CheckAuthenticationState();
}