import 'package:dio/dio.dart';
import 'package:usermanager/core/network/api_client.dart';
import 'package:usermanager/core/network/api_exception.dart';
import 'package:usermanager/core/network/api_response.dart';

/// REST helper. Screens never call this directly.
class ApiService {
  ApiService(this._client);

  final ApiClient _client;

  Future<Map<String, dynamic>> get(
    String path, {
    Map<String, dynamic>? query,
    bool authenticated = true,
  }) {
    return _send(
      () => _client.dio.get<dynamic>(
        path,
        queryParameters: query,
        options: _options(authenticated: authenticated),
      ),
    );
  }

  Future<Map<String, dynamic>> post(
    String path, {
    Map<String, dynamic>? data,
    bool authenticated = true,
  }) {
    return _send(
      () => _client.dio.post<dynamic>(
        path,
        data: data,
        options: _options(authenticated: authenticated),
      ),
    );
  }

  Future<Map<String, dynamic>> put(
    String path, {
    Map<String, dynamic>? data,
    bool authenticated = true,
  }) {
    return _send(
      () => _client.dio.put<dynamic>(
        path,
        data: data,
        options: _options(authenticated: authenticated),
      ),
    );
  }

  Future<Map<String, dynamic>> patch(
    String path, {
    Map<String, dynamic>? data,
    bool authenticated = true,
  }) {
    return _send(
      () => _client.dio.patch<dynamic>(
        path,
        data: data,
        options: _options(authenticated: authenticated),
      ),
    );
  }

  Future<Map<String, dynamic>> postMultipart(
    String path, {
    required FormData data,
    bool authenticated = true,
  }) {
    return _send(
      () => _client.dio.post<dynamic>(
        path,
        data: data,
        options: _options(authenticated: authenticated),
      ),
    );
  }

  Future<Map<String, dynamic>> delete(
    String path, {
    Map<String, dynamic>? data,
    bool authenticated = true,
  }) {
    return _send(
      () => _client.dio.delete<dynamic>(
        path,
        data: data,
        options: _options(authenticated: authenticated),
      ),
    );
  }

  Options _options({required bool authenticated}) {
    return Options(extra: {'skipAuth': !authenticated});
  }

  Future<Map<String, dynamic>> _send(
    Future<Response<dynamic>> Function() request,
  ) async {
    try {
      final response = await request();
      return _decode(response.data);
    } on DioException catch (error) {
      throw ApiException.fromDio(error);
    }
  }

  Map<String, dynamic> _decode(Object? data) {
    if (data is! Map) {
      throw const ApiException(
        message: 'The server returned an unexpected response.',
      );
    }

    final json = Map<String, dynamic>.from(data);
    if (!ApiResponse.isSuccessStatus(json['status'])) {
      final message = json['message']?.toString();
      throw ApiException(
        message: message == null || message.isEmpty
            ? 'Request failed.'
            : message,
        errors: ApiException.parseFieldErrors(json['errors']),
      );
    }
    return json;
  }
}
