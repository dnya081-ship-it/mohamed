import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:provider/provider.dart';
import 'package:usermanager/core/constants/app_routes.dart';
import 'package:usermanager/core/theme/app_colors.dart';
import 'package:usermanager/core/utils/helpers.dart';
import 'package:usermanager/core/utils/validators.dart';
import 'package:usermanager/l10n/app_localizations.dart';
import 'package:usermanager/providers/auth_provider.dart';
import 'package:usermanager/widgets/app_text_field.dart';
import 'package:usermanager/widgets/codex_logo.dart';
import 'package:usermanager/widgets/sign_in_wave_clipper.dart';
import 'package:usermanager/widgets/social_auth_button.dart';

/// Wave sign-in screen: credentials + social auth in the white top area.
///
/// After a successful login the navy panel expands upward and covers the
/// whole screen before navigating home.
class SignInScreen extends StatefulWidget {
  const SignInScreen({super.key});

  @override
  State<SignInScreen> createState() => _SignInScreenState();
}

class _SignInScreenState extends State<SignInScreen>
    with SingleTickerProviderStateMixin {
  static const _restingPanelFactor = 0.48;
  static const _coverDuration = Duration(milliseconds: 900);

  final _formKey = GlobalKey<FormState>();
  final _phoneController = TextEditingController();
  final _passwordController = TextEditingController();
  final _passwordFocus = FocusNode();

  late final AnimationController _coverController = AnimationController(
    vsync: this,
    duration: _coverDuration,
  );
  late final Animation<double> _coverAnimation = CurvedAnimation(
    parent: _coverController,
    curve: Curves.easeInOutCubic,
  );

  var _autovalidateMode = AutovalidateMode.disabled;
  var _hidePassword = true;
  var _isCovering = false;

  @override
  void dispose() {
    _coverController.dispose();
    _phoneController.dispose();
    _passwordController.dispose();
    _passwordFocus.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    if (_isCovering) return;
    final auth = context.read<AuthProvider>();
    if (auth.isLoading) return;

    FocusScope.of(context).unfocus();
    setState(() {
      _autovalidateMode = AutovalidateMode.onUserInteraction;
    });

    final form = _formKey.currentState;
    if (form == null || !form.validate()) return;

    final signedIn = await auth.login(
      identifier: _phoneController.text.trim(),
      password: _passwordController.text,
    );
    if (!mounted || !signedIn) return;
    await _playCoverAndOpenHome();
  }

  Future<void> _playCoverAndOpenHome() async {
    setState(() => _isCovering = true);
    await _coverController.forward();
    if (!mounted) return;
    unawaited(
      Navigator.of(context).pushNamedAndRemoveUntil(
        AppRoutes.home,
        (route) => false,
        arguments: const {'fromLogin': true},
      ),
    );
  }

  void _showSocialComingSoon(String provider) {
    final message = AppLocalizations.of(context).socialAuthComingSoon(provider);
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(SnackBar(content: Text(message)));
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final auth = context.watch<AuthProvider>();
    final size = MediaQuery.sizeOf(context);
    final viewPadding = MediaQuery.paddingOf(context);

    return AnnotatedRegion<SystemUiOverlayStyle>(
      value: _isCovering
          ? SystemUiOverlayStyle.light
          : SystemUiOverlayStyle.dark,
      child: GestureDetector(
        onTap: () => FocusManager.instance.primaryFocus?.unfocus(),
        child: Scaffold(
          backgroundColor: Colors.white,
          body: AnimatedBuilder(
            animation: _coverAnimation,
            builder: (context, child) {
              final cover = _coverAnimation.value;
              final panelFactor =
                  _restingPanelFactor + (1 - _restingPanelFactor) * cover;
              final panelHeight = size.height * panelFactor;

              return Stack(
                children: [
                  Positioned.fill(
                    child: ColoredBox(
                      color: Colors.white,
                      child: _TopCredentialsPanel(
                        formKey: _formKey,
                        autovalidateMode: _autovalidateMode,
                        phoneController: _phoneController,
                        passwordController: _passwordController,
                        passwordFocus: _passwordFocus,
                        hidePassword: _hidePassword,
                        auth: auth,
                        bottomReserve: panelHeight * 0.22,
                        onTogglePassword: () {
                          setState(() => _hidePassword = !_hidePassword);
                        },
                        onSubmit: () => unawaited(_submit()),
                        onGoogle: () =>
                            _showSocialComingSoon(l10n.googleSignIn),
                        onApple: () => _showSocialComingSoon(l10n.appleSignIn),
                        onBiometric: () {
                          _showSocialComingSoon(l10n.biometricSignIn);
                        },
                      ),
                    ),
                  ),
                  Align(
                    alignment: Alignment.bottomCenter,
                    child: SizedBox(
                      height: panelHeight,
                      width: double.infinity,
                      child: ClipPath(
                        clipper: SignInWaveClipper(flatten: cover),
                        child: ColoredBox(
                          color: AppColors.signInNavy,
                          child: IgnorePointer(
                            ignoring: cover > 0.05,
                            child: Opacity(
                              opacity: (1 - cover * 1.4).clamp(0.0, 1.0),
                              child: _BottomStoryPanel(
                                topInset: 56 * (1 - cover),
                                bottomInset: viewPadding.bottom + 20,
                                isLoading: auth.isLoading,
                                onStart: () => unawaited(_submit()),
                              ),
                            ),
                          ),
                        ),
                      ),
                    ),
                  ),
                  if (cover > 0.15)
                    Positioned.fill(
                      child: IgnorePointer(
                        child: Opacity(
                          opacity: ((cover - 0.15) / 0.85).clamp(0.0, 1.0),
                          child: const Center(child: CodexLogo(height: 42)),
                        ),
                      ),
                    ),
                ],
              );
            },
          ),
        ),
      ),
    );
  }
}

class _TopCredentialsPanel extends StatelessWidget {
  const _TopCredentialsPanel({
    required this.formKey,
    required this.autovalidateMode,
    required this.phoneController,
    required this.passwordController,
    required this.passwordFocus,
    required this.hidePassword,
    required this.auth,
    required this.bottomReserve,
    required this.onTogglePassword,
    required this.onSubmit,
    required this.onGoogle,
    required this.onApple,
    required this.onBiometric,
  });

  final GlobalKey<FormState> formKey;
  final AutovalidateMode autovalidateMode;
  final TextEditingController phoneController;
  final TextEditingController passwordController;
  final FocusNode passwordFocus;
  final bool hidePassword;
  final AuthProvider auth;
  final double bottomReserve;
  final VoidCallback onTogglePassword;
  final VoidCallback onSubmit;
  final VoidCallback onGoogle;
  final VoidCallback onApple;
  final VoidCallback onBiometric;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);

    return SafeArea(
      bottom: false,
      child: SingleChildScrollView(
        padding: EdgeInsets.fromLTRB(20, 4, 20, bottomReserve + 12),
        child: Form(
          key: formKey,
          autovalidateMode: autovalidateMode,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Row(
                children: [
                  IconButton(
                    onPressed: () => Navigator.of(context).maybePop(),
                    icon: const Icon(Icons.arrow_back_rounded),
                  ),
                  const SizedBox(width: 4),
                  const CodexLogo(height: 28),
                ],
              ),
              const SizedBox(height: 12),
              Text(
                l10n.signInTitle,
                style: Theme.of(context).textTheme.headlineMedium?.copyWith(
                  fontSize: 28,
                  fontWeight: FontWeight.w800,
                  color: AppColors.lightTextPrimary,
                ),
              ),
              if (auth.errorMessage != null) ...[
                const SizedBox(height: 12),
                _FormError(message: auth.errorMessage!),
              ],
              const SizedBox(height: 18),
              AppTextField(
                controller: phoneController,
                label: l10n.phoneLabel,
                useHintStyle: true,
                keyboardType: TextInputType.phone,
                textInputAction: TextInputAction.next,
                autocorrect: false,
                autofillHints: const [AutofillHints.telephoneNumber],
                validator: (value) => Validators.emailOrPhone(
                  value,
                  requiredMessage: l10n.phoneRequired,
                  invalidMessage: l10n.phoneInvalid,
                ),
                serverError: Helpers.firstFieldError(auth.fieldErrors, 'phone'),
                onChanged: (_) => auth.clearErrors(),
                onFieldSubmitted: (_) => passwordFocus.requestFocus(),
              ),
              const SizedBox(height: 12),
              AppTextField(
                controller: passwordController,
                label: l10n.passwordLabel,
                useHintStyle: true,
                focusNode: passwordFocus,
                obscureText: hidePassword,
                autocorrect: false,
                enableSuggestions: false,
                textInputAction: TextInputAction.done,
                autofillHints: const [AutofillHints.password],
                validator: (value) => Validators.password(
                  value,
                  requiredMessage: l10n.passwordRequired,
                  tooShortMessage: l10n.passwordTooShort,
                ),
                serverError: Helpers.firstFieldError(
                  auth.fieldErrors,
                  'password',
                ),
                onChanged: (_) => auth.clearErrors(),
                onFieldSubmitted: (_) => onSubmit(),
                suffixIcon: IconButton(
                  onPressed: onTogglePassword,
                  icon: Icon(
                    hidePassword
                        ? Icons.visibility_outlined
                        : Icons.visibility_off_outlined,
                    color: AppColors.lightTextSecondary,
                  ),
                ),
              ),
              const SizedBox(height: 18),
              Text(
                l10n.continueWith,
                textAlign: TextAlign.center,
                style: const TextStyle(
                  fontSize: 13,
                  fontWeight: FontWeight.w500,
                  color: AppColors.lightTextSecondary,
                ),
              ),
              const SizedBox(height: 12),
              Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  SocialAuthButton(
                    icon: Icons.g_mobiledata_rounded,
                    label: l10n.googleSignIn,
                    onPressed: onGoogle,
                  ),
                  const SizedBox(width: 12),
                  SocialAuthButton(
                    icon: Icons.apple,
                    label: l10n.appleSignIn,
                    onPressed: onApple,
                  ),
                  const SizedBox(width: 12),
                  SocialAuthButton(
                    icon: Icons.fingerprint_rounded,
                    label: l10n.biometricSignIn,
                    onPressed: onBiometric,
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _BottomStoryPanel extends StatelessWidget {
  const _BottomStoryPanel({
    required this.topInset,
    required this.bottomInset,
    required this.isLoading,
    required this.onStart,
  });

  final double topInset;
  final double bottomInset;
  final bool isLoading;
  final VoidCallback onStart;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);

    return Padding(
      padding: EdgeInsets.fromLTRB(28, topInset + 28, 28, bottomInset),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            l10n.letsConnectTitle,
            style: const TextStyle(
              color: Colors.white,
              fontSize: 30,
              fontWeight: FontWeight.w800,
              height: 1.2,
            ),
          ),
          const SizedBox(height: 12),
          Text(
            l10n.letsConnectSubtitle,
            style: const TextStyle(
              color: AppColors.signInNavyMuted,
              fontSize: 14.5,
              height: 1.5,
            ),
          ),
          const Spacer(),
          SizedBox(
            width: double.infinity,
            height: 54,
            child: FilledButton(
              onPressed: isLoading ? null : onStart,
              style: FilledButton.styleFrom(
                backgroundColor: AppColors.brand,
                foregroundColor: Colors.white,
                disabledBackgroundColor: AppColors.brand.withValues(
                  alpha: 0.55,
                ),
                shape: const StadiumBorder(),
                textStyle: const TextStyle(
                  fontSize: 16,
                  fontWeight: FontWeight.w700,
                ),
              ),
              child: isLoading
                  ? const SizedBox(
                      width: 22,
                      height: 22,
                      child: CircularProgressIndicator(
                        strokeWidth: 2.4,
                        color: Colors.white,
                      ),
                    )
                  : Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Text(l10n.letsStart),
                        const SizedBox(width: 8),
                        const Icon(Icons.arrow_forward_rounded, size: 20),
                      ],
                    ),
            ),
          ),
        ],
      ),
    );
  }
}

class _FormError extends StatelessWidget {
  const _FormError({required this.message});

  final String message;

  @override
  Widget build(BuildContext context) {
    return DecoratedBox(
      decoration: BoxDecoration(
        color: AppColors.error.withValues(alpha: 0.08),
        borderRadius: const BorderRadius.all(Radius.circular(12)),
        border: Border.all(color: AppColors.error.withValues(alpha: 0.28)),
      ),
      child: Padding(
        padding: const EdgeInsets.all(12),
        child: Text(
          message,
          style: Theme.of(context).textTheme.bodyMedium
              ?.copyWith(color: AppColors.error, fontSize: 14),
        ),
      ),
    );
  }
}
