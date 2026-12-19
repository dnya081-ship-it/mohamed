import 'package:flutter/material.dart';
import 'package:usermanager/core/constants/app_routes.dart';

/// Single-flight helper so logout / AuthGate never stack duplicate Login routes.
///
/// Concurrent `pushNamedAndRemoveUntil(login)` calls (many AuthGates + explicit
/// logout) race on Flutter Web / iPhone Safari and can leave a broken page
/// transition that looks like two Login UIs side-by-side.
class SessionNavigator {
  SessionNavigator._();

  /// Wired to [MaterialApp.navigatorKey] in `app.dart`.
  static final GlobalKey<NavigatorState> rootKey = GlobalKey<NavigatorState>();

  static bool _loginRedirectInFlight = false;

  /// Clears the entire stack and opens Login at most once until it settles.
  static Future<void> goToLogin([BuildContext? context]) async {
    if (_loginRedirectInFlight) return;

    final nav = rootKey.currentState ??
        (context != null && context.mounted
            ? Navigator.of(context, rootNavigator: true)
            : null);
    if (nav == null) return;

    _loginRedirectInFlight = true;
    try {
      await nav.pushNamedAndRemoveUntil(
        AppRoutes.login,
        (_) => false,
      );
    } finally {
      _loginRedirectInFlight = false;
    }
  }

  static void reset() {
    _loginRedirectInFlight = false;
  }
}
