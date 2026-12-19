import 'dart:typed_data';

import 'package:dio/dio.dart';
import 'package:usermanager/core/constants/api_endpoints.dart';
import 'package:usermanager/core/network/api_exception.dart';
import 'package:usermanager/core/network/api_response.dart';
import 'package:usermanager/models/login_result.dart';
import 'package:usermanager/models/user_model.dart';
import 'package:usermanager/services/api_service.dart';
import 'package:usermanager/services/token_storage_service.dart';

/// Auth calls against Laravel. Keeps tokens out of the widget tree.
class AuthService {
  AuthService({required this.api, required this.tokenStorage});

  final ApiService api;
  final TokenStorage tokenStorage;

  /// Stitch login accepts email or phone in one field.
  Future<UserModel> login({
    required String identifier,
    required String password,
  }) async {
    final trimmed = identifier.trim();
    final payloadKey = trimmed.contains('@') ? 'email' : 'phone';
    final json = await api.post(
      ApiEndpoints.login,
      data: {payloadKey: trimmed, 'password': password},
      authenticated: false,
    );

    final payload = _parseLogin(json);
    await tokenStorage.write(payload.token);
    return payload.user;
  }

  Future<void> logout() async {
    try {
      await api.post(ApiEndpoints.logout);
    } on ApiException {
      // An expired token should still end the local session.
    } finally {
      await tokenStorage.clear();
    }
  }

  /// Clears any stored token without calling the API (demo / local cleanup).
  Future<void> clearLocalSessionOnly() async {
    await tokenStorage.clear();
  }

  Future<UserModel?> currentUser() async {
    final token = await tokenStorage.read();
    if (token == null || token.isEmpty) return null;

    try {
      final json = await api.get(ApiEndpoints.currentUser);
      return _parseUser(json);
    } on ApiException catch (error) {
      if (error.isUnauthorized) {
        await tokenStorage.clear();
        return null;
      }
      rethrow;
    }
  }

  /// Updates the authenticated user's editable profile fields only.
  Future<UserModel> updateProfile({
    required String name,
    Uint8List? avatarBytes,
    String? avatarFilename,
  }) async {
    final map = <String, dynamic>{'name': name.trim()};
    if (avatarBytes != null && avatarBytes.isNotEmpty) {
      map['avatar'] = MultipartFile.fromBytes(
        avatarBytes,
        filename: (avatarFilename == null || avatarFilename.isEmpty)
            ? 'avatar.jpg'
            : avatarFilename,
      );
    }

    final json = await api.postMultipart(
      ApiEndpoints.updateProfile,
      data: FormData.fromMap(map),
    );
    return _parseUser(json);
  }

  LoginResult _parseLogin(Map<String, dynamic> json) {
    try {
      final envelope = ApiResponse.fromJson(json, LoginResult.fromJson);
      if (envelope.data != null) return envelope.data!;
      return LoginResult.fromJson(json);
    } on FormatException {
      throw const ApiException(message: 'Login response was not valid.');
    }
  }

  UserModel _parseUser(Map<String, dynamic> json) {
    try {
      final envelope = ApiResponse.fromJson(json, UserModel.fromJson);
      if (envelope.data != null) return envelope.data!;
      return UserModel.fromJson(json);
    } on FormatException {
      throw const ApiException(message: 'User response was not valid.');
    }
  }
}
