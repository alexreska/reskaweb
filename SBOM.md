# Software Bill of Materials (SBOM)

**Project**: JetLagCrew Mobile Application
**Version**: 1.5.6+21
**Last Updated**: 2025-11-08
**SBOM Format**: CycloneDX-like (Human-Readable)

---

## 1. Project Ownership

**Organization**: BadWeb - Digital Consulting Collective
**Client**: JETLAG CREW EVENT MANAGEMENT L.L.C
**License**: MIT License
**Repository**: https://github.com/jetlagcrew/mobile (Private)

---

## 2. Core Development Team

### Human Contributors

| Name | Role | Responsibilities |
|------|------|------------------|
| **Giuseppe Liuzzi** | CTO & DevSecOps | Technical Leadership, CI/CD, Security, Infrastructure |
| **Bernardo Forcillo** | Developer | Feature Development, Implementation |
| **Alex Reska** | Product Owner | Product Strategy, Requirements, UI/UX Direction |

### AI/Automated Contributors

| Tool | Version | Purpose | Usage Scope |
|------|---------|---------|-------------|
| **Claude Code** | Sonnet 4.5 (claude-sonnet-4-5-20250929) | Code generation, refactoring, documentation | Architecture design, bug fixes, security improvements, documentation |
| **GitHub Copilot** | N/A | Code completion | (If used - specify) |
| **Dependabot** | GitHub Native | Dependency updates | Automated security patches |

---

## 3. Technology Stack

### Core Framework
- **Flutter**: 3.35.7
- **Dart SDK**: 3.9.2
- **Platform**: iOS 12.0+, Android 5.0+ (API 21+)

### State Management
- **flutter_bloc**: 9.1.1 - BLoC pattern implementation
- **equatable**: 2.0.7 - Value equality

### Dependency Injection
- **get_it**: 8.2.0 - Service locator
- **injectable**: 2.5.2 - Code generation for DI

### Networking
- **dio**: 5.9.0 - HTTP client
- **retrofit**: 4.7.3 - Type-safe REST client
- **http**: 1.5.0 - Basic HTTP
- **dio_cache_interceptor**: 4.0.5 - HTTP caching

### Storage
- **flutter_secure_storage**: 9.2.4 - Encrypted key-value storage
- **hive**: 2.2.3 - NoSQL database
- **path_provider**: 2.1.5 - File system paths

### Navigation
- **go_router**: 17.0.0 - Declarative routing

### UI/UX Libraries
- **google_fonts**: 6.3.2 - Custom fonts
- **flutter_svg**: 2.2.1 - SVG rendering
- **flutter_staggered_animations**: 1.1.1 - Animations
- **qr_flutter**: 4.1.0 - QR code generation
- **flutter_html**: 3.0.0 - HTML rendering
- **google_maps_flutter**: 2.13.1 - Maps integration

### Monitoring & Analytics
- **sentry_flutter**: 8.14.2 - Error tracking
- **posthog_flutter**: 5.9.0 - Product analytics

### Utilities
- **logger**: 2.6.2 - Logging
- **intl**: 0.20.2 - Internationalization
- **package_info_plus**: 9.0.0 - App metadata
- **url_launcher**: 6.3.2 - External URLs
- **maps_launcher**: 3.0.0+1 - Map apps integration
- **internet_connection_checker_plus**: 2.9.0 - Connectivity check

### Development Tools
- **build_runner**: 2.10.1 - Code generation
- **retrofit_generator**: 10.1.0 - Retrofit codegen
- **mockito**: 5.5.1 - Testing mocks
- **flutter_lints**: 6.0.0 - Linting rules
- **dart_pre_commit**: 6.0.0 - Pre-commit hooks
- **sentry_dart_plugin**: 3.1.1 - Sentry integration

---

## 4. Backend Integration

### WordPress REST API
- **Base URL**: Configured via environment
- **Authentication**: JWT (wp-json/jwt-auth/v1/token)
- **Custom Endpoints**:
  - Paid Memberships Pro (PMPro) API
  - Modern Events Calendar (MEC) API
  - Custom table booking endpoint
  - Sponsors/Partners CPT

---

## 5. Third-Party Services

### Cloud Services
| Service | Purpose | Data Processed |
|---------|---------|----------------|
| **Sentry** | Error tracking | Stack traces, user IDs, device info |
| **PostHog** | Product analytics | User interactions, feature usage |
| **Google Maps** | Location services | GPS coordinates, map tiles |

### App Stores
- **Google Play Store** (com.jetlagcrew.mobile)
- **Apple App Store** (Bundle ID: com.jetlagcrew.mobile)

---

## 6. Security Tools & Practices

### Static Analysis
- **CodeQL** - GitHub native, JavaScript/TypeScript analysis
- **flutter analyze** - Dart linter
- **OSSF Scorecard** - Supply chain security

### Dependency Management
- **Dependabot** - Automated security updates
- **Dependency Review** - PR-based vulnerability checks

### Secrets Management
- **GitHub Secrets** - CI/CD credentials
- **flutter_secure_storage** - Runtime secrets (JWT tokens)

### Code Signing
- **Android**: Upload keystore (release-keystore.jks)
- **iOS**: Apple Distribution Certificate + Provisioning Profile

---

## 7. CI/CD Pipeline

### GitHub Actions Workflows

| Workflow | Trigger | Purpose |
|----------|---------|---------|
| **android.yml** | Push to main, tags, manual | Build APK/AAB, deploy to Play Store |
| **ios.yml** | Push to main, manual | Build IPA, deploy to App Store |
| **codeql.yml** | Push, PR, weekly | Security scanning |
| **dependency-review.yml** | Pull requests | Dependency vulnerability checks |
| **scorecard.yml** | Push, weekly | Supply chain security audit |

### Build Artifacts
- **APK**: Direct install (jetlag_mobile_{version}.apk)
- **AAB**: Play Store distribution (jetlag_mobile_{version}.aab)
- **IPA**: App Store distribution
- **Mapping Files**: ProGuard/R8 deobfuscation maps

---

## 8. Development Environment

### Recommended Setup
- **IDE**: VSCode with Flutter/Dart extensions, Android Studio
- **Xcode**: 15.0+ (for iOS builds)
- **Java**: JDK 17 (Temurin distribution)
- **CocoaPods**: Latest (for iOS dependencies)

### Local Development
```bash
# Setup
flutter pub get
cd ios && pod install && cd ..

# Run
flutter run --debug  # Development
flutter run --release  # Production testing

# Build
flutter build apk --release
flutter build ipa --release
```

---

## 9. Data Privacy & Compliance

### Data Collection
- **User Authentication**: Email, phone number, membership ID
- **Analytics**: Anonymized usage patterns, feature interactions
- **Error Tracking**: Stack traces, device metadata (anonymized)
- **Location**: GPS coordinates for event discovery (optional, user-granted)

### Data Storage
- **Local**: Encrypted via flutter_secure_storage (JWT tokens)
- **Remote**: WordPress backend (HTTPS, JWT auth)
- **Cache**: Hive database (event data, sponsors)

### Compliance
- **GDPR**: User data deletion via WordPress admin
- **Privacy Policy**: Embedded in app settings
- **Terms of Service**: Accepted on registration

---

## 10. Known Vulnerabilities

**Last Scan**: 2025-11-08
**Status**: ✅ No known vulnerabilities

As reported by:
- Dependabot
- OSSF Scorecard
- CodeQL

---

## 11. License Attributions

### Direct Dependencies
All dependencies are listed in `pubspec.yaml` with their respective licenses:
- MIT License: Most Flutter packages
- BSD License: Dart SDK, some Google packages
- Apache 2.0: Some Android-related libraries

### Transitive Dependencies
Full dependency tree available via:
```bash
flutter pub deps --style=compact
```

---

## 12. Build Reproducibility

### Version Pinning
- Flutter SDK: Pinned in `.github/workflows/*.yml`
- Dart packages: Locked in `pubspec.lock`
- GitHub Actions: Semantic versioning (e.g., @v4)
  - ⚠️ TODO: Pin by commit SHA for OSSF compliance

### Build Environment
- **Android**: ubuntu-latest, JDK 17
- **iOS**: macos-latest, Xcode 15+

---

## 13. Contribution Guidelines

### Code Review Process
1. Create feature branch from `main`
2. Implement changes following Clean Architecture
3. Run tests: `flutter test`
4. Run analyzer: `flutter analyze`
5. Create Pull Request
6. Require 1+ approval from core team
7. CI checks must pass (CodeQL, build, tests)
8. Merge to `main`

### Commit Convention
```
feat: new feature
fix: bug fix
refactor: code restructuring
docs: documentation updates
chore: maintenance tasks
security: security improvements
```

---

## 14. Change Log

### v1.5.6+21 (2025-11-08)
- Security: Added LICENSE file (MIT)
- Security: Fixed GitHub Actions token permissions
- Security: Added SBOM documentation
- Chore: Bumped version code for Play Store compliance
- Fix: Accessibility improvements (touch targets, semantic labels)
- Fix: UI/UX improvements (fonts, layouts, overflow fixes)

### v1.5.5+19 (2025-11-07)
- Feature: New bottom navigation bar
- Fix: Restored authentication flow BlocListeners
- Fix: Multiple UI/UX improvements
- Security: Added SECURITY.md policy

---

## 15. Contact & Support

**Security Issues**: Report to Giuseppe Liuzzi (CTO & DevSecOps)
**Feature Requests**: Contact Alex Reska (Product Owner)
**Technical Support**: Contact Bernardo Forcillo (Developer)
**Bug Reports**: GitHub Issues (private repository)

---

## 16. Verification

This SBOM can be verified against:
- `pubspec.yaml` - Dart dependencies
- `pubspec.lock` - Locked versions
- `.github/workflows/*.yml` - CI/CD configuration
- `LICENSE` - Project license
- `SECURITY.md` - Security policy

**Generated by**: Claude Code (Anthropic)
**Reviewed by**: Giuseppe Liuzzi (DevSecOps)
**Next Review**: 2025-12-08 (Monthly)
