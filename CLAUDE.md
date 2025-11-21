# CLAUDE.md

This file provides guidance to Claude Code (claude.ai/code) when working with code in this repository.

## Project Overview

JetLagCrew Mobile App is a Flutter-based mobile application (version 1.5.5+19) built with **Clean Architecture** and **BLoC pattern**. The app connects to a WordPress backend with custom plugins (Paid Memberships Pro, Modern Events Calendar) and provides event management, membership features, and map-based discovery.

**Tech Stack:**
- Flutter 3.35.7 / Dart 3.9.2
- State Management: flutter_bloc (BLoC pattern)
- Dependency Injection: get_it
- Routing: go_router
- HTTP Client: dio with retrofit for type-safe APIs
- Secure Storage: flutter_secure_storage
- Analytics: Sentry + PostHog
- Maps: google_maps_flutter

## Architecture

### Clean Architecture (3-Layer Pattern)

Each feature follows a strict 3-layer structure:

```
features/{feature_name}/
├── data/
│   ├── models/          # Data transfer objects (DTOs) with JSON serialization
│   ├── repositories/    # Repository implementations
│   └── sources/
│       ├── local/       # Local data sources (secure storage, cache)
│       └── remote/      # API services using Retrofit
├── domain/
│   ├── entities/        # Business objects (clean, framework-agnostic)
│   ├── repositories/    # Repository abstracts (interfaces)
│   └── usecases/        # Business logic encapsulated in use cases
└── presentation/
    ├── bloc/            # BLoC/Cubit state management
    ├── views/           # Full-page widgets
    └── widgets/         # Reusable UI components
```

**Key Principles:**
- Data layer depends on nothing
- Domain layer depends on nothing (pure Dart)
- Presentation layer depends on domain abstracts only
- Dependency injection flows from data → domain → presentation
- Use cases encapsulate single business operations

### Dependency Injection

**File:** `lib/injected_container.dart`

Uses `get_it` for service locator pattern. Registration order is critical:
1. Common services (Logger, Dio, SecureStorage, InternetConnection)
2. Authentication services (registered early - required by AuthInterceptor)
3. API services (Retrofit instances)
4. Repositories (implementations then abstracts)
5. Use cases
6. BLoCs/Cubits (registered as factories for fresh instances)

**Important:** AuthInterceptor is added to Dio AFTER authentication services are registered to ensure proper dependency resolution.

### State Management

**BLoC Pattern:**
- Use `Bloc` for event-driven state (authentication, data fetching)
- Use `Cubit` for simple state (theme, connection status)
- BLoCs are provided at root level in `main.dart` when needed globally
- Feature-specific BLoCs are provided at feature entry points

**Global BLoCs (in main.dart):**
- `AuthenticationBloc` - manages auth state, route protection
- `CurrentAccountBloc` - user profile data
- `CurrentMembershipBloc` - membership tier/status
- `InternetConnectionCubit` - network connectivity
- `ThemeContrastCubit` - dark theme configuration
- `RemoteSponsorsBloc` - sponsors data (app-wide)
- `MapMarkersCubit` - map markers state

### Routing

**File:** `lib/configs/routes/routes.dart`

- Uses `go_router` with declarative routing
- Route protection via `redirect` callback checking `AuthenticationBloc` state
- Restricted routes (require auth): `/profile`
- Navigation logging via `LoggerNavigationObserver`
- Analytics tracking via `PosthogObserver`

### Network Layer

**Configuration:**
- Base URL configured via `lib/core/constants/endpoints.dart`
- Emulator-aware network config in `lib/core/network/emulator_network_config.dart`

**Dio Interceptors (in order):**
1. `DebugLoggingInterceptor` (debug mode only)
2. `DioCacheInterceptor` (HTTP caching with Hive)
3. `PosthogTrackingInterceptor` (analytics)
4. `RetryInterceptor` (automatic retries on failure)
5. `AuthInterceptor` (JWT token injection, added after DI setup)

**Authentication:**
- JWT tokens stored in `flutter_secure_storage`
- `AuthInterceptor` automatically adds `Authorization: Bearer {token}` header
- Separate Dio instance for auth endpoints (without AuthInterceptor to avoid loops)

### Local Packages

**`packages/business_logic/`**
- Legacy models and services (being phased out)
- Exports WordPress-specific models and utilities

**`packages/widgets/`**
- Reusable UI components:
  - `OptimizedNetworkImage` - cached network images
  - `JetlagButton` - branded button component
  - `ContentCard` - event/content card UI
  - `ParallaxHeaderDelegate` - custom scroll effects

## Common Development Commands

### Build & Run

```bash
# Install dependencies
flutter pub get

# Run on connected device/emulator
flutter run

# Run in release mode
flutter run --release

# Build Android APK (release)
flutter build apk --release

# Build Android App Bundle
flutter build appbundle --release

# Build iOS (requires macOS)
# IMPORTANT: Open ios/Runner.xcworkspace in Xcode first, configure signing
flutter build ios --release

# Build iOS Archive via Xcode (RECOMMENDED for App Store)
cd ios
open Runner.xcworkspace
# In Xcode: Product → Archive
```

### Code Generation

**IMPORTANT:** Run after modifying Retrofit API services or model classes:

```bash
# Generate Retrofit and JSON serialization code
dart run build_runner build

# Clean and rebuild (if having issues)
dart run build_runner build --delete-conflicting-outputs
```

### Testing

```bash
# Run all tests
flutter test

# Run specific test file
flutter test test/widget_test.dart

# Run with coverage
flutter test --coverage
```

### Linting & Formatting

```bash
# Analyze code
flutter analyze

# Format code
dart format .

# Pre-commit hooks (configured via dart_pre_commit)
dart run dart_pre_commit
```

### Assets & Splash Screen

```bash
# Regenerate splash screen (after modifying flutter_native_splash config)
dart run flutter_native_splash:create

# Update app icon (if icon config changes)
flutter pub run flutter_launcher_icons
```

### Package Management

```bash
# Upgrade all packages to latest versions
flutter pub upgrade --major-versions --tighten

# Check for outdated packages
flutter pub outdated
```

## iOS-Specific Notes

### CocoaPods Configuration

**Issue:** CocoaPods warning about custom config is NORMAL for Flutter projects.

```bash
cd ios
pod install
```

**Configuration Files:**
- `ios/Flutter/Debug.xcconfig` → includes `Pods-Runner.debug.xcconfig`
- `ios/Flutter/Release.xcconfig` → includes `Pods-Runner.release.xcconfig`
- `ios/Flutter/Profile.xcconfig` → includes `Pods-Runner.profile.xcconfig`
- Team ID: `C339876H23` configured in all `.xcconfig` files

**IMPORTANT:** Always open `ios/Runner.xcworkspace` (NOT `.xcodeproj`) after running `pod install`.

### Code Signing & Deployment

**See:** `SOLUZIONE_KEYCHAIN.md` and `ios/FIX_COCOAPODS.md`

**Quick Steps:**
1. Open `ios/Runner.xcworkspace` in Xcode
2. Select "Runner" target → "Signing & Capabilities"
3. Team: "JETLAG CREW EVENT MANAGEMENT L.L.C" (C339876H23)
4. Enable "Automatically manage signing"
5. For Release builds: Build Settings → Code Signing Identity → "Apple Distribution"
6. Create archive: Product → Archive
7. When prompted for password, use Mac login password and click "Always"

**Bundle ID:** `com.jetlagcrew.mobile`

### Keychain Issues

If Xcode keeps asking for keychain password:
1. Open Keychain Access app
2. Find "Apple Distribution: JETLAG CREW EVENT MANAGEMENT L.L.C"
3. Double-click → Access Control tab
4. Select "Allow all applications to access this item"
5. Save and enter Mac password

## CI/CD Workflows

**GitHub Actions:**
- `.github/workflows/android.yml` - Android builds on tag/main push, Play Store deployment
- `.github/workflows/ios.yml` - iOS builds and App Store Connect upload
- `.github/workflows/codeql.yml` - Security analysis
- `.github/workflows/dependency-review.yml` - Dependency scanning
- `.github/workflows/scorecard.yml` - OpenSSF security scorecard

**Secrets Required:**
- Android: `ANDROID_RELEASE_KEY`, `ANDROID_RELEASE_KEY_PASSWORD`, `GOOGLE_PLAY_SERVICE_ACCOUNT_JSON`
- iOS: `IOS_CERTIFICATE_BASE64`, `IOS_CERTIFICATE_PASSWORD`, `IOS_PROVISIONING_PROFILE_BASE64`, `KEYCHAIN_PASSWORD`, `IOS_TEAM_ID`, `APP_STORE_CONNECT_API_KEY_ID`, `APP_STORE_CONNECT_ISSUER_ID`, `APP_STORE_CONNECT_API_KEY_P8`

## WordPress Backend Integration

**Backend:** Custom WordPress installation with REST API extensions

**Key Plugins:**
- **JWT Authentication** - Token-based auth (`/wp-json/jwt-auth/v1/token`)
- **Paid Memberships Pro (PMPro)** - Membership tiers and user subscriptions
- **Modern Events Calendar (MEC)** - Event management with shortcodes

**API Endpoints (Retrofit Services):**
- `WpJwtApiService` - Authentication (login, validate, refresh)
- `WpUsersApiService` - User profile data
- `PmproMembershipApiService` - Membership info
- `MecShortcodeApiService` - Event listings (disco, loyalties)
- `WpSponsorsApiService` - Sponsors/partners CPT
- `WpMediaApiService` - WordPress media library
- `BookTableApiService` - Custom table booking endpoint

**Authentication Flow:**
1. User submits credentials → `AuthenticateUseCase`
2. JWT token returned → stored in `SecureStorage` via `JwtLocalService`
3. `AuthInterceptor` adds token to all subsequent requests
4. Token validation on app bootstrap via `ValidateTokenUseCase`
5. On auth state change, `go_router` refreshes routes

**Membership Levels (from `domain/entities/membership_levels.dart`):**
- Maps PMPro membership IDs to app features
- Controls access to premium content/events

## Monitoring & Analytics

**Sentry:**
- DSN configured in `lib/configs/variables.dart`
- Environment: `debug` or `production`
- Trace sampling: 20% (debug), 100% (production)
- Wraps app in `SentryWidget` for error tracking
- Upload debug symbols via `sentry_dart_plugin`

**PostHog:**
- Token/host in `lib/configs/variables.dart`
- Initialized in `main.dart` via `PosthogAnalytics.initialize()`
- Navigation tracking via `PosthogObserver`
- Network request tracking via `PosthogTrackingInterceptor`

## Internationalization

**Location:** `lib/l10n/`

- Uses `flutter_localizations` and `intl`
- Generated files: `lib/l10n/generated/localizations.dart`
- Supported locales configured in pubspec.yaml
- Default locale: English (`en`)
- Fallback: English if device locale unsupported

## Common Patterns

### Adding a New Feature

1. **Create feature structure:**
   ```
   lib/features/my_feature/
   ├── data/models/my_model.dart
   ├── data/repositories/my_repository_impl.dart
   ├── data/sources/remote/my_api_service.dart
   ├── domain/entities/my_entity.dart
   ├── domain/repositories/my_repository.dart
   ├── domain/usecases/my_use_case.dart
   ├── presentation/bloc/my_bloc.dart
   ├── presentation/views/my_view.dart
   └── presentation/widgets/my_widget.dart
   ```

2. **Create Retrofit API service:**
   ```dart
   @RestApi()
   abstract class MyApiService {
     factory MyApiService(Dio dio) = _MyApiService;

     @GET('/wp-json/my-plugin/v1/data')
     Future<HttpResponse<List<MyModel>>> getData();
   }
   ```

3. **Run code generation:** `dart run build_runner build`

4. **Register in DI (`injected_container.dart`):**
   ```dart
   // API Service
   injector.registerSingleton<MyApiService>(MyApiService(injector<Dio>()));

   // Repository
   injector.registerSingleton<MyRepositoryImpl>(MyRepositoryImpl(injector()));
   injector.registerSingleton<MyRepository>(injector<MyRepositoryImpl>());

   // Use Case
   injector.registerSingleton<MyUseCase>(MyUseCase(injector()));

   // BLoC (factory for fresh instances)
   injector.registerFactory<MyBloc>(() => MyBloc(injector<MyUseCase>()));
   ```

5. **Add route in `routes.dart`**

6. **Write tests in `test/my_feature/`**

### Using BLoC in Widgets

```dart
// Provide BLoC at feature entry
BlocProvider<MyBloc>(
  create: (context) => injector<MyBloc>()..add(LoadData()),
  child: MyView(),
)

// Consume in widget
BlocBuilder<MyBloc, MyState>(
  builder: (context, state) {
    if (state is MyLoading) return LoadingIndicator();
    if (state is MyError) return ErrorWidget(state.message);
    if (state is MySuccess) return DataList(state.data);
    return SizedBox.shrink();
  },
)

// Trigger events
context.read<MyBloc>().add(LoadData());
```

### Secure Storage Access

```dart
// Store sensitive data
final storage = injector<SecureStorage>();
await storage.write(key: 'my_key', value: 'sensitive_value');

// Read sensitive data
final value = await storage.read(key: 'my_key');

// Delete
await storage.delete(key: 'my_key');
```

## Debugging

### Enable Verbose Logging

In `lib/injected_container.dart`, Logger is configured globally. Use in any class:

```dart
final logger = injector<Logger>();
logger.d('Debug message');
logger.i('Info message');
logger.w('Warning message');
logger.e('Error message');
```

### Network Debugging

- Debug logging enabled in debug mode via `DebugLoggingInterceptor`
- Check `lib/core/network/debug_logging_interceptor.dart` for request/response logs
- Emulator network config in `lib/core/network/emulator_network_config.dart`

### Common Issues

**Issue:** Retrofit code not generated
**Fix:** Run `dart run build_runner build --delete-conflicting-outputs`

**Issue:** CocoaPods warnings
**Fix:** Normal for Flutter. See "CocoaPods Configuration" section above.

**Issue:** iOS keychain loop
**Fix:** See `SOLUZIONE_KEYCHAIN.md` - use Mac password and click "Always"

**Issue:** "401 Unauthorized" on API calls
**Fix:** Check JWT token validity, ensure `AuthInterceptor` is registered after auth services in DI

**Issue:** Images not loading
**Fix:** Check Dio cache, clear app data, verify internet connection via `InternetConnectionCubit`

## Git Workflow

**Main Branch:** `main`

**Commit Conventions:**
- `feat: description` - new features
- `fix: description` - bug fixes
- `refactor: description` - code refactoring
- `docs: description` - documentation updates
- `chore: description` - maintenance tasks

**Recent Commits:**
- Security improvements and hardening
- iOS provisioning and signing fixes
- Homepage UI updates
