import 'package:flutter/material.dart';
import 'package:usermanager/core/constants/app_routes.dart';
import 'package:usermanager/core/theme/app_colors.dart';
import 'package:usermanager/core/utils/dm_copy.dart';
import 'package:usermanager/l10n/app_localizations.dart';
import 'package:usermanager/models/user_model.dart';
import 'package:usermanager/widgets/codex_list_divider.dart';
import 'package:usermanager/widgets/user_avatar.dart';

/// Side drawer for department manager — profile + navigation actions.
class CodexDmDrawer extends StatelessWidget {
  const CodexDmDrawer({super.key, required this.user});

  final UserModel user;

  Future<void> _go(BuildContext context, String route) async {
    final nav = Navigator.of(context);
    nav.pop();
    await nav.pushNamed(route);
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final actions = <(IconData, String, String)>[
      (Icons.rate_review_outlined, l10n.actionReviewTasks, AppRoutes.reviewQueue),
      (Icons.summarize_outlined, l10n.actionDailyReports, AppRoutes.dailyReports),
      (Icons.calendar_month_rounded, l10n.calendarOpenAction, AppRoutes.calendar),
      (Icons.tune_rounded, l10n.navSettings, AppRoutes.settings),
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
                              user.jobTitle ??
                                  user.departmentName ??
                                  l10n.roleDepartmentManager,
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: TextStyle(
                                fontSize: 13,
                                fontWeight: FontWeight.w600,
                                color: AppColors.textSecondaryOf(context),
                              ),
                            ),
                            if (user.email.isNotEmpty) ...[
                              const SizedBox(height: 2),
                              Text(
                                user.email,
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                                style: TextStyle(
                                  fontSize: 12,
                                  color: AppColors.textSecondaryOf(context),
                                ),
                              ),
                            ],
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
                DmCopy.drawerActions(context),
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
                      onTap: () => _go(context, a.$3),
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
