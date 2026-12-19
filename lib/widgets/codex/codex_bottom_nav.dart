import 'package:flutter/material.dart';
import 'package:usermanager/core/navigation/nav_destinations.dart';
import 'package:usermanager/core/theme/app_colors.dart';
import 'package:usermanager/l10n/app_localizations.dart';
import 'package:usermanager/widgets/liquid_glass_nav_bar.dart';

/// Unified bottom nav (role dashboard): Home · Calendar · (FAB) · Reports · Settings.
class CodexBottomNav extends StatelessWidget {
  const CodexBottomNav({
    super.key,
    required this.index,
    required this.onChanged,
    this.onCenterTap,
    this.showCenter = true,
  });

  /// 0 home, 1 calendar, 2 reports, 3 settings.
  final int index;
  final ValueChanged<int> onChanged;
  final VoidCallback? onCenterTap;
  final bool showCenter;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final items = [
      NavDestination(
        id: 'home',
        icon: Icons.home_rounded,
        label: l10n.navHome,
      ),
      NavDestination(
        id: 'calendar',
        icon: Icons.calendar_month_rounded,
        label: l10n.calendarOpenAction,
      ),
      NavDestination(
        id: 'reports',
        icon: Icons.insights_rounded,
        label: l10n.navReports,
      ),
      NavDestination(
        id: 'settings',
        icon: Icons.settings_rounded,
        label: l10n.navSettings,
      ),
    ];

    return LiquidGlassNavBar(
      items: items,
      index: index.clamp(0, items.length - 1),
      onChanged: onChanged,
      centerButton: showCenter && onCenterTap != null
          ? _LegacyCenterFab(onPressed: onCenterTap!)
          : null,
    );
  }
}

class _LegacyCenterFab extends StatefulWidget {
  const _LegacyCenterFab({required this.onPressed});

  final VoidCallback onPressed;

  @override
  State<_LegacyCenterFab> createState() => _LegacyCenterFabState();
}

class _LegacyCenterFabState extends State<_LegacyCenterFab> {
  var _pressed = false;

  @override
  Widget build(BuildContext context) {
    return AnimatedScale(
      scale: _pressed ? 0.92 : 1,
      duration: const Duration(milliseconds: 120),
      child: GestureDetector(
        onTap: () {
          setState(() => _pressed = true);
          Future<void>.delayed(const Duration(milliseconds: 100), () {
            if (mounted) setState(() => _pressed = false);
          });
          widget.onPressed();
        },
        child: Container(
          width: 50,
          height: 50,
          alignment: Alignment.center,
          decoration: BoxDecoration(
            shape: BoxShape.circle,
            gradient: const LinearGradient(
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
              colors: [
                AppColors.brandDark,
                AppColors.brand,
              ],
            ),
            boxShadow: [
              BoxShadow(
                color: AppColors.brand.withValues(alpha: 0.22),
                blurRadius: 7,
                offset: const Offset(0, 1),
              ),
            ],
            border: Border.all(
              color: Colors.white.withValues(alpha: 0.55),
              width: 2,
            ),
          ),
          child: Transform.translate(
            offset: const Offset(0, 1.5),
            child: const Icon(Icons.add_rounded, size: 26, color: Colors.white),
          ),
        ),
      ),
    );
  }
}
