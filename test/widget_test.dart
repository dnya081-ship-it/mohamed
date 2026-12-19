import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:provider/provider.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:usermanager/core/network/api_client.dart';
import 'package:usermanager/l10n/app_localizations.dart';
import 'package:usermanager/main.dart' as entry;
import 'package:usermanager/providers/auth_provider.dart';
import 'package:usermanager/providers/settings_provider.dart';
import 'package:usermanager/screens/login/login_screen.dart';
import 'package:usermanager/services/api_service.dart';
import 'package:usermanager/services/auth_service.dart';
import 'package:usermanager/services/token_storage_service.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  setUp(() async {
    SharedPreferences.setMockInitialValues({'locale_code': 'en'});
  });

  test('app entry point is wired', () {
    expect(entry.main, isA<Future<void> Function()>());
  });

  testWidgets('Stitch login screen shows core copy', (tester) async {
    await tester.pumpWidget(await _app(home: const LoginScreen()));
    await tester.pumpAndSettle();

    expect(find.text('Welcome back'), findsOneWidget);
    expect(find.text('Login'), findsOneWidget);
    expect(find.text('العربية'), findsOneWidget);
    expect(
      find.textContaining('Contact your company admin'),
      findsOneWidget,
    );
    expect(find.textContaining('Create account'), findsNothing);
  });

  testWidgets('Login form rejects empty password', (tester) async {
    await tester.pumpWidget(await _app(home: const LoginScreen()));
    await tester.pumpAndSettle();

    final fields = find.byType(TextFormField);
    await tester.enterText(fields.at(0), 'sarah.designer@codex.io');
    await tester.enterText(fields.at(1), '');

    final formState = tester.state(find.byType(Form)) as FormState;
    expect(formState.validate(), isFalse);
  });
}

Future<Widget> _app({required Widget home}) async {
  final prefs = await SharedPreferences.getInstance();
  final storage = _MemoryTokenStorage();

  return MultiProvider(
    providers: [
      ChangeNotifierProvider(create: (_) => SettingsProvider(prefs)),
      ChangeNotifierProvider(
        create: (_) => AuthProvider(
          AuthService(
            api: ApiService(ApiClient(readToken: storage.read)),
            tokenStorage: storage,
          ),
        ),
      ),
    ],
    child: MaterialApp(
      locale: const Locale('en'),
      supportedLocales: AppLocalizations.supportedLocales,
      localizationsDelegates: const [
        AppLocalizations.delegate,
        GlobalMaterialLocalizations.delegate,
        GlobalWidgetsLocalizations.delegate,
        GlobalCupertinoLocalizations.delegate,
      ],
      home: home,
    ),
  );
}

class _MemoryTokenStorage implements TokenStorage {
  String? value;

  @override
  Future<void> clear() async {
    value = null;
  }

  @override
  Future<String?> read() async => value;

  @override
  Future<void> write(String token) async {
    value = token;
  }
}
