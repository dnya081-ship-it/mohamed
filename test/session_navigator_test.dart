import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:usermanager/core/constants/app_routes.dart';
import 'package:usermanager/core/navigation/session_navigator.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  tearDown(SessionNavigator.reset);

  testWidgets('goToLogin is single-flight under concurrent calls', (tester) async {
    var loginBuilds = 0;

    await tester.pumpWidget(
      MaterialApp(
        navigatorKey: SessionNavigator.rootKey,
        initialRoute: '/home',
        routes: {
          '/home': (_) => const Scaffold(body: Text('home')),
          AppRoutes.login: (_) {
            loginBuilds++;
            return const Scaffold(body: Text('login'));
          },
        },
      ),
    );
    await tester.pump();
    expect(find.text('home'), findsOneWidget);

    // AuthGate × N + explicit logout all fire together.
    unawaited(SessionNavigator.goToLogin());
    unawaited(SessionNavigator.goToLogin());
    unawaited(SessionNavigator.goToLogin());

    await tester.pump();
    await tester.pump(const Duration(milliseconds: 500));

    expect(find.text('login'), findsOneWidget);
    expect(find.text('home'), findsNothing);
    expect(loginBuilds, 1);
  });
}
