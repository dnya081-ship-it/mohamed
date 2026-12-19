import 'package:flutter_test/flutter_test.dart';
import 'package:usermanager/core/config/app_environment.dart';

void main() {
  test('default APP_ENV resolves to development and allows demo', () {
    // Default dart-define is development unless overridden at compile time.
    expect(AppEnvironment.current, AppEnvironment.development);
    expect(AppEnvironment.allowsDemo, isTrue);
    expect(AppEnvironment.useDemoRepositories, isTrue);
  });

  test('splash delay is positive', () {
    expect(AppEnvironment.splashDelay.inMilliseconds, greaterThan(0));
  });
}
