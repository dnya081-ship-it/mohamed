class Helpers {
  const Helpers._();

  static int asInt(Object? value) {
    if (value is int) return value;
    if (value is num) return value.toInt();
    final parsed = int.tryParse('${value ?? ''}');
    if (parsed == null) {
      throw const FormatException('Expected a numeric value.');
    }
    return parsed;
  }

  static int? asIntOrNull(Object? value) {
    if (value == null) return null;
    if (value is int) return value;
    if (value is num) return value.toInt();
    return int.tryParse(value.toString().trim());
  }

  static String asString(Object? value, {String fallback = ''}) {
    if (value == null) return fallback;
    return value.toString();
  }

  static DateTime? asDateTime(Object? value) {
    if (value == null) return null;
    return DateTime.tryParse(value.toString());
  }

  static String? firstFieldError(
    Map<String, List<String>> errors,
    String field,
  ) {
    final messages = errors[field];
    if (messages == null || messages.isEmpty) return null;
    return messages.first;
  }
}
