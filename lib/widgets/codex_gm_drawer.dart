import 'package:flutter/material.dart';
import 'package:usermanager/core/constants/app_routes.dart';
import 'package:usermanager/core/theme/app_colors.dart';
import 'package:usermanager/core/utils/gm_copy.dart';
import 'package:usermanager/l10n/app_localizations.dart';
import 'package:usermanager/models/user_model.dart';
import 'package:usermanager/widgets/codex_list_divider.dart';
import 'package:usermanager/widgets/user_avatar.dart';

/// Side drawer for general manager — profile + read-only destinations.
class CodexGmDrawer extends StatelessWidget {
  const CodexGmDrawer({
    super.key,
    required this.user,
    this.onSendNote,
  });

  final UserModel user;
  final VoidCallback? onSendNote;

  Future<void> _go(BuildContext context, String route) async {
    final nav = Navigator.of(context);
    nav.pop();
    await nav.pushNamed(route);
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final actions = <(IconData, String, VoidCallback)>[
      (
        Icons.apartment_rounded,
        l10n.departmentsOverviewTitle,
        () => _go(context, AppRoutes.departmentsOverview),
      ),
      (
        Icons.summarize_outlined,
        l10n.actionDailyReports,
        () => _go(context, AppRoutes.dailyReports),
      ),
      (
        Icons.calendar_month_rounded,
        l10n.calendarOpenAction,
        () => _go(context, AppRoutes.calendar),
      ),
      (
        Icons.mail_outline_rounded,
        GmCopy.sendNoteToHead(context),
        () {
          Navigator.of(context).pop();
          onSendNote?.call();
        },
      ),
      (
        Icons.tune_rounded,
        l10n.navSettings,
        () => _go(context, AppRoutes.settings),
      ),
    ];

    return Drawer(
      backgroundColor: AppColors.canvas(context),
      child: SafeArea(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Material(
              color: AppColors.card(context),
              child: InkWell(
                onTap: () => _go(context, AppRoutes.profile),
                child: Padding(
                  padding: const EdgeInsets.fromLTRB(20, 20, 20, 18),
                  child: Row(
                    children: [
                      UserAvatar(user: user, radius: 28),
                      const SizedBox(width: 14),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              user.name,
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: TextStyle(
                                fontWeight: FontWeight.w800,
                                fontSize: 17,
                                color: AppColors.textPrimaryOf(context),
                              ),
                            ),
                            const SizedBox(height: 2),
                            Text(
                              l10n.roleGeneralManager,
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: TextStyle(
                                fontSize: 13,
                                fontWeight: FontWeight.w600,
                                color: AppColors.textSecondaryOf(context),
                              ),
                            ),
                            const SizedBox(height: 6),
                            Container(
                              padding: const EdgeInsets.symmetric(
                                horizontal: 8,
                                vertical: 3,
                              ),
                              decoration: BoxDecoration(
                                color: AppColors.brand.withValues(alpha: 0.12),
                                borderRadius: BorderRadius.circular(999),
                              ),
                              child: Text(
                                GmCopy.readOnlyBadge(context),
                                style: const TextStyle(
                                  color: AppColors.brand,
                                  fontSize: 11,
                                  fontWeight: FontWeight.w800,
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),
                      Icon(
                        Icons.chevron_right_rounded,
                        color: AppColors.textSecondaryOf(context),
                      ),
                    ],
                  ),
                ),
              ),
            ),
            const CodexListDivider(indent: 0, endIndent: 0),
            Padding(
              padding: const EdgeInsets.fromLTRB(20, 18, 20, 8),
              child: Text(
                GmCopy.drawerActions(context),
                style: TextStyle(
                  fontWeight: FontWeight.w800,
                  fontSize: 13,
                  color: AppColors.textSecondaryOf(context),
                ),
              ),
            ),
            Expanded(
              child: ListView(
                padding: const EdgeInsets.symmetric(horizontal: 8),
                children: codexDividedChildren([
                  for (final a in actions)
                    ListTile(
                      leading: Icon(a.$1, color: AppColors.brand),
                      title: Text(
                        a.$2,
                        style: TextStyle(
                          fontWeight: FontWeight.w700,
                          color: AppColors.textPrimaryOf(context),
                        ),
                      ),
                      onTap: a.$3,
                    ),
                ]),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
