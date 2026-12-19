import 'package:flutter_secure_storage/flutter_secure_storage.dart';

/// Persistence for the Laravel Sanctum or Passport bearer token.
abstract class TokenStorage {
  Future<String?> read();

  Future<void> write(String token);

  Future<void> clear();
}

class TokenStorageService implements TokenStorage {
  TokenStorageService({FlutterSecureStorage? storage})
    : _storage = storage ?? const FlutterSecureStorage();

  static const _tokenKey = 'sanctum_token';

  final FlutterSecureStorage _storage;

  @override
  Future<String?> read() => _storage.read(key: _tokenKey);

  @override
  Future<void> write(String token) {
    return _storage.write(key: _tokenKey, value: token);
  }

  @override
  Future<void> clear() => _storage.delete(key: _tokenKey);
}
