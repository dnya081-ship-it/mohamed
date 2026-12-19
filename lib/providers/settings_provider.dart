import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:usermanager/core/constants/storage_keys.dart';

/// Persisted theme and locale. Screens only call these methods—no prefs I/O
/// in widgets.
class SettingsProvider extends ChangeNotifier {
  SettingsProvider(this._prefs);

  final SharedPreferences _prefs;

  static const supportedLocales = <Locale>[Locale('ar'), Locale('en')];

  late bool _darkMode = _readDarkMode();
  late Locale _locale = _readLocale();

  /// Light by default; dark only when the user enables it in Settings.
  ThemeMode get themeMode => _darkMode ? ThemeMode.dark : ThemeMode.light;

  Locale get locale => _locale;

  bool get isDark => _darkMode;

  bool get isArabic => _locale.languageCode == 'ar';

  /// Label for the *other* locale (Stitch: EN shows "العربية", AR shows "English").
  String get languageLabel => isArabic ? 'English' : 'العربية';

  Future<void> setDarkMode(bool enabled) async {
    if (_darkMode == enabled) return;
    _darkMode = enabled;
    await _prefs.setString(
      StorageKeys.themeMode,
      enabled ? ThemeMode.dark.name : ThemeMode.light.name,
    );
    notifyListeners();
  }

  Future<void> setThemeMode(ThemeMode mode) async {
    await setDarkMode(mode == ThemeMode.dark);
  }

  Future<void> toggleTheme() async {
    await setDarkMode(!_darkMode);
  }

  Future<void> setLocale(Locale locale) async {
    final next = locale.languageCode == 'ar'
        ? const Locale('ar')
        : const Locale('en');
    if (_locale.languageCode == next.languageCode) return;
    _locale = next;
    await _prefs.setString(StorageKeys.localeCode, _locale.languageCode);
    notifyListeners();
  }

  Future<void> toggleLocale() async {
    await setLocale(isArabic ? const Locale('en') : const Locale('ar'));
  }

  /// Dark is off unless the user previously chose dark. Legacy `system` → light.
  bool _readDarkMode() {
    final raw = _prefs.getString(StorageKeys.themeMode);
    return raw == ThemeMode.dark.name;
  }

  /// Default Arabic when the user has never chosen a language.
  Locale _readLocale() {
    final code = _prefs.getString(StorageKeys.localeCode);
    if (code == 'en') return const Locale('en');
    return const Locale('ar');
  }
}
