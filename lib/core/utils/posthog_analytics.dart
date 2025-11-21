import 'package:flutter/foundation.dart';
import 'package:posthog_flutter/posthog_flutter.dart';
import 'package:mobile/configs/variables.dart';

class PosthogAnalytics {
  final Posthog _posthog = Posthog();

  static void initialize() async {
    final token = AppSecrets.posthogToken;
    final host = AppSecrets.posthogHost;
    var config = PostHogConfig(token)
      ..debug = false // reduce SDK debug logs
      ..host = host
      ..captureApplicationLifecycleEvents = true
      ..flushAt = kDebugMode ? 1 : 10
      ..flushInterval = const Duration(seconds: 5);
    await Posthog().setup(config);
  }

  Future<void> toggleAnalyticsCollection(bool enabled) {
    if (enabled) {
      return _posthog.enable();
    } else {
      return _posthog.disable();
    }
  }

  Future<void> identifyUser(
      {required String userId,
      required String email,
      String? membershipName,
      int? membershipId}) async {
    if (await _posthog.getDistinctId() == userId) return;
    return _posthog.identify(
      userId: userId,
      userProperties: {
        'email': email,
        if (membershipName != null && membershipName.isNotEmpty)
          'membership_name': membershipName,
        'has_membership': membershipName != null && membershipName.isNotEmpty,
        if (membershipId != null) 'membership_id': membershipId,
      },
    );
  }

  Future<void> resetUser() {
    return _posthog.reset();
  }

  Future<void> trackScreenView(String screenName,
      {Map<String, Object>? properties}) {
    return _posthog.screen(screenName: screenName, properties: properties);
  }

  Future<void> trackEvent(String eventName, {Map<String, Object>? properties}) {
    return _posthog.capture(eventName: eventName, properties: properties);
  }
}
