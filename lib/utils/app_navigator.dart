import 'package:flutter/material.dart';

class AppNavigator {
  AppNavigator._();

  /// Global key attached to MaterialApp. Used for navigation from
  /// non-widget layers (interceptors, services, etc.)
  static final GlobalKey<NavigatorState> navigatorKey =
      GlobalKey<NavigatorState>();

  /// Convenience accessor for the root navigator state.
  static NavigatorState? get navigator => navigatorKey.currentState;

  /// Convenience accessor for a valid context from anywhere.
  static BuildContext? get context => navigatorKey.currentContext;
}
