import 'package:flutter/widgets.dart';
import 'package:logger/logger.dart';

class LoggerNavigationObserver  extends NavigatorObserver {
  final Logger logger;

  LoggerNavigationObserver(this.logger);
  
  @override
  void didPush(Route<dynamic> route, Route<dynamic>? previousRoute) {
    logger.t('didPush: ${route.settings.name}');
  }

  @override
  void didPop(Route<dynamic> route, Route<dynamic>? previousRoute) {
    logger.t('didPop: ${route.settings.name}');
  }

  @override
  void didRemove(Route<dynamic> route, Route<dynamic>? previousRoute) {
    logger.t('didRemove: ${route.settings.name}');
  }

  @override
  void didReplace({Route<dynamic>? newRoute, Route<dynamic>? oldRoute}) {
    logger.t('didReplace: ${newRoute?.settings.name}');
  }
  

  @override
  void didStartUserGesture(Route<dynamic> route, Route<dynamic>? previousRoute) {
    logger.t('didStartUserGesture: ${route.settings.name}');
  }

  @override
  void didStopUserGesture() {
    logger.t('didStopUserGesture');
  }
}