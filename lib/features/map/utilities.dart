import 'package:flutter/widgets.dart';
import 'package:go_router/go_router.dart';

void safePush(
  String name,
  String fallbackPath,
  Map<String, String> params,
  BuildContext context,
) {
  try {
    GoRouter.of(context).pushNamed(name, pathParameters: params);
  } catch (_) {
    final path = fallbackPath.replaceAllMapped(
      RegExp(r':(\w+)'),
      (m) => params[m.group(1)] ?? '',
    );
    GoRouter.of(context).push(path);
  }
}
