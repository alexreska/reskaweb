# Changelog

All notable changes to this project will be documented in this file.

## [Unreleased]

### Security
- **[CRITICAL]** Removed all hardcoded URLs from codebase
  - Extracted hardcoded JWT API URL from `lib/core/network/auth_interceptor.dart` to `lib/core/constants/endpoints.dart` as `wpJwtApiUrl` constant
  - Consolidated all presentation layer URLs (sign-in, membership card, event validation) to use `jetlagWebsiteBaseUrl` and `jetlagApiUrl` constants
  - Affected files:
    - `lib/features/authentication/presentation/views/sign_in_view.dart`
    - `lib/features/memberships/presentation/views/scan_membership_view.dart`
    - `lib/features/memberships/presentation/widgets/my_passport.dart`
    - `lib/features/booking/presentation/views/scan_ticket_view.dart`
    - `lib/features/events/presentation/views/loyalties/loyalties_list_view.dart`
    - `lib/features/events/presentation/views/loyalties/loyalties_details_view.dart`
  - Added regression test suite (`test/core/network/auth_interceptor_test.dart`) to prevent hardcoded URLs from being reintroduced
  - This fix resolves **[CRITICAL-1]** and **[CRITICAL-3]** from the security audit

- **[CRITICAL]** Replaced all `print()` statements with proper Logger usage
  - Removed `print()` from `lib/core/network/emulator_network_config.dart` (8 occurrences)
  - Removed `print()` from `lib/features/events/data/models/mec_shortcode_event_model.dart` (1 occurrence)
  - All debug logging now uses `injector<Logger>().d()` for debug messages and `injector<Logger>().e()` for errors
  - All logging is properly guarded with `if (kDebugMode)` to prevent execution in production builds
  - This fix resolves **[CRITICAL-2]** from the security audit and improves COST_OPTIMIZER compliance

### Testing Infrastructure
- **[FEATURE]** Established comprehensive mock infrastructure for unit testing
  - Added `mocktail` package (v1.0.4) to dev_dependencies for advanced mocking capabilities
  - Created `test/mocks/` directory structure for organized mock management
  - Implemented `MockJwtLocalService` as the first mock for authentication testing
  - Added comprehensive mock usage examples and validation tests (`test/mocks/mock_infrastructure_test.dart`)
  - Created documentation (`test/mocks/README.md`) with best practices and usage guidelines
  - This resolves **[CRITICAL-5]** from the security audit and enables comprehensive domain layer testing
  - Test coverage increased from 12 tests to 20 tests (+8 mock infrastructure validation tests)

- **[FEATURE]** Initiated Domain Layer Test Coverage
  - Implemented unit tests for `GetBearerTokenUseCase` (`test/features/authentication/domain/usecases/get_bearer_token_use_case_test.dart`) - Enhanced with additional edge cases
  - Implemented unit tests for `AuthenticateUseCase` (`test/features/authentication/domain/usecases/authenticate_use_case_test.dart`)
  - Implemented unit tests for `LogoutUseCase` (`test/features/authentication/domain/usecases/logout_use_case_test.dart`)
  - Validated success and failure scenarios using `MockJwtLocalService`
  - This marks the beginning of resolving **[CRITICAL-4]** (Insufficient Test Coverage)
  - Total test count: 30 tests

### Notes
- All URL constants are now centralized in `lib/core/constants/endpoints.dart` for easier environment switching and maintenance
- Test coverage progression: 1 test → 12 tests → 20 tests → 22 tests → 25 tests → 28 tests → 30 tests
- Debug logging is now production-safe and won't impact performance or costs in release builds
- Mock infrastructure enables testing components in isolation without external dependencies
- Active work on domain layer test implementation ([CRITICAL-4])

## v1.1.1 — 2025-08-26

### Type
- feat: membership-based access control and Google Maps event map
- refactor: scaffold rename and membership API migration
- chore: analytics + token handling tweaks, version bump

### Additions
- Map feature
  - Added Google Maps-based events map view: `lib/features/map/presentation/views/map_view.dart`.
  - Added map styling helper for dark mode: `lib/features/map/presentation/map_style.dart`.
  - Events are displayed as markers with info windows (title + date).

- Membership and access control
  - Introduced `MembershipLevel` enum and helper: `lib/features/memberships/domain/entities/membership_levels.dart`.
  - Replaced numeric membership-ID gating with `MembershipLevel` values.
  - Updated `MembershipOnly` widget to accept levels: `lib/features/memberships/presentation/widgets/membership_only.dart`.
  - Added membership-aware scaffold (renamed):
    `lib/features/memberships/presentation/widgets/membership_scaffold.dart` (was `shell_scaffold.dart`).

- Routing & UI
  - Routes updated to include a Map branch and membership-aware scaffold: `lib/configs/routes/routes.dart`.
  - Home and sponsors/loyalty flows now respect membership level (examples: loyalty sections gated to `MembershipLevel.jetQueen`, partner/convenzioni allowed to `cabinKing` and `jetQueen`).
  - Events list now includes a Map action button to open the map view.

### Notes (behavioral / migration)
- Membership model change
  - Prior code used numeric membership IDs; after this release you must migrate imports/usages to the `MembershipLevel` enum and helper `getMembershipLevelFromId(...)`.
  - Example: replace checks against membership ID `"4"` with `MembershipLevel.jetQueen`.

- Navigation and visibility
  - The bottom navigation is now membership-aware — some destinations may be hidden depending on the user's membership level. Routing includes redirects to prevent access to restricted destinations.

### Deprecations
- Internal rename
  - `ShellScaffold` was renamed to `MembershipAwareShellScaffold` / file moved to
    `lib/features/memberships/presentation/widgets/membership_scaffold.dart`.
  - This is a breaking internal change; update imports accordingly.

### Removals
- No broad public API removals detected beyond the internal rename mentioned above.

### Fixes & Improvements
- Analytics & token handling
  - PostHog configuration: reduced SDK debug logs and tuned flush settings (`flushAt` and `flushInterval`) to reduce noise in production.
  - `JwtLocalService`: returns an empty string when no token is found instead of throwing — prevents unexpected exceptions and simplifies caller handling.
  - `AuthInterceptor`: adjusted event naming to avoid tracking benign missing-token cases as exceptions.

- Map UX
  - Map controls tweaked (compass enabled, toolbar disabled; zoom/location controls adjusted) and map centered on first available event or Rome as fallback.

### Security & Important Notes
- API keys found in commits
  - Commits touched `android/app/src/main/AndroidManifest.xml` and `ios/Runner/AppDelegate.swift` with what appear to be Google Maps API key strings. Do NOT commit real API keys to version control.
  - Replace hard-coded keys with manifest placeholders, environment injection, or CI secret provisioning. Any keys present in the repository have been redacted from this changelog.

### Migration / Upgrade Guide
1. Update imports for the renamed scaffold and map view (`membership_scaffold.dart`, `map_view.dart`).
2. Replace numeric membership-ID checks with `MembershipLevel` and use `getMembershipLevelFromId(...)` where membership data originates.
3. Verify PostHog and JWT behavior in staging due to changed defaults (reduced SDK debug logging, token retrieval returns empty string when absent).
4. Remove any committed API keys and configure platform-specific API keys via secure CI/deployment mechanisms.

### Acknowledgements
- Changes authored by Bernardo Forcillo (see commit history between 2025-08-23 and 2025-08-26).

---

Previous versions: see repository tags or release notes for older entries (v1.0.15 and earlier).
