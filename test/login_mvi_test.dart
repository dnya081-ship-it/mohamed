import 'package:flutter_test/flutter_test.dart';
import 'package:usermanager/core/network/api_client.dart';
import 'package:usermanager/data/demo_accounts.dart';
import 'package:usermanager/features/login/login_mvi.dart';
import 'package:usermanager/providers/auth_provider.dart';
import 'package:usermanager/services/api_service.dart';
import 'package:usermanager/services/auth_service.dart';
import 'package:usermanager/services/token_storage_service.dart';

class _MemoryTokenStorage implements TokenStorage {
  String? value;

  @override
  Future<void> clear() async => value = null;

  @override
  Future<String?> read() async => value;

  @override
  Future<void> write(String token) async => value = token;
}

void main() {
  late AuthProvider auth;
  late LoginViewModel vm;

  setUp(() {
    final storage = _MemoryTokenStorage();
    auth = AuthProvider(
      AuthService(
        api: ApiService(ApiClient(readToken: storage.read)),
        tokenStorage: storage,
      ),
    );
    vm = LoginViewModel(auth);
  });

  tearDown(() {
    vm.dispose();
  });

  test('toggle password intent updates state', () async {
    expect(vm.state.hidePassword, isTrue);
    await vm.dispatch(const LoginTogglePasswordIntent());
    expect(vm.state.hidePassword, isFalse);
  });

  test('demo login emits navigate home effect', () async {
    final effects = <LoginEffect>[];
    final sub = vm.effects.listen(effects.add);

    await vm.dispatch(LoginDemoIntent(DemoAccounts.employee));
    await Future<void>.delayed(Duration.zero);

    expect(auth.isDemoSession, isTrue);
    expect(effects, isNotEmpty);
    expect(effects.first, isA<LoginNavigateHomeEffect>());

    await sub.cancel();
  });
}
