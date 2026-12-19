import 'package:flutter/material.dart';

/// Geometry of the CODEX liquid-glass bottom nav.
///
/// Keep these in sync with [LiquidGlassNavBar] chrome. Shells that use
/// `extendBody: true` must reserve this space so content never paints under
/// the bar.
class CodexNavMetrics {
  const CodexNavMetrics._();

  /// Pill body height (icons / labels row).
  static const double barHeight = 70;

  /// Extra space above the pill for the center FAB bump.
  static const double bumpOverhang = 26;

  static const double outerHorizontal = 16;
  static const double outerBottom = 14;

  /// Breathing room between the last content pixel and the glass edge.
  static const double contentGap = 10;

  /// Full chrome height occupied by the nav (bump + pill).
  static const double chromeHeight = barHeight + bumpOverhang;

  /// Full vertical space occupied by the bottom nav (device home-indicator
  /// + outer margin + chrome), plus a small content gap.
  static double contentBottomInset(BuildContext context) {
    return MediaQuery.viewPaddingOf(context).bottom +
        outerBottom +
        chromeHeight +
        contentGap;
  }

  /// Scroll / list padding that clears the shell bottom nav.
  static EdgeInsets scrollPadding(
    BuildContext context, {
    double top = 0,
    double left = 0,
    double right = 0,
    double extraBottom = 0,
  }) {
    return EdgeInsets.fromLTRB(
      left,
      top,
      right,
      contentBottomInset(context) + extraBottom,
    );
  }
}
