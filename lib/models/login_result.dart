import 'package:usermanager/core/network/api_exception.dart';
import 'package:usermanager/core/utils/helpers.dart';
import 'package:usermanager/models/user_model.dart';

/// Token plus user from `POST /api/login`.
class LoginResult {
  const LoginResult({required this.token, required this.user});

  final String token;
  final UserModel user;

  factory LoginResult.fromJson(Map<String, dynamic> json) {
    final token = Helpers.asString(json['token'] ?? json['access_token']);
    final userRaw = json['user'];
    if (token.isEmpty || userRaw is! Map) {
      throw const ApiException(
        message: 'Login response was missing a token or user.',
      );
    }

    return LoginResult(
      token: token,
      user: UserModel.fromJson(Map<String, dynamic>.from(userRaw)),
    );
  }
}
