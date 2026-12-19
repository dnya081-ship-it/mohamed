import 'package:usermanager/core/config/app_environment.dart';

/// App-wide values that are not tied to a single screen.
class AppConstants {
  const AppConstants._();

  static const appName = 'Codex';

  static const logoHeroTag = 'codex_logo';

  /// Minimum splash hold (env-aware — shorter in production).
  static Duration get splashDelay => AppEnvironment.splashDelay;

  static const heroTransitionDuration = Duration(milliseconds: 700);

  /// Laravel origin, without a trailing slash.
  ///
  /// Override it when you run or build:
  /// `--dart-define=API_BASE_URL=https://api.example.com`
  static const baseUrl = String.fromEnvironment(
    'API_BASE_URL',
    defaultValue: 'http://127.0.0.1:8000',
  );

  static const requestTimeout = Duration(seconds: 20);

  /// Store-facing reverse-DNS id (Android applicationId / iOS bundle id).
  /// Confirm ownership in Play Console / App Store Connect before shipping.
  static const applicationId = 'com.codex.app';
}
