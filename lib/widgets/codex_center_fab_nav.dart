import 'package:flutter/material.dart';
import 'package:usermanager/core/auth/authorization.dart';
import 'package:usermanager/core/constants/app_routes.dart';
import 'package:usermanager/core/navigation/nav_destinations.dart';
import 'package:usermanager/core/theme/app_colors.dart';
import 'package:usermanager/l10n/app_localizations.dart';
import 'package:usermanager/models/user_model.dart';
import 'package:usermanager/widgets/codex_list_divider.dart';
import 'package:usermanager/widgets/liquid_glass_nav_bar.dart';

/// Center-docked FAB bottom navigation — liquid glass / gooey redesign.
class CodexCenterFabNav extends StatelessWidget {
  const CodexCenterFabNav({
    super.key,
    required this.index,
    required this.onChanged,
    required this.user,
  });

  final int index;
  final ValueChanged<int> onChanged;
  final UserModel user;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final items = NavDestinations.forRole(user.role, l10n);

    return LiquidGlassNavBar(
      items: items,
      index: index.clamp(0, items.isEmpty ? 0 : items.length - 1),
      onChanged: onChanged,
      centerButton: _CenterFabButton(
        icon: Authorization.canUseCenterAction(user)
            ? Icons.add_rounded
            : Icons.visibility_outlined,
        onPressed: () => _onFabPressed(context, user),
      ),
    );
  }

  /// Kept for call-site compatibility. FAB is now drawn inside the glass bar.
  static Widget buildFab({
    required BuildContext context,
    required UserModel user,
  }) {
    return const SizedBox.shrink();
  }
}

class _CenterFabButton extends StatefulWidget {
  const _CenterFabButton({
    required this.icon,
    required this.onPressed,
  });

  final IconData icon;
  final VoidCallback onPressed;

  @override
  State<_CenterFabButton> createState() => _CenterFabButtonState();
}

class _CenterFabButtonState extends State<_CenterFabButton> {
  var _pressed = false;

  @override
  Widget build(BuildContext context) {
    return AnimatedScale(
      scale: _pressed ? 0.92 : 1,
      duration: const Duration(milliseconds: 120),
      curve: Curves.easeOut,
      child: HeroMode(
        enabled: false,
        child: GestureDetector(
          onTap: () {
            setState(() => _pressed = true);
            Future<void>.delayed(const Duration(milliseconds: 100), () {
              if (mounted) setState(() => _pressed = false);
            });
            widget.onPressed();
          },
          child: Container(
            width: 54,
            height: 54,
            alignment: Alignment.center,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              gradient: const LinearGradient(
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
                colors: [
                  AppColors.brand,
                  AppColors.brandDark,
                ],
              ),
              boxShadow: [
                BoxShadow(
                  color: AppColors.brand.withValues(alpha: 0.35),
                  blurRadius: 14,
                  offset: const Offset(0, 4),
                ),
                BoxShadow(
                  color: Colors.white.withValues(alpha: 0.35),
                  blurRadius: 6,
                  offset: const Offset(0, -1),
                ),
              ],
              border: Border.all(
                color: Colors.white.withValues(alpha: 0.65),
                width: 2.2,
              ),
            ),
            child: Icon(widget.icon, size: 28, color: Colors.white),
          ),
        ),
      ),
    );
  }
}

Future<void> _onFabPressed(BuildContext context, UserModel user) async {
  if (Authorization.isDepartmentManager(user)) {
    await showCodexQuickActionsSheet(context, user);
    return;
  }
  if (Authorization.isEmployee(user)) {
    await showCodexQuickActionsSheet(context, user);
    return;
  }
  await Navigator.of(context).pushNamed(AppRoutes.departmentsOverview);
}

/// Role-scoped quick actions opened from the center FAB.
Future<void> showCodexQuickActionsSheet(
  BuildContext context,
  UserModel user,
) async {
  final l10n = AppLocalizations.of(context);
  final entries = <(IconData, String, String)>[];

  if (Authorization.isDepartmentManager(user)) {
    // Drawer owns review / daily reports / calendar / settings.
    entries.addAll([
      (Icons.assignment_ind_outlined, l10n.actionAssignTask, AppRoutes.assignTask),
      (
        Icons.campaign_outlined,
        l10n.actionCreateAnnouncement,
        AppRoutes.createAnnouncement,
      ),
      (
        Icons.handshake_outlined,
        l10n.actionRequestAssistance,
        AppRoutes.assistanceRequest,
      ),
    ]);
  } else if (Authorization.isEmployee(user)) {
    entries.addAll([
      (
        Icons.edit_note_rounded,
        l10n.dailyReportAction,
        AppRoutes.dailyReportForm,
      ),
      (
        Icons.notifications_none_rounded,
        l10n.notificationsTitle,
        AppRoutes.notifications,
      ),
      (
        Icons.calendar_month_rounded,
        l10n.calendarOpenAction,
        AppRoutes.calendar,
      ),
    ]);
  }

  if (entries.isEmpty) return;

  await showModalBottomSheet<void>(
    context: context,
    showDragHandle: true,
    backgroundColor: AppColors.card(context),
    shape: const RoundedRectangleBorder(
      borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
    ),
    builder: (context) {
      return SafeArea(
        child: Padding(
          padding: const EdgeInsets.fromLTRB(8, 0, 8, 16),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Padding(
                padding: const EdgeInsets.fromLTRB(16, 4, 16, 8),
                child: Text(
                  l10n.quickActionsTitle,
                  style: TextStyle(
                    fontWeight: FontWeight.w800,
                    fontSize: 16,
                    color: AppColors.textPrimaryOf(context),
                  ),
                ),
              ),
              ...codexDividedChildren([
                for (final e in entries)
                  ListTile(
                    leading: Icon(e.$1, color: AppColors.brand),
                    title: Text(e.$2),
                    onTap: () {
                      final nav = Navigator.of(context);
                      Navigator.pop(context);
                      nav.pushNamed(e.$3);
                    },
                  ),
              ]),
            ],
          ),
        ),
      );
    },
  );
}
