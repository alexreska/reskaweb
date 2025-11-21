import 'dart:async';
import 'package:flutter/foundation.dart';

class StreamToListenable extends ChangeNotifier {
  final List<StreamSubscription> subscriptions = [];

  /// Creates a [StreamToListenable] instance that listens to the provided streams.
  ///
  /// Each stream is converted to a broadcast stream if it is not already one,
  /// and a subscription is created to listen for events. When an event is received,
  /// [notifyListeners] is called to update listeners.
  StreamToListenable(List<Stream> streams) {
    // subscriptions is already initialized
    for (var e in streams) {
      var s =
          (e.isBroadcast ? e : e.asBroadcastStream()).listen(_onEventReceived);
      subscriptions.add(s);
    }
    // notifyListeners() removed as it is unconventional in the constructor
  }

  @override
  void dispose() {
    Future.wait(subscriptions.map((e) => e.cancel()));
    super.dispose();
  }

  void _onEventReceived(dynamic event) => notifyListeners();
}
