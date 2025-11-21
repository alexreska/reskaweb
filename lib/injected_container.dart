import 'dart:io';

import 'package:dio/dio.dart';
import 'package:dio_cache_interceptor/dio_cache_interceptor.dart';
import 'package:get_it/get_it.dart';
import 'package:internet_connection_checker_plus/internet_connection_checker_plus.dart';
import 'package:logger/logger.dart';
import 'package:flutter/foundation.dart';
import 'package:path_provider/path_provider.dart';

import 'package:mobile/core/constants/dio_cache_options.dart';
import 'package:mobile/core/constants/endpoints.dart';
import 'package:mobile/core/network/auth_interceptor.dart';
import 'package:mobile/core/network/posthog_tracking_interceptor.dart';
import 'package:mobile/core/network/emulator_network_config.dart';
import 'package:mobile/core/network/retry_interceptor.dart';
import 'package:mobile/core/network/debug_logging_interceptor.dart';
import 'package:mobile/core/resources/secure_storage.dart';
import 'package:mobile/core/utils/posthog_analytics.dart';

// ACCOUNT
import 'package:mobile/features/account/data/repositories/wp_user_repository_impl.dart';
import 'package:mobile/features/account/data/sources/remote/wp_users_api_service.dart';
import 'package:mobile/features/account/domain/repositories/wp_user_repository.dart';
import 'package:mobile/features/account/domain/usecases/get_current_user_use_case.dart';
import 'package:mobile/features/account/presentation/bloc/current_account/current_account_bloc.dart';

// AUTH
import 'package:mobile/features/authentication/data/repositories/authentication_repository_impl.dart';
import 'package:mobile/features/authentication/data/source/local/jwt_local_service.dart';
import 'package:mobile/features/authentication/data/source/remote/wp_jwt_api_service.dart';
import 'package:mobile/features/authentication/domain/repositories/authentication_repository.dart';
import 'package:mobile/features/authentication/domain/usecases/authenticate_use_case.dart';
import 'package:mobile/features/authentication/domain/usecases/get_bearer_token_use_case.dart';
import 'package:mobile/features/authentication/domain/usecases/logout_use_case.dart';
import 'package:mobile/features/authentication/domain/usecases/validate_token_use_case.dart';
import 'package:mobile/features/authentication/presentation/bloc/authentication/authentication_bloc.dart';

// EVENTS
import 'package:mobile/features/events/data/sources/remote/mec_shortcode_api_service.dart';
import 'package:mobile/features/events/data/repositories/mec_shortcode_events_repository_impl.dart';
import 'package:mobile/features/events/domain/usecases/get_mec_short_code_events_use_case.dart';
import 'package:mobile/features/events/presentation/bloc/disco/remote_disco_mec_events_bloc.dart';
import 'package:mobile/features/events/presentation/bloc/loyalties/remote_loyalties_mec_events_bloc.dart';

// DISCO TABLE BOOKING
import 'package:mobile/features/events/data/sources/remote/book_table_api_service.dart';
import 'package:mobile/features/events/data/repositories/book_table_repository_impl.dart';
import 'package:mobile/features/events/domain/repositories/book_table_repository.dart';
import 'package:mobile/features/events/domain/usecases/book_table_use_case.dart';
import 'package:mobile/features/events/presentation/bloc/book_table/book_table_bloc.dart';

// MEDIA
import 'package:mobile/features/media/data/sources/remote/wp_media_api_service.dart';

// MEMBERSHIPS
import 'package:mobile/features/memberships/data/repositories/pmpro_membership_repository_impl.dart';
import 'package:mobile/features/memberships/data/sources/remote/pmpro_membership_api_service.dart';
import 'package:mobile/features/memberships/presentation/bloc/current_account/current_membership_bloc.dart';

// SPONSORS & MAP
import 'package:mobile/features/sponsors/data/repositories/sponsors_repository_impl.dart';
import 'package:mobile/features/sponsors/data/sources/remote/wp_sponsors_api_service.dart';
import 'package:mobile/features/sponsors/domain/usecases/get_sponsors_use_cases.dart';
import 'package:mobile/features/sponsors/presentation/bloc/sponsors/remote/remote_sponsors_bloc.dart';

import 'package:mobile/features/map/domain/usecase/get_markers_from_membership.dart';
import 'package:mobile/features/map/presentation/bloc/map_markers_cubit.dart';

// BOOKING FEATURE (JetQueen dinners)
import 'package:mobile/features/booking/data/sources/remote/bookings_api_service.dart';
import 'package:mobile/features/booking/data/repositories/bookings_repository_impl.dart';
import 'package:mobile/features/booking/domain/repositories/bookings_repository.dart';
import 'package:mobile/features/booking/domain/usecases/get_my_bookings_usecase.dart';
import 'package:mobile/features/booking/domain/usecases/create_booking_usecase.dart';
import 'package:mobile/features/booking/domain/usecases/cancel_booking_usecase.dart';
import 'package:mobile/features/booking/presentation/cubit/booking_cubit.dart';

final injector = GetIt.instance;

Future<void> initializeDependencies() async {
  // -------------------------
  // COMMON SERVICES
  // -------------------------
  injector.registerSingleton<Directory>(await getTemporaryDirectory());
  injector.registerSingleton<Logger>(Logger());

  injector.registerSingleton<InternetConnection>(
    InternetConnection.createInstance(
      checkInterval: const Duration(seconds: 10),
      customCheckOptions: [
        InternetCheckOption(
          uri: Uri.parse("$baseUrl/wp-json/"),
          timeout: const Duration(seconds: 15),
        ),
        InternetCheckOption(
          uri: Uri.parse("https://httpbin.org/status/200"),
          timeout: const Duration(seconds: 10),
        ),
        InternetCheckOption(
          uri: Uri.parse("https://connectivitycheck.gstatic.com/generate_204"),
          timeout: const Duration(seconds: 10),
        ),
      ],
    ),
  );

  injector.registerSingleton<PosthogAnalytics>(PosthogAnalytics());

  // -------------------------
  // DIO
  // -------------------------
  injector.registerSingleton<Dio>(
    Dio(
        EmulatorNetworkConfig.getDioOptions().copyWith(
          baseUrl: "https://jetlagcrew.com/wp-json/jetlag/v1/",
        ),
      )
      ..interceptors.addAll([
        if (kDebugMode) DebugLoggingInterceptor(),
        DioCacheInterceptor(options: baseCacheOptions),
        PosthogTrackingInterceptor(injector<PosthogAnalytics>()),
      ]),
  );

  injector<Dio>().interceptors.add(RetryInterceptor(injector<Dio>()));

  injector.registerSingleton<SecureStorage>(SecureStorage());

  // -------------------------
  // AUTHENTICATION
  // -------------------------
  injector.registerSingleton<JwtLocalService>(
    JwtLocalService(secureStorage: injector<SecureStorage>()),
  );

  final authDio = Dio(EmulatorNetworkConfig.getDioOptions())
    ..interceptors.addAll([
      if (kDebugMode) DebugLoggingInterceptor(),
      PosthogTrackingInterceptor(injector<PosthogAnalytics>()),
    ]);

  injector.registerSingleton<WpJwtApiService>(WpJwtApiService(authDio));

  injector.registerSingleton<AuthenticationRepositoryImpl>(
    AuthenticationRepositoryImpl(
      jwtLocalService: injector<JwtLocalService>(),
      wpJwtApiService: injector<WpJwtApiService>(),
    ),
  );

  injector.registerSingleton<AuthenticationRepository>(
    injector<AuthenticationRepositoryImpl>(),
  );

  injector.registerSingleton<AuthenticateUseCase>(
    AuthenticateUseCase(injector<AuthenticationRepository>()),
  );

  injector.registerSingleton<GetBearerTokenUseCase>(
    GetBearerTokenUseCase(injector<AuthenticationRepository>()),
  );

  injector.registerSingleton<LogoutUseCase>(
    LogoutUseCase(injector<AuthenticationRepository>()),
  );

  injector.registerSingleton<ValidateTokenUseCase>(
    ValidateTokenUseCase(injector<AuthenticationRepository>()),
  );

  injector.registerSingleton<AuthInterceptor>(
    AuthInterceptor(injector<JwtLocalService>()),
  );

  injector<Dio>().interceptors.add(injector<AuthInterceptor>());

  injector.registerFactory<AuthenticationBloc>(
    () => AuthenticationBloc(
      authenticateUseCase: injector<AuthenticateUseCase>(),
      getBearerTokenUseCase: injector<GetBearerTokenUseCase>(),
      logoutUseCase: injector<LogoutUseCase>(),
      validateTokenUseCase: injector<ValidateTokenUseCase>(),
    ),
  );

  // -------------------------
  // MEDIA
  // -------------------------
  injector.registerSingleton<WpMediaApiService>(
    WpMediaApiService(injector<Dio>()),
  );

  // -------------------------
  // SPONSORS
  // -------------------------
  injector.registerSingleton<WpSponsorsApiService>(
    WpSponsorsApiService(injector<Dio>()),
  );

  injector.registerSingleton<SponsorsRepositoryImpl>(
    SponsorsRepositoryImpl(
      wpMediaApiService: injector<WpMediaApiService>(),
      wpSponsorsApiService: injector<WpSponsorsApiService>(),
    ),
  );

  injector.registerSingleton<GetSponsorsUseCases>(
    GetSponsorsUseCases(injector<SponsorsRepositoryImpl>()),
  );

  injector.registerFactory<RemoteSponsorsBloc>(
    () => RemoteSponsorsBloc(injector<GetSponsorsUseCases>()),
  );

  // -------------------------
  // EVENTS
  // -------------------------
  injector.registerSingleton<MecShortcodeApiService>(
    MecShortcodeApiService(injector<Dio>()),
  );

  injector.registerSingleton<MecShortcodeEventsRepositoryImpl>(
    MecShortcodeEventsRepositoryImpl(injector<MecShortcodeApiService>()),
  );

  injector.registerSingleton<GetMecShortcodeEventsUseCase>(
    GetMecShortcodeEventsUseCase(injector<MecShortcodeEventsRepositoryImpl>()),
  );

  injector.registerFactory<RemoteLoyaltiesMecEventsBloc>(
    () => RemoteLoyaltiesMecEventsBloc(
      getMecShortcodeEvents: injector<GetMecShortcodeEventsUseCase>(),
    ),
  );

  injector.registerFactory<RemoteDiscoMecEventsBloc>(
    () => RemoteDiscoMecEventsBloc(
      getMecShortcodeEvents: injector<GetMecShortcodeEventsUseCase>(),
    ),
  );

  // -------------------------
  // MAP MARKERS
  // -------------------------
  injector.registerSingleton<GetMarkersFromMembershipUseCase>(
    GetMarkersFromMembershipUseCase(
      injector<GetMecShortcodeEventsUseCase>(),
      injector<GetSponsorsUseCases>(),
    ),
  );

  injector.registerFactory<MapMarkersCubit>(
    () => MapMarkersCubit(injector<GetMarkersFromMembershipUseCase>()),
  );

  // -------------------------
  // DISCO TABLE BOOKING
  // -------------------------
  injector.registerSingleton<BookTableApiService>(
    BookTableApiService(injector<Dio>()),
  );

  injector.registerSingleton<BookTableRepositoryImpl>(
    BookTableRepositoryImpl(apiService: injector<BookTableApiService>()),
  );

  injector.registerSingleton<BookTableRepository>(
    injector<BookTableRepositoryImpl>(),
  );

  injector.registerSingleton<BookTableUseCase>(
    BookTableUseCase(injector<BookTableRepository>()),
  );

  injector.registerFactory<BookTableBloc>(
    () => BookTableBloc(bookTableUseCase: injector<BookTableUseCase>()),
  );

  // -------------------------
  // BOOKING FEATURE (JetQueen dinners)
  // -------------------------

  injector.registerSingleton<BookingsApiService>(
    BookingsApiService(injector<Dio>()),
  );

  injector.registerSingleton<BookingsRepositoryImpl>(
    BookingsRepositoryImpl(injector<BookingsApiService>()),
  );

  injector.registerSingleton<BookingsRepository>(
    injector<BookingsRepositoryImpl>(),
  );

  injector.registerSingleton<GetMyBookingsUseCase>(
    GetMyBookingsUseCase(injector<BookingsRepository>()),
  );

  injector.registerSingleton<CreateBookingUseCase>(
    CreateBookingUseCase(injector<BookingsRepository>()),
  );

  injector.registerSingleton<CancelBookingUseCase>(
    CancelBookingUseCase(injector<BookingsRepository>()),
  );

  injector.registerFactory<BookingCubit>(
    () => BookingCubit(
      getMyBookingsUseCase: injector<GetMyBookingsUseCase>(),
      createBookingUseCase: injector<CreateBookingUseCase>(),
      cancelBookingUseCase: injector<CancelBookingUseCase>(),
    ),
  );

  // -------------------------
  // CURRENT USER
  // -------------------------
  injector.registerSingleton<WpUsersApiService>(
    WpUsersApiService(injector<Dio>()),
  );

  injector.registerSingleton<WpUserRepositoryImpl>(
    WpUserRepositoryImpl(wpUsersApiService: injector<WpUsersApiService>()),
  );

  injector.registerSingleton<WpUserRepository>(
    injector<WpUserRepositoryImpl>(),
  );

  injector.registerSingleton<GetCurrentUserUseCase>(
    GetCurrentUserUseCase(injector<WpUserRepository>()),
  );

  injector.registerFactory<CurrentAccountBloc>(
    () => CurrentAccountBloc(
      getCurrentUserUseCase: injector<GetCurrentUserUseCase>(),
    ),
  );

  // -------------------------
  // CURRENT MEMBERSHIP
  // -------------------------
  injector.registerSingleton<PmproMembershipApiService>(
    PmproMembershipApiService(injector<Dio>()),
  );

  injector.registerSingleton<PmproMembershipRepositoryImpl>(
    PmproMembershipRepositoryImpl(
      pmproMembershipApiService: injector<PmproMembershipApiService>(),
    ),
  );

  injector.registerFactory<CurrentMembershipBloc>(
    () => CurrentMembershipBloc(
      repository: injector<PmproMembershipRepositoryImpl>(),
    ),
  );
}
