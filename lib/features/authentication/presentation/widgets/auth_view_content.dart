import 'package:flutter/material.dart';
import 'package:mobile/configs/theme/theme.dart';

/// A simplified content wrapper for authentication forms.
/// Use this inside MinimalWaveBackground for form content only.
class AuthViewContent extends StatelessWidget {
  final List<Widget> children;

  const AuthViewContent({super.key, required this.children});

  @override
  Widget build(BuildContext context) {
    // Apply a local light theme and ensure Material widgets use its surface
    // color by wrapping the content in a Builder -> Material. The Builder
    // ensures Theme.of(context) refers to the Theme we just provided.
    return Theme(
      data: MaterialTheme().light(),
      child: Builder(builder: (context) {
        return Material(
          color: Colors.white,
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: children,
          ),
        );
      }),
    );
  }
}
