import 'package:flutter/material.dart';

/// CODEX brand palette. Light mode uses a clean white canvas; dark mode uses
/// a brand-aligned near-black surface. Interactive accents stay on [brand].
class AppColors {
  const AppColors._();

  static const brand = Color(0xFFDF0B6E);
  static const brandDark = Color(0xFFC70860);
  static const brandSoft = Color(0xFFFDF2F7);
  static const seed = brand;

  static const midnight = Color(0xFF14172B);
  static const navyDeep = Color(0xFF0D1021);
  static const signInNavy = midnight;
  static const signInNavyDeep = navyDeep;
  static const signInNavyMuted = Color(0xFF9AA0B5);
  static const cardNavy = Color(0xFF1E294B);

  /// Unified page canvas (light).
  static const lightCanvas = Color(0xFFFFFFFF);
  static const lightCanvasAlt = Color(0xFFFFFFFF);

  static const lightBackground = Color(0xFFFFFFFF);
  static const lightSurface = Color(0xFFFFFFFF);
  static const lightBorder = Color(0xFFE8E8E8);
  static const lightNavBorder = Color(0xFFEEEEEE);
  static const lightTextPrimary = Color(0xFF171717);
  static const lightTextSecondary = Color(0xFF737373);
  static const lightButton = Color(0xFF171717);
  static const lightIndicatorInactive = Color(0xFFD4D4D4);
  static const lightNavInactive = Color(0xFF94A3B8);
  static const lightMutedFill = Color(0xFFFAFAFA);

  /// Dark mode — near-black with a subtle brand-friendly surface.
  static const darkBackground = Color(0xFF121212);
  static const darkSurface = Color(0xFF1A1A1A);
  static const darkBorder = Color(0xFF2E2E2E);
  static const darkTextPrimary = Color(0xFFF5F5F5);
  static const darkTextSecondary = Color(0xFFB0B0B0);
  static const darkButton = Color(0xFFFFFFFF);
  static const darkIndicatorInactive = Color(0xFF4A4A4A);
  static const darkNavInactive = Color(0xFF8A8A8A);
  static const darkMutedFill = Color(0xFF222222);

  static const success = Color(0xFF10B981);
  static const info = Color(0xFF3B82F6);
  static const warning = Color(0xFFF59E0B);
  static const error = Color(0xFFB42318);

  static const background = lightBackground;
  static const surface = lightSurface;
  static const border = lightBorder;
  static const textPrimary = lightTextPrimary;
  static const textSecondary = lightTextSecondary;

  static bool isDark(BuildContext context) =>
      Theme.of(context).brightness == Brightness.dark;

  static Color canvas(BuildContext context, {bool alt = false}) {
    return isDark(context) ? darkBackground : lightBackground;
  }

  static Color card(BuildContext context) =>
      isDark(context) ? darkSurface : lightSurface;

  static Color mutedFill(BuildContext context) =>
      isDark(context) ? darkMutedFill : lightMutedFill;

  static Color borderOf(BuildContext context) =>
      isDark(context) ? darkBorder : lightBorder;

  static Color textPrimaryOf(BuildContext context) =>
      isDark(context) ? darkTextPrimary : lightTextPrimary;

  static Color textSecondaryOf(BuildContext context) =>
      isDark(context) ? darkTextSecondary : lightTextSecondary;

  static Color navBar(BuildContext context) =>
      isDark(context) ? darkSurface : lightBackground;

  static Color navBorderOf(BuildContext context) =>
      isDark(context) ? darkBorder : lightNavBorder;

  static Color navInactiveOf(BuildContext context) =>
      isDark(context) ? darkNavInactive : lightNavInactive;

  /// Soft brand wash for subtle section accents (not full-bleed backgrounds).
  static Color brandWash(BuildContext context) =>
      brand.withValues(alpha: isDark(context) ? 0.16 : 0.06);

  static List<BoxShadow> cardShadow(BuildContext context) {
    if (isDark(context)) {
      return [
        BoxShadow(
          color: Colors.black.withValues(alpha: 0.35),
          blurRadius: 10,
          offset: const Offset(0, 3),
        ),
      ];
    }
    return [
      BoxShadow(
        color: Colors.black.withValues(alpha: 0.04),
        blurRadius: 12,
        offset: const Offset(0, 4),
      ),
    ];
  }
}
