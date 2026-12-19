import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:provider/provider.dart';
import 'package:usermanager/core/auth/demo_login_gate.dart';
import 'package:usermanager/core/constants/app_assets.dart';
import 'package:usermanager/core/constants/app_constants.dart';
import 'package:usermanager/core/navigation/session_navigator.dart';
import 'package:usermanager/core/theme/app_colors.dart';
import 'package:usermanager/core/utils/validators.dart';
import 'package:usermanager/data/demo_accounts.dart';
import 'package:usermanager/features/login/login_mvi.dart';
import 'package:usermanager/l10n/app_localizations.dart';
import 'package:usermanager/providers/auth_provider.dart';
import 'package:usermanager/widgets/language_switcher_button.dart';

/// CODEX login matching the attached design: brand header, form, navy footer.
///
/// On success the navy footer expands to cover the screen, then opens Home.
class LoginScreen extends StatefulWidget {
  const LoginScreen({super.key});

  @override
  State<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends State<LoginScreen>
    with SingleTickerProviderStateMixin {
  /// Tall enough for demo chips; shorter when chips are hidden.
  static const _restingPanelHeightWithDemo = 196.0;
  static const _restingPanelHeightPlain = 108.0;
  static const _coverDuration = Duration(milliseconds: 900);
  /// Deep brand panel (no slate-blue). Matches CODEX identity.
  static const _footerBrand = Color(0xFF780034);

  final _formKey = GlobalKey<FormState>();
  final _identifierController = TextEditingController();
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

  late final LoginViewModel _loginVm;
  StreamSubscription<LoginEffect>? _effectSub;

  var _autovalidateMode = AutovalidateMode.disabled;
  var _vmReady = false;

  bool get _hidePassword => _loginVm.state.hidePassword;
  bool get _rememberDevice => _loginVm.state.rememberDevice;
  bool get _isCovering => _loginVm.state.isCovering;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (_vmReady) return;
    _loginVm = LoginViewModel(context.read<AuthProvider>());
    _loginVm.addListener(_onLoginVm);
    _effectSub = _loginVm.effects.listen(_onLoginEffect);
    _vmReady = true;
  }

  void _onLoginVm() {
    if (mounted) setState(() {});
  }

  void _onLoginEffect(LoginEffect effect) {
    switch (effect) {
      case LoginNavigateHomeEffect(:final route):
        unawaited(_playCoverAndOpenHome(route));
      case LoginToastEffect(:final message):
        _toast(message);
    }
  }

  @override
  void dispose() {
    _effectSub?.cancel();
    if (_vmReady) {
      _loginVm.removeListener(_onLoginVm);
      _loginVm.dispose();
    }
    _coverController.dispose();
    _identifierController.dispose();
    _passwordController.dispose();
    _passwordFocus.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    if (!_vmReady || !_loginVm.state.canSubmit) return;

    FocusScope.of(context).unfocus();
    setState(() => _autovalidateMode = AutovalidateMode.onUserInteraction);

    final form = _formKey.currentState;
    if (form == null || !form.validate()) return;

    await _loginVm.dispatch(
      LoginSubmitIntent(
        identifier: _identifierController.text.trim(),
        password: _passwordController.text,
      ),
    );
  }

  Future<void> _enterDemo(DemoAccount account) async {
    if (!_vmReady || !_loginVm.state.canSubmit) return;
    await _loginVm.dispatch(LoginDemoIntent(account));
  }

  Future<void> _playCoverAndOpenHome(String route) async {
    await _coverController.forward();
    if (!mounted) return;
    await Future<void>.delayed(const Duration(milliseconds: 450));
    if (!mounted) return;
    _loginVm.markCoverFinished();
    SessionNavigator.reset();
    unawaited(
      Navigator.of(context, rootNavigator: true).pushNamedAndRemoveUntil(
        route,
        (route) => false,
        arguments: const {'fromLogin': true},
      ),
    );
  }

  void _toast(String message) {
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(SnackBar(content: Text(message)));
  }

  InputDecoration _fieldDecoration({
    required String hint,
    required Widget prefix,
    Widget? suffix,
  }) {
    final dark = Theme.of(context).brightness == Brightness.dark;
    return InputDecoration(
      hintText: hint,
      prefixIcon: prefix,
      suffixIcon: suffix,
      filled: true,
      fillColor: dark ? AppColors.darkMutedFill : const Color(0xFFF2F3F7),
      contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 16),
      border: OutlineInputBorder(
        borderRadius: BorderRadius.circular(16),
        borderSide: BorderSide(
          color: dark ? AppColors.darkBorder : const Color(0xFFE5E7EB),
        ),
      ),
      enabledBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(16),
        borderSide: BorderSide(
          color: dark ? AppColors.darkBorder : const Color(0xFFE5E7EB),
        ),
      ),
      focusedBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(16),
        borderSide: const BorderSide(color: AppColors.brand, width: 1.4),
      ),
      errorBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(16),
        borderSide: const BorderSide(color: AppColors.error),
      ),
      focusedErrorBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(16),
        borderSide: const BorderSide(color: AppColors.error),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final auth = context.watch<AuthProvider>();
    final size = MediaQuery.sizeOf(context);
    final bottomInset = MediaQuery.paddingOf(context).bottom;
    final topInset = MediaQuery.paddingOf(context).top;
    final keyboardInset = MediaQuery.viewInsetsOf(context).bottom;
    final keyboardOpen = keyboardInset > 0;
    final dark = Theme.of(context).brightness == Brightness.dark;
    final canvas = dark ? AppColors.darkBackground : Colors.white;

    return AnnotatedRegion<SystemUiOverlayStyle>(
      value: SystemUiOverlayStyle.light,
      child: GestureDetector(
        onTap: () => FocusManager.instance.primaryFocus?.unfocus(),
        child: Scaffold(
          backgroundColor: canvas,
          // Keep the navy footer from riding up over the fields with the keyboard.
          resizeToAvoidBottomInset: false,
          body: AnimatedBuilder(
            animation: _coverAnimation,
            builder: (context, child) {
              final cover = _coverAnimation.value;
              final restingPanelHeight = DemoLoginGate.isAvailable
                  ? _restingPanelHeightWithDemo
                  : _restingPanelHeightPlain;
              final panelHeight =
                  restingPanelHeight +
                  (size.height - restingPanelHeight) * cover;
              final showRestingFooter = !keyboardOpen || cover > 0.01;
              final formBottomPad = keyboardOpen
                  ? keyboardInset + 24
                  : restingPanelHeight * 0.92 + 12;

              return Stack(
                children: [
                  Positioned.fill(
                    child: ColoredBox(
                      color: canvas,
                      child: Column(
                        children: [
                          _BrandTopBar(topInset: topInset),
                          Expanded(
                            child: Form(
                              key: _formKey,
                              autovalidateMode: _autovalidateMode,
                              child: SingleChildScrollView(
                                keyboardDismissBehavior:
                                    ScrollViewKeyboardDismissBehavior.onDrag,
                                padding: EdgeInsets.fromLTRB(
                                  24,
                                  18,
                                  24,
                                  formBottomPad,
                                ),
                                child: Column(
                                  crossAxisAlignment:
                                      CrossAxisAlignment.stretch,
                                  children: [
                                    const SizedBox(height: 8),
                                    Center(
                                      child: Image.asset(
                                        AppAssets.markO,
                                        height: size.width < 360 ? 72 : 96,
                                        fit: BoxFit.contain,
                                        filterQuality: FilterQuality.medium,
                                        isAntiAlias: true,
                                        gaplessPlayback: true,
                                        errorBuilder: (_, _, _) =>
                                            const SizedBox.shrink(),
                                      ),
                                    ),
                                    if ((_vmReady
                                            ? _loginVm.state.errorMessage
                                            : null) !=
                                        null) ...[
                                      const SizedBox(height: 16),
                                      _ErrorBanner(
                                        message: _loginVm.state.errorMessage!,
                                      ),
                                    ] else if (auth.errorMessage != null) ...[
                                      const SizedBox(height: 16),
                                      _ErrorBanner(
                                        message: auth.errorMessage!,
                                      ),
                                    ],
                                    const SizedBox(height: 28),
                                    Text(
                                      l10n.emailOrPhoneLabel,
                                      style: TextStyle(
                                        fontSize: 12,
                                        fontWeight: FontWeight.w700,
                                        color: AppColors.textPrimaryOf(
                                          context,
                                        ),
                                      ),
                                    ),
                                    const SizedBox(height: 8),
                                    TextFormField(
                                      controller: _identifierController,
                                      keyboardType: TextInputType.emailAddress,
                                      textInputAction: TextInputAction.next,
                                      autocorrect: false,
                                      onChanged: (_) => auth.clearErrors(),
                                      onFieldSubmitted: (_) =>
                                          _passwordFocus.requestFocus(),
                                      validator: (value) =>
                                          Validators.emailOrPhone(
                                        value,
                                        requiredMessage:
                                            l10n.identifierRequired,
                                        invalidMessage:
                                            l10n.identifierInvalid,
                                      ),
                                      decoration: _fieldDecoration(
                                        hint: l10n.emailOrPhoneHint,
                                        prefix: Icon(
                                          Icons.person_outline_rounded,
                                          color: AppColors.textSecondaryOf(
                                            context,
                                          ),
                                        ),
                                      ),
                                    ),
                                    const SizedBox(height: 14),
                                    Row(
                                      children: [
                                        Text(
                                          l10n.passwordLabel,
                                          style: TextStyle(
                                            fontSize: 12,
                                            fontWeight: FontWeight.w700,
                                            color: AppColors.textPrimaryOf(
                                              context,
                                            ),
                                          ),
                                        ),
                                        const Spacer(),
                                        TextButton(
                                          onPressed: () =>
                                              _toast(l10n.forgotPassword),
                                          style: TextButton.styleFrom(
                                            foregroundColor: AppColors.brand,
                                            padding: EdgeInsets.zero,
                                            minimumSize: Size.zero,
                                            tapTargetSize:
                                                MaterialTapTargetSize
                                                    .shrinkWrap,
                                          ),
                                          child: Text(
                                            l10n.forgotPassword,
                                            style: const TextStyle(
                                              fontSize: 12,
                                              fontWeight: FontWeight.w800,
                                            ),
                                          ),
                                        ),
                                      ],
                                    ),
                                    const SizedBox(height: 8),
                                    TextFormField(
                                      controller: _passwordController,
                                      focusNode: _passwordFocus,
                                      obscureText: _hidePassword,
                                      textInputAction: TextInputAction.done,
                                      onChanged: (_) => auth.clearErrors(),
                                      onFieldSubmitted: (_) =>
                                          unawaited(_submit()),
                                      validator: (value) => Validators.password(
                                        value,
                                        requiredMessage:
                                            l10n.passwordRequired,
                                        tooShortMessage:
                                            l10n.passwordTooShort,
                                      ),
                                      decoration: _fieldDecoration(
                                        hint: l10n.passwordHint,
                                        prefix: Icon(
                                          Icons.lock_outline_rounded,
                                          color: AppColors.textSecondaryOf(
                                            context,
                                          ),
                                        ),
                                        suffix: IconButton(
                                          onPressed: () {
                                            unawaited(
                                              _loginVm.dispatch(
                                                const LoginTogglePasswordIntent(),
                                              ),
                                            );
                                          },
                                          icon: Icon(
                                            _hidePassword
                                                ? Icons
                                                    .visibility_off_outlined
                                                : Icons.visibility_outlined,
                                            color: AppColors.textSecondaryOf(
                                              context,
                                            ),
                                          ),
                                        ),
                                      ),
                                    ),
                                    const SizedBox(height: 12),
                                    Row(
                                      children: [
                                        SizedBox(
                                          width: 20,
                                          height: 20,
                                          child: Checkbox(
                                            value: _rememberDevice,
                                            onChanged: (_) {
                                              unawaited(
                                                _loginVm.dispatch(
                                                  const LoginToggleRememberIntent(),
                                                ),
                                              );
                                            },
                                            activeColor: AppColors.brand,
                                            checkColor: Colors.white,
                                            shape: RoundedRectangleBorder(
                                              borderRadius:
                                                  BorderRadius.circular(5),
                                            ),
                                            materialTapTargetSize:
                                                MaterialTapTargetSize
                                                    .shrinkWrap,
                                          ),
                                        ),
                                        const SizedBox(width: 8),
                                        Flexible(
                                          child: Text(
                                            l10n.rememberDevice,
                                            maxLines: 2,
                                            overflow: TextOverflow.ellipsis,
                                            style: TextStyle(
                                              fontSize: 12.5,
                                              fontWeight: FontWeight.w500,
                                              color:
                                                  AppColors.textSecondaryOf(
                                                context,
                                              ),
                                            ),
                                          ),
                                        ),
                                      ],
                                    ),
                                    const SizedBox(height: 16),
                                    Row(
                                      children: [
                                        Expanded(
                                          child: SizedBox(
                                            height: 52,
                                            child: DecoratedBox(
                                              decoration: BoxDecoration(
                                                borderRadius:
                                                    BorderRadius.circular(16),
                                                gradient: const LinearGradient(
                                                  colors: [
                                                    AppColors.brand,
                                                    AppColors.brandDark,
                                                  ],
                                                ),
                                                boxShadow: [
                                                  BoxShadow(
                                                    color: AppColors.brand
                                                        .withValues(
                                                      alpha: 0.35,
                                                    ),
                                                    blurRadius: 18,
                                                    offset:
                                                        const Offset(0, 8),
                                                  ),
                                                ],
                                              ),
                                              child: FilledButton(
                                                onPressed: auth.isLoading
                                                    ? null
                                                    : () =>
                                                        unawaited(_submit()),
                                                style: FilledButton.styleFrom(
                                                  backgroundColor:
                                                      Colors.transparent,
                                                  shadowColor:
                                                      Colors.transparent,
                                                  foregroundColor:
                                                      Colors.white,
                                                  shape:
                                                      RoundedRectangleBorder(
                                                    borderRadius:
                                                        BorderRadius.circular(
                                                      16,
                                                    ),
                                                  ),
                                                ),
                                                child: auth.isLoading
                                                    ? Row(
                                                        mainAxisAlignment:
                                                            MainAxisAlignment
                                                                .center,
                                                        children: [
                                                          const SizedBox(
                                                            width: 18,
                                                            height: 18,
                                                            child:
                                                                CircularProgressIndicator(
                                                              strokeWidth:
                                                                  2.2,
                                                              color: Colors
                                                                  .white,
                                                            ),
                                                          ),
                                                          const SizedBox(
                                                            width: 10,
                                                          ),
                                                          Flexible(
                                                            child: Text(
                                                              l10n
                                                                  .authenticating,
                                                              maxLines: 1,
                                                              overflow:
                                                                  TextOverflow
                                                                      .ellipsis,
                                                            ),
                                                          ),
                                                        ],
                                                      )
                                                    : FittedBox(
                                                        fit: BoxFit.scaleDown,
                                                        child: Row(
                                                          mainAxisAlignment:
                                                              MainAxisAlignment
                                                                  .center,
                                                          mainAxisSize:
                                                              MainAxisSize
                                                                  .min,
                                                          children: [
                                                            Text(
                                                              l10n
                                                                  .loginAction,
                                                              style:
                                                                  const TextStyle(
                                                                fontWeight:
                                                                    FontWeight
                                                                        .w800,
                                                                fontSize: 14,
                                                              ),
                                                            ),
                                                            Text(
                                                              ' / ${l10n.loginActionAr}',
                                                              style:
                                                                  TextStyle(
                                                                fontWeight:
                                                                    FontWeight
                                                                        .w500,
                                                                color: Colors
                                                                    .white
                                                                    .withValues(
                                                                  alpha: 0.9,
                                                                ),
                                                                fontSize: 13,
                                                              ),
                                                            ),
                                                            const SizedBox(
                                                              width: 6,
                                                            ),
                                                            const Icon(
                                                              Icons
                                                                  .arrow_forward_rounded,
                                                              size: 18,
                                                            ),
                                                          ],
                                                        ),
                                                      ),
                                              ),
                                            ),
                                          ),
                                        ),
                                        const SizedBox(width: 10),
                                        SizedBox(
                                          width: 52,
                                          height: 52,
                                          child: OutlinedButton(
                                            onPressed: () {
                                              _toast(
                                                l10n.socialAuthComingSoon(
                                                  l10n.biometricSignIn,
                                                ),
                                              );
                                            },
                                            style: OutlinedButton.styleFrom(
                                              padding: EdgeInsets.zero,
                                              backgroundColor: dark
                                                  ? AppColors.darkSurface
                                                  : Colors.white,
                                              side: BorderSide(
                                                color: dark
                                                    ? AppColors.darkBorder
                                                    : const Color(0xFFE5E7EB),
                                              ),
                                              shape: RoundedRectangleBorder(
                                                borderRadius:
                                                    BorderRadius.circular(16),
                                              ),
                                            ),
                                            child: Icon(
                                              Icons.fingerprint_rounded,
                                              color: AppColors
                                                  .textPrimaryOf(context),
                                            ),
                                          ),
                                        ),
                                      ],
                                    ),
                                    const SizedBox(height: 22),
                                    Row(
                                      children: [
                                        Expanded(
                                          child: Divider(
                                            color: dark
                                                ? AppColors.darkBorder
                                                : const Color(0xFFE5E7EB),
                                          ),
                                        ),
                                        Padding(
                                          padding: const EdgeInsets.symmetric(
                                            horizontal: 12,
                                          ),
                                          child: Text(
                                            l10n.continueWith,
                                            style: TextStyle(
                                              fontSize: 12,
                                              fontWeight: FontWeight.w600,
                                              color: AppColors
                                                  .textSecondaryOf(context),
                                            ),
                                          ),
                                        ),
                                        Expanded(
                                          child: Divider(
                                            color: dark
                                                ? AppColors.darkBorder
                                                : const Color(0xFFE5E7EB),
                                          ),
                                        ),
                                      ],
                                    ),
                                    const SizedBox(height: 14),
                                    Row(
                                      children: [
                                        Expanded(
                                          child: _SocialButton(
                                            label: l10n.googleSignIn,
                                            onPressed: () {
                                              _toast(
                                                l10n.socialAuthComingSoon(
                                                  l10n.googleSignIn,
                                                ),
                                              );
                                            },
                                            leading: const Icon(
                                              Icons.g_mobiledata_rounded,
                                              size: 22,
                                              color: Color(0xFF4285F4),
                                            ),
                                          ),
                                        ),
                                        const SizedBox(width: 10),
                                        Expanded(
                                          child: _SocialButton(
                                            label: l10n.appleSignIn,
                                            onPressed: () {
                                              _toast(
                                                l10n.socialAuthComingSoon(
                                                  l10n.appleSignIn,
                                                ),
                                              );
                                            },
                                            leading: Icon(
                                              Icons.apple,
                                              size: 20,
                                              color: AppColors
                                                  .textPrimaryOf(context),
                                            ),
                                          ),
                                        ),
                                      ],
                                    ),
                                  ],
                                ),
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                  if (showRestingFooter)
                    Align(
                      alignment: Alignment.bottomCenter,
                      child: SizedBox(
                        height: panelHeight,
                        width: double.infinity,
                        child: ClipPath(
                          clipper: _RoundedTopClipper(
                            radius: 36 * (1 - cover),
                          ),
                          child: ColoredBox(
                            color: _footerBrand,
                            child: cover < 0.35
                                ? _NavyFooterPane(
                                    bottomInset: bottomInset,
                                    enabled:
                                        !auth.isLoading && !_isCovering,
                                    onDemoAccount: DemoLoginGate.isAvailable
                                        ? (account) =>
                                            unawaited(_enterDemo(account))
                                        : null,
                                  )
                                : _NavySuccessPane(
                                    opacity: ((cover - 0.20) / 0.88).clamp(
                                      0.0,
                                      1.0,
                                    ),
                                    bottomInset: bottomInset,
                                  ),
                          ),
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

class _BrandTopBar extends StatelessWidget {
  const _BrandTopBar({required this.topInset});

  final double topInset;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: EdgeInsets.fromLTRB(20, topInset + 10, 20, 16),
      decoration: const BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: [AppColors.brand, AppColors.brandDark],
        ),
        borderRadius: BorderRadius.vertical(bottom: Radius.circular(28)),
        // No drop shadow under the curve — it stacked with the rounded edge
        // and looked like two parallel lines above the form.
      ),
      // Keep wordmark physically top-left in both AR/EN; language stays opposite.
      child: const Directionality(
        textDirection: TextDirection.ltr,
        child: Row(
          children: [
            _LoginWordmark(),
            Spacer(),
            LanguageSwitcherButton(onBrand: true),
          ],
        ),
      ),
    );
  }
}

class _LoginWordmark extends StatelessWidget {
  const _LoginWordmark();

  static const double _height = 18;
  static const double _aspect = 1423 / 400;

  @override
  Widget build(BuildContext context) {
    final logo = SizedBox(
      height: _height,
      width: _height * _aspect,
      child: Image.asset(
        AppAssets.wordmarkWhite,
        fit: BoxFit.contain,
        alignment: Alignment.centerLeft,
        // srcIn uses the asset alpha; medium filter avoids soft white fringe.
        filterQuality: FilterQuality.medium,
        isAntiAlias: true,
        gaplessPlayback: true,
        color: Colors.white,
        colorBlendMode: BlendMode.srcIn,
        errorBuilder: (_, _, _) => const SizedBox.shrink(),
      ),
    );

    return Hero(
      tag: AppConstants.logoHeroTag,
      createRectTween: (begin, end) {
        return MaterialRectArcTween(begin: begin, end: end);
      },
      child: Material(type: MaterialType.transparency, child: logo),
    );
  }
}

class _NavyFooterPane extends StatelessWidget {
  const _NavyFooterPane({
    required this.bottomInset,
    required this.enabled,
    this.onDemoAccount,
  });

  final double bottomInset;
  final bool enabled;
  final ValueChanged<DemoAccount>? onDemoAccount;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);

    final hasDemo = onDemoAccount != null;

    return Padding(
      padding: EdgeInsets.fromLTRB(
        20,
        hasDemo ? 12 : 8,
        20,
        bottomInset + (hasDemo ? 8 : 6),
      ),
      child: Column(
        mainAxisAlignment: hasDemo
            ? MainAxisAlignment.spaceBetween
            : MainAxisAlignment.end,
        children: [
          Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Container(
                width: 44,
                height: 4,
                decoration: BoxDecoration(
                  color: Colors.white.withValues(alpha: 0.18),
                  borderRadius: BorderRadius.circular(999),
                ),
              ),
              if (hasDemo) const SizedBox(height: 10),
              if (hasDemo)
                Container(
                  padding: const EdgeInsetsDirectional.fromSTEB(
                    12,
                    10,
                    10,
                    10,
                  ),
                  decoration: BoxDecoration(
                    color: Colors.white.withValues(alpha: 0.06),
                    borderRadius: BorderRadius.circular(14),
                    border: Border.all(
                      color: Colors.white.withValues(alpha: 0.08),
                    ),
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      Row(
                        children: [
                          Container(
                            width: 8,
                            height: 8,
                            decoration: const BoxDecoration(
                              color: AppColors.brand,
                              shape: BoxShape.circle,
                            ),
                          ),
                          const SizedBox(width: 8),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  l10n.demoLoginTitle,
                                  maxLines: 1,
                                  overflow: TextOverflow.ellipsis,
                                  style: const TextStyle(
                                    color: Colors.white,
                                    fontSize: 11,
                                    fontWeight: FontWeight.w800,
                                  ),
                                ),
                                Text(
                                  l10n.demoLoginSubtitle,
                                  maxLines: 2,
                                  overflow: TextOverflow.ellipsis,
                                  style: TextStyle(
                                    color: Colors.white.withValues(
                                      alpha: 0.55,
                                    ),
                                    fontSize: 10,
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 8),
                      Wrap(
                        spacing: 6,
                        runSpacing: 6,
                        children: [
                          for (final account in DemoAccounts.all)
                            _DemoChip(
                              label: _demoChipLabel(account),
                              highlighted:
                                  account == DemoAccounts.employee,
                              enabled: enabled,
                              onTap: () => onDemoAccount!(account),
                            ),
                        ],
                      ),
                    ],
                  ),
                ),
            ],
          ),
          Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Text.rich(
                TextSpan(
                  style: TextStyle(
                    color: Colors.white.withValues(alpha: 0.55),
                    fontSize: 12,
                  ),
                  children: _contactAdminSpans(l10n.noCredentialsContactAdmin),
                ),
                textAlign: TextAlign.center,
              ),
              const SizedBox(height: 8),
              Container(
                width: 120,
                height: 5,
                decoration: BoxDecoration(
                  color: AppColors.brand.withValues(alpha: 0.55),
                  borderRadius: BorderRadius.circular(999),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

String _demoChipLabel(DemoAccount account) {
  if (account == DemoAccounts.generalManager) return 'Admin';
  if (account == DemoAccounts.departmentManager) return 'Manager';
  return 'Sarah';
}

List<InlineSpan> _contactAdminSpans(String full) {
  final q = full.indexOf('?');
  if (q < 0 || q >= full.length - 1) {
    return [TextSpan(text: full)];
  }
  return [
    TextSpan(text: '${full.substring(0, q + 1)} '),
    TextSpan(
      text: full.substring(q + 1).trim(),
      style: const TextStyle(
        color: AppColors.brand,
        fontWeight: FontWeight.w700,
      ),
    ),
  ];
}

class _DemoChip extends StatelessWidget {
  const _DemoChip({
    required this.label,
    required this.highlighted,
    required this.enabled,
    required this.onTap,
  });

  final String label;
  final bool highlighted;
  final bool enabled;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Material(
      color: highlighted
          ? AppColors.brand
          : Colors.white.withValues(alpha: 0.12),
      borderRadius: BorderRadius.circular(10),
      child: InkWell(
        onTap: enabled ? onTap : null,
        borderRadius: BorderRadius.circular(10),
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
          child: Text(
            label,
            style: TextStyle(
              color: highlighted
                  ? Colors.white
                  : Colors.white.withValues(alpha: 0.85),
              fontSize: 10,
              fontWeight: FontWeight.w700,
            ),
          ),
        ),
      ),
    );
  }
}

class _SocialButton extends StatelessWidget {
  const _SocialButton({
    required this.label,
    required this.onPressed,
    required this.leading,
  });

  final String label;
  final VoidCallback onPressed;
  final Widget leading;

  @override
  Widget build(BuildContext context) {
    final dark = Theme.of(context).brightness == Brightness.dark;
    return OutlinedButton(
      onPressed: onPressed,
      style: OutlinedButton.styleFrom(
        foregroundColor: AppColors.textPrimaryOf(context),
        backgroundColor: dark ? AppColors.darkSurface : Colors.white,
        side: BorderSide(
          color: dark ? AppColors.darkBorder : const Color(0xFFE5E7EB),
        ),
        padding: const EdgeInsets.symmetric(vertical: 12),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          leading,
          const SizedBox(width: 6),
          Text(
            label,
            style: const TextStyle(fontSize: 12.5, fontWeight: FontWeight.w700),
          ),
        ],
      ),
    );
  }
}

class _NavySuccessPane extends StatelessWidget {
  const _NavySuccessPane({required this.opacity, required this.bottomInset});

  final double opacity;
  final double bottomInset;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final auth = context.watch<AuthProvider>();
    final name = auth.user?.name.split(' ').first ?? '';

    return Opacity(
      opacity: opacity,
      child: Padding(
        padding: EdgeInsets.fromLTRB(28, 72, 28, bottomInset + 24),
        child: Column(
          children: [
            const Spacer(),
            Container(
              width: 80,
              height: 80,
              decoration: BoxDecoration(
                color: AppColors.brand.withValues(alpha: 0.2),
                shape: BoxShape.circle,
                border: Border.all(color: AppColors.brand, width: 2),
              ),
              child: const Icon(
                Icons.check_circle_rounded,
                color: AppColors.brand,
                size: 42,
              ),
            ),
            const SizedBox(height: 18),
            Text(
              name.isEmpty
                  ? l10n.loginSuccessTitle
                  : '${l10n.welcomeBack}, $name!',
              textAlign: TextAlign.center,
              style: const TextStyle(
                color: Colors.white,
                fontSize: 24,
                fontWeight: FontWeight.w800,
              ),
            ),
            const SizedBox(height: 8),
            Text(
              l10n.loginSuccessSubtitle,
              textAlign: TextAlign.center,
              style: TextStyle(
                color: AppColors.brand.withValues(alpha: 0.75),
                fontSize: 13,
                fontWeight: FontWeight.w600,
              ),
            ),
            const SizedBox(height: 22),
            ClipRRect(
              borderRadius: const BorderRadius.all(Radius.circular(999)),
              child: LinearProgressIndicator(
                value: opacity,
                minHeight: 6,
                backgroundColor: Colors.white.withValues(alpha: 0.12),
                color: AppColors.brand,
              ),
            ),
            const Spacer(),
          ],
        ),
      ),
    );
  }
}

class _ErrorBanner extends StatelessWidget {
  const _ErrorBanner({required this.message});

  final String message;

  @override
  Widget build(BuildContext context) {
    return DecoratedBox(
      decoration: BoxDecoration(
        color: AppColors.error.withValues(alpha: 0.08),
        borderRadius: const BorderRadius.all(Radius.circular(12)),
        border: Border.all(color: AppColors.error.withValues(alpha: 0.25)),
      ),
      child: Padding(
        padding: const EdgeInsets.all(12),
        child: Text(
          message,
          style: const TextStyle(color: AppColors.error, fontSize: 13),
        ),
      ),
    );
  }
}

/// Matches login.zip footer: `rounded-t-[36px]`, flattens during cover expand.
class _RoundedTopClipper extends CustomClipper<Path> {
  const _RoundedTopClipper({required this.radius});

  final double radius;

  @override
  Path getClip(Size size) {
    final r = radius.clamp(0.0, 48.0);
    return Path()
      ..addRRect(
        RRect.fromRectAndCorners(
          Offset.zero & size,
          topLeft: Radius.circular(r),
          topRight: Radius.circular(r),
        ),
      );
  }

  @override
  bool shouldReclip(covariant _RoundedTopClipper oldClipper) {
    return oldClipper.radius != radius;
  }
}
