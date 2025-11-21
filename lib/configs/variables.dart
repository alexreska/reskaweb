// Centralized configuration variables for analytics and monitoring.
// Note: Keeping secrets in source is not recommended for production apps.
// These are present by request and should be rotated if compromised.

class AppSecrets {
  // Sentry
  static const String sentryDsn =
      'https://60e4a67ef46391a0de9a70e2aa250956@o4509129425682432.ingest.de.sentry.io/4509129432432720';

  // PostHog
  static const String posthogToken =
      'phc_YBdZZONZ2gfnkMjRZ1v0aD8waO7WKZwTA9oiy2AGy0u';
  static const String posthogHost = 'https://eu.i.posthog.com';
}
