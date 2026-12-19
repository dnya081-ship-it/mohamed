import 'package:flutter/widgets.dart';
import 'package:intl/intl.dart';

/// Locale-safe date formatting for AR/EN.
///
/// Requires `initializeDateFormatting` in `main` for Arabic. Falls back to
/// English patterns if locale data is missing (avoids white-screen crashes).
class AppDateFormats {
  const AppDateFormats._();

  static String localeTag(BuildContext context) {
    return Localizations.localeOf(context).toLanguageTag();
  }

  static String mediumDateTime(BuildContext context, DateTime value) {
    return _format(context, value, (tag) => DateFormat.MMMd(tag).add_jm());
  }

  static String timeOnly(BuildContext context, DateTime value) {
    return _format(context, value, DateFormat.jm);
  }

  static String mediumDate(BuildContext context, DateTime value) {
    return _format(context, value, DateFormat.yMMMd);
  }

  static String _format(
    BuildContext context,
    DateTime value,
    DateFormat Function(String tag) build,
  ) {
    final tag = localeTag(context);
    try {
      return build(tag).format(value);
    } on Object {
      return build('en').format(value);
    }
  }
}
