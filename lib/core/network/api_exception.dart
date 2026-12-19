import 'package:dio/dio.dart';

/// Failure returned by the Laravel API or the HTTP client.
class ApiException implements Exception {
  const ApiException({
    required this.message,
    this.statusCode,
    this.errors = const {},
  });

  final String message;
  final int? statusCode;

  /// Laravel 422 body: `{ "email": ["The email field is required."] }`.
  final Map<String, List<String>> errors;

  bool get isValidation => statusCode == 422;

  bool get isUnauthorized => statusCode == 401;

  factory ApiException.fromDio(DioException exception) {
    final statusCode = exception.response?.statusCode;
    final fromBody = _fromBody(exception.response?.data, statusCode);
    if (fromBody != null) return fromBody;

    return ApiException(
      message: _fallbackMessage(exception.type, statusCode),
      statusCode: statusCode,
    );
  }

  static Map<String, List<String>> parseFieldErrors(Object? raw) {
    if (raw is! Map) return const {};

    final errors = <String, List<String>>{};
    raw.forEach((key, value) {
      if (value is List) {
        errors[key.toString()] = [for (final item in value) item.toString()];
      } else if (value != null) {
        errors[key.toString()] = [value.toString()];
      }
    });
    return errors;
  }

  static ApiException? _fromBody(Object? data, int? statusCode) {
    if (data is! Map) return null;

    final rawMessage = data['message']?.toString();
    final errors = parseFieldErrors(data['errors']);
    final message = (rawMessage == null || rawMessage.isEmpty)
        ? null
        : rawMessage;
    if (message == null && errors.isEmpty) return null;

    return ApiException(
      message: message ?? 'The given data was invalid.',
      statusCode: statusCode,
      errors: errors,
    );
  }

  static String _fallbackMessage(DioExceptionType type, int? statusCode) {
    if (statusCode == 401) return 'Unauthenticated.';
    if (statusCode == 403) return 'You do not have access to this resource.';
    if (statusCode == 404) return 'The requested resource was not found.';
    if (statusCode == 422) return 'The given data was invalid.';
    if (statusCode != null && statusCode >= 500) {
      return 'The server had a problem. Please try again.';
    }

    switch (type) {
      case DioExceptionType.connectionTimeout:
      case DioExceptionType.sendTimeout:
      case DioExceptionType.receiveTimeout:
      case DioExceptionType.transformTimeout:
        return 'The server took too long to respond.';
      case DioExceptionType.connectionError:
        return 'Could not reach the server. Check your connection and API base URL.';
      case DioExceptionType.cancel:
        return 'The request was cancelled.';
      case DioExceptionType.badCertificate:
      case DioExceptionType.badResponse:
      case DioExceptionType.unknown:
        return 'Something went wrong. Please try again.';
    }
  }

  @override
  String toString() => message;
}
