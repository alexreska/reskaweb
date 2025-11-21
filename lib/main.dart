import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:mobile/features/map/presentation/bloc/map_markers_cubit.dart';
import 'package:mobile/features/sponsors/presentation/bloc/sponsors/remote/remote_sponsors_bloc.dart';
import 'package:mobile/features/sponsors/presentation/bloc/sponsors/remote/remote_sponsors_event.dart';
import 'package:posthog_flutter/posthog_flutter.dart';
import 'package:flutter_native_splash/flutter_native_splash.dart';
import 'package:go_router/go_router.dart';
import 'package:logger/logger.dart';
import 'package:mobile/configs/errors/error_context_provider.dart';
import 'package:mobile/configs/observers/logger_navigation_observer.dart';
import 'package:mobile/core/resources/stream_to_listenable.dart';
import 'package:mobile/core/utils/posthog_analytics.dart';
import 'package:mobile/features/account/presentation/bloc/current_account/current_account_bloc.dart';
import 'package:mobile/features/authentication/presentation/bloc/authentication/authentication_bloc.dart';
import 'package:mobile/features/authentication/presentation/bloc/authentication/authentication_events.dart';
import 'package:mobile/features/authentication/presentation/bloc/authentication/authentication_states.dart';
import 'package:mobile/features/events/presentation/bloc/disco/remote_disco_mec_events_bloc.dart';
import 'package:mobile/features/memberships/presentation/bloc/current_account/current_membership_bloc.dart';
import 'package:mobile/features/scaffold/presentation/bloc/internet/internet_connection_cubit.dart';
import 'package:mobile/features/scaffold/presentation/bloc/theme/theme_contrast_cubit.dart';
import 'package:mobile/features/events/presentation/bloc/loyalties/remote_loyalties_mec_events_bloc.dart';
import 'package:mobile/features/events/presentation/bloc/events/remote/remote_mec_events_event.dart';
import 'package:mobile/injected_container.dart';
import 'package:mobile/configs/routes/routes.dart';
import 'package:flutter_web_plugins/url_strategy.dart';
import 'package:mobile/l10n/generated/localizations.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:sentry_flutter/sentry_flutter.dart';
import 'package:mobile/configs/variables.dart';

/// Global navigator key for accessing the Navigator state from anywhere in the app
final GlobalKey<NavigatorState> navigatorKey = GlobalKey<NavigatorState>();

Future<void> main() async {
  // Ensure Flutter binding is initialized
  WidgetsBinding widgetsBinding = SentryWidgetsFlutterBinding.ensureInitialized();
  // Reduce image memory pressure in debug to avoid ImageReader buffer warnings
  if (kDebugMode) {
    PaintingBinding.instance.imageCache.maximumSize = 100; // default ~1000
    PaintingBinding.instance.imageCache.maximumSizeBytes = 50 << 20; // 50 MB
  }
  // make navigation bar transparent
  SystemChrome.setSystemUIOverlayStyle(
    const SystemUiOverlayStyle(
      systemNavigationBarColor: Colors.transparent,
    ),
  );
  PosthogAnalytics.initialize();
  // make flutter draw behind navigation bar
  SystemChrome.setEnabledSystemUIMode(SystemUiMode.edgeToEdge);
  // Preserve splash screen while initialization completes
  FlutterNativeSplash.preserve(widgetsBinding: widgetsBinding);
  // Initialize dependency injection
  await initializeDependencies();
  // Use path URL strategy for web (removes # from URLs)
  usePathUrlStrategy();
  // Artificial delay to show splash screen
  await Future.delayed(const Duration(milliseconds: 1500));
  // Remove splash screen after initialization is complete
  FlutterNativeSplash.remove();
  // Decide whether to start Sentry (avoid noisy parse error when DSN is blank)
  final sentryDsn = AppSecrets.sentryDsn.trim();
  if (sentryDsn.isEmpty) {
    // Sentry disabled – run app normally
    if (kDebugMode) {
      Logger().w('Sentry disabled: empty DSN (skipping initialization).');
    }
    runApp(const RootNode());
    return;
  }

  await SentryFlutter.init(
    (options) {
      options.dsn = sentryDsn; // use same DSN in all builds; control sampling instead
      options.environment = kDebugMode ? 'debug' : 'production';
      options.enableAutoSessionTracking = true;
      options.tracesSampleRate = kDebugMode ? 0.2 : 1.0;
      options.sendDefaultPii = false;
      options.attachStacktrace = true;
    },
    appRunner: () => runApp(SentryWidget(child: const RootNode())),
  );
}

class RootNode extends StatelessWidget {
  const RootNode({super.key});

  @override
  Widget build(BuildContext context) {
    return MultiBlocProvider(
      providers: [
        BlocProvider<InternetConnectionCubit>(
          create: (context) => InternetConnectionCubit(injector()),
        ),
        BlocProvider<ThemeContrastCubit>(
          create: (context) => ThemeContrastCubit(),
        ),
        BlocProvider<RemoteDiscoMecEventsBloc>(
          create: (context) => injector()..add(const GetMecShortcodeEvents()),
        ),
        BlocProvider<RemoteLoyaltiesMecEventsBloc>(
          create: (context) => injector()..add(const GetMecShortcodeEvents()),
        ),
        // Set up the CurrentMembershipBloc
        BlocProvider<CurrentMembershipBloc>(
          create: (context) {
            final bloc = injector<CurrentMembershipBloc>();
            injector<Logger>().i('Creating CurrentMembershipBloc');
            return bloc;
          },
          // Create the bloc immediately (not lazily)
          lazy: false,
        ),
        // Set up the CurrentAccountBloc
        BlocProvider<CurrentAccountBloc>(
          create: (context) {
            final bloc = injector<CurrentAccountBloc>();
            injector<Logger>().i('Creating CurrentAccountBloc');
            return bloc;
          },
          // Create the bloc immediately (not lazily)
          lazy: false,
        ),
        // Set up the AuthenticationBloc and trigger the bootstrap event
        BlocProvider<AuthenticationBloc>(
          create: (context) {
            final bloc = injector<AuthenticationBloc>();
            injector<Logger>().i('Creating AuthenticationBloc');
            // Initialize authentication state on app start
            bloc.add(const AppBootstrap());
            return bloc;
          },
          // Create the bloc immediately (not lazily)
          lazy: false,
        ),
        BlocProvider<RemoteSponsorsBloc>(
          create: (context) {
            final bloc = injector<RemoteSponsorsBloc>();
            injector<Logger>().i('Creating RemoteSponsorsBloc');
            // Fetch sponsors data on app start
            bloc.add(const FetchRemoteSponsors());
            return bloc;
          },
          // Create the bloc immediately (not lazily)
          lazy: false,
        ),
        BlocProvider<MapMarkersCubit>(
          create: (context) => injector<MapMarkersCubit>(),
        ),
      ],
      child: const RootApp(),
    );
  }
}

class RootApp extends StatefulWidget {
  const RootApp({super.key});

  @override
  State<RootApp> createState() => _RootAppState();
}

class _RootAppState extends State<RootApp> {
  late GoRouter _router;

  @override
  void initState() {
    super.initState();

    // Configure the application router
    _router = GoRouter(
      navigatorKey: navigatorKey,
      initialLocation: '/',
      routes: routes(context),
      // Add custom navigation observer for logging
      observers: [
        LoggerNavigationObserver(injector<Logger>()),
        PosthogObserver()
      ],
      // Listen for authentication state changes to refresh routing
      refreshListenable: StreamToListenable([
        BlocProvider.of<AuthenticationBloc>(context).stream,
      ]),
      // Handle route protection based on authentication state
      redirect: (context, state) {
        final isAuthenticated =
            BlocProvider.of<AuthenticationBloc>(context, listen: false).state
                is Authenticated;
        final restrictedRoutes = ['/profile'];
        bool isRestricted = restrictedRoutes.any(
          (element) => state.uri.path.contains(element),
        );
        Logger().d(
          'The current route is: ${state.uri.path}\nRThe users is ${isAuthenticated ? "authenticated" : "unauthenticated"}\nThe route is ${isRestricted ? "restricted" : "not restricted"}',
        );
        if (isAuthenticated == false && isRestricted) {
          Logger().d('Redirecting to /sign-in');
          return '/sign-in';
        }
        return null;
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    final themeProvider = context.read<ThemeContrastCubit>();
    return MaterialApp.router(
      title: 'Jetlag Crew',
      routerConfig: _router,
      theme: themeProvider.getDarkTheme(),
      darkTheme: themeProvider.getDarkTheme(),
      // Configure internationalization
      supportedLocales: AppLocalizations.supportedLocales,
      localizationsDelegates: AppLocalizations.localizationsDelegates,
      // Set the initial locale to English
      locale: const Locale('en'),
      // Add locale resolution callback to ensure English is used as fallback
      localeResolutionCallback: (locale, supportedLocales) {
        // If the locale is null, use English
        if (locale == null) {
          return const Locale('en');
        }

        // Check if the locale is supported
        for (final supportedLocale in supportedLocales) {
          if (supportedLocale.languageCode == locale.languageCode) {
            return supportedLocale;
          }
        }

        // If the locale is not supported, use English as fallback
        return const Locale('en');
      },
      // Wrap the entire app with our ErrorContextProvider
      builder: (context, child) {
        return ErrorContextProvider(
          child: child ?? const SizedBox.shrink(),
        );
      },
    );
  }
}
