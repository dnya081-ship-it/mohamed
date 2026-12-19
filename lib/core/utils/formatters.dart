class Formatters {
  const Formatters._();

  /// Calendar date in the device's local timezone, `YYYY-MM-DD`.
  static String isoDate(DateTime value) {
    final local = value.toLocal();
    final month = local.month.toString().padLeft(2, '0');
    final day = local.day.toString().padLeft(2, '0');
    return '${local.year}-$month-$day';
  }
}
