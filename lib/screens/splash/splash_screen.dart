import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:provider/provider.dart';
import 'package:usermanager/core/constants/app_constants.dart';
import 'package:usermanager/core/navigation/app_page_routes.dart';
import 'package:usermanager/core/navigation/role_home.dart';
import 'package:usermanager/core/theme/app_colors.dart';
import 'package:usermanager/providers/auth_provider.dart';
import 'package:usermanager/screens/login/login_screen.dart';
import 'package:usermanager/widgets/codex_logo.dart';

/// Stitch splash: white canvas + centered animated Codex logo, then Hero to login.
class SplashScreen extends StatefulWidget {
  const SplashScreen({super.key});

  @override
  State<SplashScreen> createState() => _SplashScreenState();
}

class _SplashScreenState extends State<SplashScreen> {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      unawaited(_bootstrap());
    });
  }

  Future<void> _bootstrap() async {
    final started = DateTime.now();
    final auth = context.read<AuthProvider>();
    final restored = await auth.restoreSession();

    // Keep splash on screen until the slogan typing animation has finished,
    // even if session restore returns early.
    final remaining =
        AppConstants.splashDelay - DateTime.now().difference(started);
    if (remaining > Duration.zero) {
      await Future<void>.delayed(remaining);
    }
    if (!mounted) return;

    if (restored && auth.hasSession && auth.isAuthenticatedSession) {
      unawaited(
        Navigator.of(context).pushNamedAndRemoveUntil(
          RoleHome.routeFor(auth.user),
          (route) => false,
        ),
      );
      return;
    }

    await Navigator.of(context).pushReplacement(
      AppPageRoutes.fadeThrough(
        page: const LoginScreen(),
        duration: AppConstants.heroTransitionDuration,
        curve: Curves.easeInOutCubic,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final background = isDark ? AppColors.darkBackground : Colors.white;

    return AnnotatedRegion<SystemUiOverlayStyle>(
      value: isDark ? SystemUiOverlayStyle.light : SystemUiOverlayStyle.dark,
      child: Scaffold(
        backgroundColor: background,
        body: Center(
          child: CodexLogo(
            height: (MediaQuery.sizeOf(context).shortestSide * 0.28)
                .clamp(96.0, 148.0),
            hero: true,
            animated: true,
          ),
        ),
      ),
    );
  }
}
