import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:usermanager/core/navigation/session_navigator.dart';
import 'package:usermanager/providers/auth_provider.dart';

/// Blocks protected routes when there is no active session.
///
/// Redirects to Login through [SessionNavigator] so concurrent gates (and
/// explicit logout handlers) cannot open Login more than once.
class AuthGate extends StatelessWidget {
  const AuthGate({super.key, required this.child});

  final Widget child;

  @override
  Widget build(BuildContext context) {
    final auth = context.watch<AuthProvider>();
    if (auth.hasSession) {
      return child;
    }

    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!context.mounted) return;
      // Single-flight: safe even when many AuthGates rebuild after logout.
      SessionNavigator.goToLogin(context);
    });

    return const Scaffold(
      body: Center(child: CircularProgressIndicator()),
    );
  }
}
