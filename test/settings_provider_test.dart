import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:usermanager/providers/settings_provider.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  test('defaults to Arabic and light mode', () async {
    SharedPreferences.setMockInitialValues({});
    final prefs = await SharedPreferences.getInstance();
    final settings = SettingsProvider(prefs);

    expect(settings.locale.languageCode, 'ar');
    expect(settings.isDark, isFalse);
    expect(settings.themeMode, ThemeMode.light);
  });

  test('persists dark mode and locale', () async {
    SharedPreferences.setMockInitialValues({});
    final prefs = await SharedPreferences.getInstance();
    final settings = SettingsProvider(prefs);

    await settings.setDarkMode(true);
    await settings.setLocale(const Locale('en'));

    final again = SettingsProvider(prefs);
    expect(again.isDark, isTrue);
    expect(again.locale.languageCode, 'en');
    expect(again.themeMode, ThemeMode.dark);
  });

  test('legacy system theme maps to light', () async {
    SharedPreferences.setMockInitialValues({'theme_mode': 'system'});
    final prefs = await SharedPreferences.getInstance();
    final settings = SettingsProvider(prefs);
    expect(settings.isDark, isFalse);
  });
}
