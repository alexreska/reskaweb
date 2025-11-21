import 'package:flutter/material.dart';
import 'package:mobile/configs/errors/errors.dart';

/// A widget that provides the BuildContext to the ErrorFactory
/// This ensures that error messages are properly localized
class ErrorContextProvider extends StatefulWidget {
  final Widget child;

  const ErrorContextProvider({
    super.key,
    required this.child,
  });

  @override
  State<ErrorContextProvider> createState() => _ErrorContextProviderState();
}

class _ErrorContextProviderState extends State<ErrorContextProvider> {
  @override
  Widget build(BuildContext context) {
    // Set the context in the ErrorFactory for localization
    ErrorFactory.setContext(context);
    
    return widget.child;
  }
}