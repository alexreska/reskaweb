import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

class DoubleTapToExit extends StatefulWidget {
  final Widget child;
  final VoidCallback onSingleTap;
  final VoidCallback? onDoubleTap;
  final Duration doubleTapDelay;

  const DoubleTapToExit({
    super.key,
    this.onDoubleTap,
    required this.child,
    required this.onSingleTap,
    this.doubleTapDelay = const Duration(seconds: 2, milliseconds: 500),
  });

  @override
  State<DoubleTapToExit> createState() => _DoubleTapToExitState();
}

class _DoubleTapToExitState extends State<DoubleTapToExit> {
  DateTime? _lastTapTime;

  Future<bool> _onPopInvoked() async {
    final now = DateTime.now();
    if (_lastTapTime == null ||
        now.difference(_lastTapTime!) > widget.doubleTapDelay) {
      _lastTapTime = now;
      widget.onSingleTap();
      return false; // Don't pop yet
    } else {
      if (widget.onDoubleTap != null) {
        widget.onDoubleTap!();
      } else {
        await SystemNavigator.pop();
      }
      return true; // Allow pop
    }
  }

  @override
  Widget build(BuildContext context) {
    return PopScope(
      canPop: false,
      onPopInvokedWithResult: (didPop, Object? obj) async {
        if (!didPop) {
          final shouldPop = await _onPopInvoked();
          if (shouldPop && context.mounted) {
            Navigator.of(context).maybePop();
          }
        }
      },
      child: widget.child,
    );
  }
}
