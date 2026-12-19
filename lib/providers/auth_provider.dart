import 'package:cross_file/cross_file.dart';
import 'package:flutter/foundation.dart';
import 'package:usermanager/core/auth/demo_login_gate.dart';
import 'package:usermanager/core/auth/session_kind.dart';
import 'package:usermanager/core/auth/user_role.dart';
import 'package:usermanager/core/network/api_exception.dart';
import 'package:usermanager/data/demo_accounts.dart';
import 'package:usermanager/models/user_model.dart';
import 'package:usermanager/services/auth_service.dart';

class AuthProvider extends ChangeNotifier {
  AuthProvider(this._authService);

  final AuthService _authService;

  UserModel? _user;
  SessionKind? _sessionKind;
  bool _isLoading = false;
  String? _errorMessage;
  Map<String, List<String>> _fieldErrors = const {};

  UserModel? get user => _user;
  SessionKind? get sessionKind => _sessionKind;
  bool get isDemoSession => _sessionKind == SessionKind.demo;
  bool get isAuthenticatedSession =>
      _sessionKind == SessionKind.authenticated;
  bool get hasSession => _user != null && _sessionKind != null;
  UserRole? get role => _user?.role;
  bool get isLoading => _isLoading;
  String? get errorMessage => _errorMessage;
  Map<String, List<String>> get fieldErrors => _fieldErrors;

  void clearErrors() {
    if (_errorMessage == null && _fieldErrors.isEmpty) return;
    _errorMessage = null;
    _fieldErrors = const {};
    notifyListeners();
  }

  Future<bool> restoreSession() async {
    try {
      _user = await _authService.currentUser();
      _sessionKind = _user == null ? null : SessionKind.authenticated;
      return _user != null;
    } catch (_) {
      _user = null;
      _sessionKind = null;
      return false;
    } finally {
      notifyListeners();
    }
  }

  /// Authenticates against the API, or opens a local demo session when the
  /// identifier/password match a [DemoAccounts] profile (`12345678`).
  Future<bool> login({
    required String identifier,
    required String password,
  }) async {
    if (DemoLoginGate.isAvailable) {
      final demo = DemoAccounts.matchCredentials(
        identifier: identifier,
        password: password,
      );
      if (demo != null) {
        return _activateDemoSession(demo);
      }
    }

    _isLoading = true;
    _errorMessage = null;
    _fieldErrors = const {};
    notifyListeners();

    try {
      _user = await _authService.login(
        identifier: identifier,
        password: password,
      );
      _sessionKind = SessionKind.authenticated;
      return true;
    } on ApiException catch (error) {
      _user = null;
      _sessionKind = null;
      _errorMessage = error.message;
      _fieldErrors = error.errors;
      return false;
    } catch (_) {
      _user = null;
      _sessionKind = null;
      _errorMessage = 'Something went wrong. Please try again.';
      return false;
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  /// Local development session via quick-pick chips.
  /// Blocked unless [DemoLoginGate.isAvailable].
  Future<bool> enterDemoSession(DemoAccount account) async {
    if (!DemoLoginGate.isAvailable) {
      _errorMessage = 'Demo login is disabled in this build.';
      notifyListeners();
      return false;
    }
    return _activateDemoSession(account);
  }

  Future<bool> _activateDemoSession(DemoAccount account) async {
    _isLoading = true;
    _errorMessage = null;
    _fieldErrors = const {};
    notifyListeners();

    try {
      // Demo never writes a production token.
      await _authService.clearLocalSessionOnly();
      _user = account.user;
      _sessionKind = SessionKind.demo;
      return true;
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  Future<void> logout() async {
    _isLoading = true;
    notifyListeners();
    try {
      if (_sessionKind == SessionKind.authenticated) {
        await _authService.logout();
      } else {
        await _authService.clearLocalSessionOnly();
      }
    } finally {
      _user = null;
      _sessionKind = null;
      _errorMessage = null;
      _fieldErrors = const {};
      _isLoading = false;
      notifyListeners();
    }
  }

  /// Updates the signed-in user's name and optional local avatar path.
  /// Never accepts another user's id — always mutates the current session user.
  Future<bool> updateProfile({
    required String name,
    String? avatarFilePath,
  }) async {
    final current = _user;
    if (current == null || _sessionKind == null) {
      _errorMessage = 'No active session.';
      notifyListeners();
      return false;
    }

    final trimmed = name.trim();
    if (trimmed.isEmpty) {
      _errorMessage = 'Name is required.';
      _fieldErrors = {
        'name': ['Name is required.'],
      };
      notifyListeners();
      return false;
    }

    _isLoading = true;
    _errorMessage = null;
    _fieldErrors = const {};
    notifyListeners();

    try {
      if (_sessionKind == SessionKind.authenticated) {
        Uint8List? bytes;
        String? filename;
        if (avatarFilePath != null && avatarFilePath.isNotEmpty) {
          final file = XFile(avatarFilePath);
          bytes = await file.readAsBytes();
          filename = file.name;
        }
        _user = await _authService.updateProfile(
          name: trimmed,
          avatarBytes: bytes,
          avatarFilename: filename,
        );
      } else {
        _user = current.copyWith(
          name: trimmed,
          avatarUrl: avatarFilePath ?? current.avatarUrl,
        );
      }
      return true;
    } on ApiException catch (error) {
      _errorMessage = error.message;
      _fieldErrors = error.errors;
      return false;
    } catch (_) {
      _errorMessage = 'Something went wrong. Please try again.';
      return false;
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }
}
