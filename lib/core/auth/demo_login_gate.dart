import 'package:usermanager/core/config/app_environment.dart';

/// Demo quick-pick chips + demo credential form login.
///
/// Controlled by [AppEnvironment.allowsDemo] (APP_ENV + ENABLE_DEMO_LOGIN).
class DemoLoginGate {
  const DemoLoginGate._();

  static bool get enabledByDefine => AppEnvironment.demoLoginDefine;

  static bool get isAvailable => AppEnvironment.allowsDemo;
}
