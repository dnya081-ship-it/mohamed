import 'package:flutter/foundation.dart';

/// Build-time environment for Codex.
///
/// Pass via `--dart-define=APP_ENV=development|staging|production`.
/// Defaults to [development] so local/preview builds keep demo tooling.
enum AppEnvironment {
  development,
  staging,
  production;

  static const _raw = String.fromEnvironment(
    'APP_ENV',
    defaultValue: 'development',
  );

  /// Resolved environment for this binary.
  static AppEnvironment get current {
    switch (_raw.toLowerCase().trim()) {
      case 'prod':
      case 'production':
        return AppEnvironment.production;
      case 'stage':
      case 'staging':
      case 'test':
      case 'testing':
        return AppEnvironment.staging;
      default:
        return AppEnvironment.development;
    }
  }

  static bool get isProduction => current == AppEnvironment.production;
  static bool get isStaging => current == AppEnvironment.staging;
  static bool get isDevelopment => current == AppEnvironment.development;

  /// Explicit override: `--dart-define=ENABLE_DEMO_LOGIN=true`.
  static const demoLoginDefine = bool.fromEnvironment(
    'ENABLE_DEMO_LOGIN',
    defaultValue: false,
  );

  /// Demo chips + demo email/password + seeded mock repositories.
  ///
  /// Production never enables this unless [demoLoginDefine] is set
  /// (emergency Preview only — do not ship that binary to stores).
  static bool get allowsDemo {
    if (demoLoginDefine) return true;
    if (isProduction) return false;
    return true;
  }

  /// Whether DemoAccounts login (Sarah / DM / GM) is allowed in this binary.
  ///
  /// Workspace data is **session-scoped**: demo accounts use in-memory Demo*
  /// repositories; any backend-authenticated user always uses Api*.
  /// Kept for tests / docs that previously checked repository mode.
  static bool get useDemoRepositories => allowsDemo;

  /// Splash hold — shorter in production for perceived launch speed.
  static Duration get splashDelay => isProduction
      ? const Duration(milliseconds: 2500)
      : const Duration(seconds: 4);

  /// Log-friendly label.
  static String get label => current.name;

  /// True when running a debug IDE session.
  static bool get isDebugSession => kDebugMode;
}
