class Validators {
  const Validators._();

  static final RegExp _emailPattern = RegExp(r'^[^@\s]+@[^@\s]+\.[^@\s]+$');
  static final RegExp _phonePattern = RegExp(r'^\+?[0-9\s-]{8,15}$');
  static final RegExp _usernamePattern = RegExp(r'^[A-Za-z0-9._-]{3,40}$');

  static String? requiredField(String? value, {required String message}) {
    if (value == null || value.trim().isEmpty) return message;
    return null;
  }

  /// Stitch single identifier: email, phone, or username.
  static String? emailOrPhone(
    String? value, {
    required String requiredMessage,
    required String invalidMessage,
  }) {
    final requiredError = requiredField(value, message: requiredMessage);
    if (requiredError != null) return requiredError;
    final trimmed = value!.trim();
    if (trimmed.contains('@')) {
      return _emailPattern.hasMatch(trimmed) ? null : invalidMessage;
    }
    if (RegExp(r'[0-9]').hasMatch(trimmed) &&
        !RegExp(r'[A-Za-z]').hasMatch(trimmed)) {
      return _phonePattern.hasMatch(trimmed) ? null : invalidMessage;
    }
    return _usernamePattern.hasMatch(trimmed) ? null : invalidMessage;
  }

  static String? password(
    String? value, {
    required String requiredMessage,
    required String tooShortMessage,
  }) {
    if (value == null || value.isEmpty) return requiredMessage;
    if (value.length < 8) return tooShortMessage;
    return null;
  }
}
