import 'package:flutter/material.dart';
import 'package:usermanager/core/navigation/codex_nav_metrics.dart';

/// Injects a reserved bottom inset for the liquid-glass nav into [MediaQuery]
/// and applies it via [SafeArea], so shell tab content ends above the bar.
///
/// Use as the Scaffold `body` wrapper on screens that set `extendBody: true`
/// with [CodexCenterFabNav] / [CodexBottomNav]. Does not alter nav chrome.
class CodexShellBody extends StatelessWidget {
  const CodexShellBody({
    super.key,
    required this.child,
    this.maintainTop = true,
  });

  final Widget child;

  /// When false, also clears top safe padding (rare; most shells handle top).
  final bool maintainTop;

  @override
  Widget build(BuildContext context) {
    final media = MediaQuery.of(context);
    final reserved = CodexNavMetrics.contentBottomInset(context);

    return MediaQuery(
      data: media.copyWith(
        padding: media.padding.copyWith(bottom: reserved),
        viewPadding: media.viewPadding.copyWith(bottom: reserved),
      ),
      child: SafeArea(
        top: !maintainTop,
        left: false,
        right: false,
        bottom: true,
        child: child,
      ),
    );
  }
}
