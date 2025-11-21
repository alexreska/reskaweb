import 'dart:async';

import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:internet_connection_checker_plus/internet_connection_checker_plus.dart';

class InternetConnectionState {}

class NotConnected extends InternetConnectionState {}

class Connected extends InternetConnectionState {}

class InternetLoading extends InternetConnectionState {}

class InternetConnectionCubit extends Cubit<InternetConnectionState> {
  final InternetConnection internetConnection;
  late final StreamSubscription _subscription;
  Timer? _debounceTimer;
  InternetStatus? _lastStatus;

  // Constants for debounce configuration
  static const _connectedDebounceMs =
      0; // No debounce when connected (immediate feedback)
  static const _disconnectedDebounceMs =
      3000; // 3 second debounce when disconnected

  InternetConnectionCubit(this.internetConnection) : super(InternetLoading()) {
    // Initial check for current status
    _checkCurrentStatus();

    // Listen to status changes with debounce
    _subscription =
        internetConnection.onStatusChange.listen(_handleStatusChange);
  }

  // Check the current status immediately when initializing
  Future<void> _checkCurrentStatus() async {
    final isConnected = await internetConnection.hasInternetAccess;
    final status =
        isConnected ? InternetStatus.connected : InternetStatus.disconnected;
    _handleStatusChange(status, immediate: true);
  }

  // Handle status changes with debounce logic
  void _handleStatusChange(InternetStatus status, {bool immediate = false}) {
    // Cancel any pending debounce timer
    _debounceTimer?.cancel();

    // If status hasn't changed, do nothing
    if (_lastStatus == status) return;
    _lastStatus = status;

    // For connected status, emit immediately if requested or use short debounce
    if (status == InternetStatus.connected) {
      if (_debounceTimer != null && _debounceTimer!.isActive) {
        _debounceTimer?.cancel();
      }

      if (immediate) {
        emit(Connected());
      } else {
        _debounceTimer =
            Timer(const Duration(milliseconds: _connectedDebounceMs), () {
          emit(Connected());
        });
      }
    }
    // For disconnected status, use longer debounce to avoid flickering
    else {
      _debounceTimer =
          Timer(const Duration(milliseconds: _disconnectedDebounceMs), () {
        emit(NotConnected());
      });
    }
  }

  @override
  Future<void> close() {
    _debounceTimer?.cancel();
    _subscription.cancel();
    return super.close();
  }
}
