import 'package:usermanager/core/network/api_exception.dart';

/// Helpers for Laravel `{ status, message, data }` envelopes returned by [ApiService].
class ApiPayload {
  const ApiPayload._();

  /// Returns the `data` object as a map (or the root map if `data` is absent).
  static Map<String, dynamic> asMap(Map<String, dynamic> json) {
    final data = json['data'];
    if (data == null) {
      // Some Sanctum routes return the resource at the root.
      return Map<String, dynamic>.from(json)
        ..remove('status')
        ..remove('message')
        ..remove('errors');
    }
    if (data is Map<String, dynamic>) return data;
    if (data is Map) return Map<String, dynamic>.from(data);
    throw const ApiException(message: 'Expected an object in response data.');
  }

  /// Returns `data` as a list of maps.
  static List<Map<String, dynamic>> asMapList(Map<String, dynamic> json) {
    final data = json['data'];
    if (data == null) return const [];
    if (data is! List) {
      throw const ApiException(message: 'Expected a list in response data.');
    }
    return [
      for (final item in data)
        if (item is Map<String, dynamic>)
          item
        else if (item is Map)
          Map<String, dynamic>.from(item),
    ];
  }

  static T requireMap<T>(
    Map<String, dynamic> json,
    T Function(Map<String, dynamic> map) parse,
  ) {
    return parse(asMap(json));
  }

  static List<T> mapList<T>(
    Map<String, dynamic> json,
    T Function(Map<String, dynamic> map) parse,
  ) {
    return [for (final item in asMapList(json)) parse(item)];
  }
}
