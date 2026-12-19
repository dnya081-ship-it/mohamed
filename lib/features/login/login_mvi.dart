import 'package:usermanager/core/auth/demo_login_gate.dart';
import 'package:usermanager/core/mvi/mvi_controller.dart';
import 'package:usermanager/core/navigation/role_home.dart';
import 'package:usermanager/data/demo_accounts.dart';
import 'package:usermanager/models/user_model.dart';
import 'package:usermanager/providers/auth_provider.dart';

/// User / system intents for the login screen.
sealed class LoginIntent {
  const LoginIntent();
}

final class LoginSubmitIntent extends LoginIntent {
  const LoginSubmitIntent({
    required this.identifier,
    required this.password,
  });

  final String identifier;
  final String password;
}

final class LoginDemoIntent extends LoginIntent {
  const LoginDemoIntent(this.account);

  final DemoAccount account;
}

final class LoginTogglePasswordIntent extends LoginIntent {
  const LoginTogglePasswordIntent();
}

final class LoginToggleRememberIntent extends LoginIntent {
  const LoginToggleRememberIntent();
}

final class LoginClearErrorIntent extends LoginIntent {
  const LoginClearErrorIntent();
}

/// Immutable UI state for login (single source of truth for the form chrome).
class LoginUiState {
  const LoginUiState({
    this.hidePassword = true,
    this.rememberDevice = true,
    this.isSubmitting = false,
    this.isCovering = false,
    this.errorMessage,
  });

  final bool hidePassword;
  final bool rememberDevice;
  final bool isSubmitting;
  final bool isCovering;
  final String? errorMessage;

  bool get canSubmit => !isSubmitting && !isCovering;

  LoginUiState copyWith({
    bool? hidePassword,
    bool? rememberDevice,
    bool? isSubmitting,
    bool? isCovering,
    String? errorMessage,
    bool clearError = false,
  }) {
    return LoginUiState(
      hidePassword: hidePassword ?? this.hidePassword,
      rememberDevice: rememberDevice ?? this.rememberDevice,
      isSubmitting: isSubmitting ?? this.isSubmitting,
      isCovering: isCovering ?? this.isCovering,
      errorMessage: clearError ? null : (errorMessage ?? this.errorMessage),
    );
  }

  @override
  bool operator ==(Object other) {
    return other is LoginUiState &&
        other.hidePassword == hidePassword &&
        other.rememberDevice == rememberDevice &&
        other.isSubmitting == isSubmitting &&
        other.isCovering == isCovering &&
        other.errorMessage == errorMessage;
  }

  @override
  int get hashCode => Object.hash(
        hidePassword,
        rememberDevice,
        isSubmitting,
        isCovering,
        errorMessage,
      );
}

/// One-shot effects the View must handle (navigation / toasts).
sealed class LoginEffect {
  const LoginEffect();
}

final class LoginNavigateHomeEffect extends LoginEffect {
  const LoginNavigateHomeEffect(this.route);

  final String route;
}

final class LoginToastEffect extends LoginEffect {
  const LoginToastEffect(this.message);

  final String message;
}

/// Login MVI controller. Auth session remains in [AuthProvider] (shared app SoT).
class LoginViewModel
    extends MviController<LoginUiState, LoginIntent, LoginEffect> {
  LoginViewModel(this._auth) : super(const LoginUiState());

  final AuthProvider _auth;

  @override
  Future<void> dispatch(LoginIntent intent) async {
    switch (intent) {
      case LoginTogglePasswordIntent():
        emit(state.copyWith(hidePassword: !state.hidePassword));
      case LoginToggleRememberIntent():
        emit(state.copyWith(rememberDevice: !state.rememberDevice));
      case LoginClearErrorIntent():
        emit(state.copyWith(clearError: true));
        _auth.clearErrors();
      case LoginSubmitIntent(:final identifier, :final password):
        await _submit(identifier, password);
      case LoginDemoIntent(:final account):
        await _demo(account);
    }
  }

  Future<void> _submit(String identifier, String password) async {
    if (!state.canSubmit) return;
    emit(state.copyWith(isSubmitting: true, clearError: true));
    final ok = await _auth.login(
      identifier: identifier,
      password: password,
    );
    if (!ok) {
      emit(
        state.copyWith(
          isSubmitting: false,
          errorMessage: _auth.errorMessage,
        ),
      );
      return;
    }
    await _succeed(_auth.user);
  }

  Future<void> _demo(DemoAccount account) async {
    if (!state.canSubmit) return;
    if (!DemoLoginGate.isAvailable) {
      emit(state.copyWith(errorMessage: 'Demo login is disabled in this build.'));
      return;
    }
    emit(state.copyWith(isSubmitting: true, clearError: true));
    final ok = await _auth.enterDemoSession(account);
    if (!ok) {
      emit(
        state.copyWith(
          isSubmitting: false,
          errorMessage: _auth.errorMessage,
        ),
      );
      return;
    }
    await _succeed(_auth.user);
  }

  Future<void> _succeed(UserModel? user) async {
    emit(state.copyWith(isSubmitting: false, isCovering: true));
    // View plays the navy cover animation, then navigates.
    emitEffect(LoginNavigateHomeEffect(RoleHome.routeFor(user)));
  }

  void markCoverFinished() {
    emit(state.copyWith(isCovering: false));
  }
}
