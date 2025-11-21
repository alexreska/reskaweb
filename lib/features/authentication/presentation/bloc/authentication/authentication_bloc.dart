import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:logger/logger.dart';
import 'package:mobile/core/constants/dio_cache_options.dart';
import 'package:mobile/core/resources/data_state.dart';
import 'package:mobile/features/authentication/domain/entities/wp_jwt_response_entity.dart';
// Import Use Cases
import 'package:mobile/features/authentication/domain/usecases/authenticate_use_case.dart';
import 'package:mobile/features/authentication/domain/usecases/get_bearer_token_use_case.dart';
import 'package:mobile/features/authentication/domain/usecases/logout_use_case.dart';
import 'package:mobile/features/authentication/domain/usecases/validate_token_use_case.dart';
import 'package:mobile/features/authentication/presentation/bloc/authentication/authentication_events.dart';
import 'package:mobile/features/authentication/presentation/bloc/authentication/authentication_states.dart';
import 'package:mobile/injected_container.dart';

class AuthenticationBloc
    extends Bloc<AuthenticationEvent, AuthenticationState> {
  // Use Case Dependencies
  final AuthenticateUseCase _authenticateUseCase;
  final GetBearerTokenUseCase _getBearerTokenUseCase;
  final LogoutUseCase _logoutUseCase;
  final ValidateTokenUseCase _validateTokenUseCase;

  AuthenticationBloc({
    required AuthenticateUseCase authenticateUseCase,
    required GetBearerTokenUseCase getBearerTokenUseCase,
    required LogoutUseCase logoutUseCase,
    required ValidateTokenUseCase validateTokenUseCase,
  })  : _authenticateUseCase = authenticateUseCase,
        _getBearerTokenUseCase = getBearerTokenUseCase,
        _logoutUseCase = logoutUseCase,
        _validateTokenUseCase = validateTokenUseCase,
        super(const Unauthenticated()) {
    on<AppBootstrap>((event, emit) async {
      if (state is AuthenticationLoading) return;
      emit(AuthenticationLoading());
      injector<Logger>().i('App bootstrap - checking authentication status');

      try {
        final tokenResponse = await _getBearerTokenUseCase();

        if (tokenResponse is DataFailed ||
            tokenResponse.data == null ||
            tokenResponse.data!.isEmpty) {
          injector<Logger>().e(
            'Failed to get bearer token or token is empty: ${tokenResponse.exception?.message}',
          );
          emit(const Unauthenticated());
          return;
        }

        final token = tokenResponse.data!;
        injector<Logger>().i('Bearer token found, validating...');

        final validationResponse = await _validateTokenUseCase(token: token);

        if (validationResponse is DataSuccess &&
            validationResponse.data != null) {
          // Assuming WpJwtResponseEntity with code 'jwt_auth_valid_token' or similar indicates success
          // For now, let's assume any DataSuccess from validateToken means the token is valid.
          // A more robust check would be: validationResponse.data!.code == 'jwt_auth_valid_token'
          // or validationResponse.data!.data.status == 200
          injector<Logger>().i('Bearer token is valid');
          emit(Authenticated(token));
        } else {
          injector<Logger>().i(
              'Bearer token invalid or validation failed: ${validationResponse.exception?.message}');
          // Attempt to logout/clear token if validation fails
          await _logoutUseCase();
          baseCacheStore.clean();
          eventsCacheStore.clean();
          emit(const Unauthenticated());
        }
      } catch (e) {
        injector<Logger>().e('Authentication check error: $e');
        await _logoutUseCase(); // Ensure cleanup on error
        baseCacheStore.clean();
        eventsCacheStore.clean();
        emit(const Unauthenticated());
      }
    });

    on<LoggedIn>((event, emit) async {
      if (state is AuthenticationLoading) return;
      emit(AuthenticationLoading());
      injector<Logger>().i('Attempting login for user: ${event.username}');

      try {
        final result = await _authenticateUseCase(
          username: event.username,
          password: event.password,
        );

        if (result is DataFailed) {
          final rawMessage = result.exception?.message;
          final errorMessage = _sanitizeAuthMessage(rawMessage);
          injector<Logger>().e('Login failed: ${rawMessage ?? 'Authentication failed'}');
          emit(AuthenticationError(errorMessage));
          return;
        }

        if (result is DataSuccess<WpJwtSuccessResponseEntity> &&
            result.data != null) {
          final token = result.data!.token;
          injector<Logger>().i(
            'Login successful with token: ${token.substring(0, 10)}...',
          );
          emit(Authenticated(token));
        } else {
          injector<Logger>().e('Login returned unexpected data format');
          emit(const AuthenticationError('Invalid response from server'));
        }
      } catch (e) {
        injector<Logger>().e('Login error: $e');
        emit(AuthenticationError(_sanitizeAuthMessage(e.toString())));
      }
    });

    on<LoggedOut>((event, emit) async {
      // No need to check for AuthenticationLoading here, logout should proceed
      emit(AuthenticationLoading()); // Optional: show loading during logout
      injector<Logger>().i('Attempting logout');
      try {
        await _logoutUseCase();
        baseCacheStore.clean();
        eventsCacheStore.clean();
        injector<Logger>().i('Logout successful');
        emit(const Unauthenticated());
      } catch (e) {
        injector<Logger>().e('Logout error: $e');
        // Even if logout fails, transition to Unauthenticated might be desired
        // or a specific LogoutFailed state could be introduced.
        emit(
            const Unauthenticated()); // Or emit(const AuthenticationError('Logout failed. Please try again.'));
      }
    });

    on<CheckAuthenticationState>((event, emit) {
      injector<Logger>().i('Current auth state: $state');
      // Don't emit a new state, just log the current one
    });
  }

  // Helper method to check if user is authenticated
  bool isAuthenticated() => state is Authenticated;

  // Sanitize backend or exception messages before exposing to UI
  // Keeps messages generic and avoids leaking internal details.
  String _sanitizeAuthMessage(String? raw) {
    if (raw == null || raw.isEmpty) return 'Authentication failed';
    final lower = raw.toLowerCase();

    // Common indicators of credential problems
    if (lower.contains('password') ||
        lower.contains('invalid') ||
        lower.contains('credentials') ||
        lower.contains('not valid') ||
        lower.contains('incorrect') ||
        lower.contains('user')) {
      return 'Invalid email or password';
    }

    // Network related messages
    if (lower.contains('network') || lower.contains('timeout') || lower.contains('socket')) {
      return 'Network error. Check your connection and try again.';
    }

    // Fallback generic message
    return 'Authentication failed';
  }

  // Helper method to get token if authenticated
  String? getToken() =>
      state is Authenticated ? (state as Authenticated).token : null;
}
