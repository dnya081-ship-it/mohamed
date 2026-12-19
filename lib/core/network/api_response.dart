/// Laravel JSON envelope: `{ "status", "message", "data" }`.
class ApiResponse<T> {
  const ApiResponse({required this.status, required this.message, this.data});

  final bool status;
  final String message;
  final T? data;

  /// Missing [status] is treated as success so Sanctum payloads that return
  /// the resource itself still parse.
  static bool isSuccessStatus(Object? status) {
    if (status == null) return true;
    if (status is bool) return status;
    if (status is num) return status == 1;
    final value = status.toString().toLowerCase();
    return value == 'success' ||
        value == 'ok' ||
        value == 'true' ||
        value == '1';
  }

  factory ApiResponse.fromJson(
    Map<String, dynamic> json,
    T Function(Map<String, dynamic> json) parseData,
  ) {
    final rawData = json['data'];
    T? data;
    if (rawData is Map<String, dynamic>) {
      data = parseData(rawData);
    } else if (rawData is Map) {
      data = parseData(Map<String, dynamic>.from(rawData));
    }

    return ApiResponse(
      status: isSuccessStatus(json['status']),
      message: json['message']?.toString() ?? '',
      data: data,
    );
  }
}
