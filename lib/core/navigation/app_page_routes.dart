import 'package:flutter/material.dart';
import 'package:usermanager/core/constants/app_constants.dart';

/// Shared route builders so Hero + custom curves stay consistent.
class AppPageRoutes {
  const AppPageRoutes._();

  /// Fade route tuned for Splash → Login so the shared `codex_logo` Hero can
  /// glide while the destination screen softly appears.
  static PageRouteBuilder<T> fadeThrough<T extends Object?>({
    required Widget page,
    RouteSettings? settings,
    Duration duration = AppConstants.heroTransitionDuration,
    Curve curve = Curves.easeInOutCubic,
  }) {
    return PageRouteBuilder<T>(
      settings: settings,
      transitionDuration: duration,
      reverseTransitionDuration: duration,
      opaque: true,
      pageBuilder: (context, animation, secondaryAnimation) => page,
      transitionsBuilder: (context, animation, secondaryAnimation, child) {
        final curved = CurvedAnimation(parent: animation, curve: curve);
        return FadeTransition(opacity: curved, child: child);
      },
    );
  }
}
