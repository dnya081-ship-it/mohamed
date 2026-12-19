import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:usermanager/core/constants/app_routes.dart';
import 'package:usermanager/core/theme/app_colors.dart';
import 'package:usermanager/l10n/app_localizations.dart';
import 'package:usermanager/providers/workspace_provider.dart';
import 'package:usermanager/widgets/codex_logo.dart';

/// Fixed shell AppBar: optional menu · CODEX logo · notifications · optional profile.
class CodexShellAppBar extends StatelessWidget implements PreferredSizeWidget {
  const CodexShellAppBar({
    super.key,
    this.onOpenDrawer,
    this.showProfile = false,
  });

  /// When null, no drawer/menu leading button (employee shell).
  final VoidCallback? onOpenDrawer;
  final bool showProfile;

  @override
  Size get preferredSize => const Size.fromHeight(kToolbarHeight);

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    // Selector avoids rebuilding the shell AppBar on unrelated workspace updates.
    final unread = context.select<WorkspaceProvider, int>(
      (w) => w.unreadNotifications,
    );

    return AppBar(
      backgroundColor: AppColors.canvas(context),
      foregroundColor: AppColors.textPrimaryOf(context),
      elevation: 0,
      scrolledUnderElevation: 0,
      centerTitle: true,
      automaticallyImplyLeading: false,
      leading: onOpenDrawer == null
          ? null
          : IconButton(
              tooltip: MaterialLocalizations.of(context).openAppDrawerTooltip,
              onPressed: onOpenDrawer,
              icon: const Icon(Icons.menu_rounded),
            ),
      title: const CodexLogo(height: 28),
      actions: [
        IconButton(
          tooltip: l10n.notificationsTooltip,
          onPressed: () {
            Navigator.of(context).pushNamed(AppRoutes.notifications);
          },
          icon: Badge(
            isLabelVisible: unread > 0,
            label: Text(unread > 99 ? '99+' : '$unread'),
            backgroundColor: AppColors.brand,
            child: Icon(
              Icons.notifications_none_rounded,
              color: AppColors.textPrimaryOf(context),
            ),
          ),
        ),
        if (showProfile)
          IconButton(
            tooltip: l10n.profileTitle,
            onPressed: () {
              Navigator.of(context).pushNamed(AppRoutes.profile);
            },
            icon: Icon(
              Icons.person_outline_rounded,
              color: AppColors.textPrimaryOf(context),
            ),
          ),
        const SizedBox(width: 4),
      ],
    );
  }
}
