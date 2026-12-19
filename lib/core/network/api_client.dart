import 'package:dio/dio.dart';
import 'package:flutter/foundation.dart';
import 'package:usermanager/core/constants/app_constants.dart';

/// Reads the current bearer token, if the user is signed in.
typedef TokenReader = Future<String?> Function();

/// Dio client prepared for a Laravel API.
///
/// Sends `Accept: application/json` on every request. Authenticated requests
/// also send `Authorization: Bearer <token>`.
class ApiClient {
  ApiClient({required TokenReader readToken, Dio? dio})
    : dio = dio ?? _buildDio() {
    this.dio.interceptors.add(_interceptor(readToken));
  }

  final Dio dio;

  static Dio _buildDio() {
    return Dio(
      BaseOptions(
        baseUrl: AppConstants.baseUrl,
        connectTimeout: AppConstants.requestTimeout,
        receiveTimeout: AppConstants.requestTimeout,
        // The web adapter does not support send timeouts.
        sendTimeout: kIsWeb ? null : AppConstants.requestTimeout,
        followRedirects: false,
        responseType: ResponseType.json,
        headers: const {
          'Accept': 'application/json',
          'Content-Type': 'application/json',
        },
      ),
    );
  }

  static Interceptor _interceptor(TokenReader readToken) {
    return InterceptorsWrapper(
      onRequest: (options, handler) async {
        options.headers['Accept'] = 'application/json';
        if (options.extra['skipAuth'] != true) {
          final token = await readToken();
          if (token != null && token.isNotEmpty) {
            options.headers['Authorization'] = 'Bearer $token';
          }
        }
        handler.next(options);
      },
    );
  }
}
