import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:provider/provider.dart';
import 'package:usermanager/core/auth/authorization.dart';
import 'package:usermanager/core/auth/user_role.dart';
import 'package:usermanager/core/constants/app_routes.dart';
import 'package:usermanager/core/navigation/session_navigator.dart';
import 'package:usermanager/core/theme/app_colors.dart';
import 'package:usermanager/l10n/app_localizations.dart';
import 'package:usermanager/models/user_model.dart';
import 'package:usermanager/models/work_task.dart';
import 'package:usermanager/providers/auth_provider.dart';
import 'package:usermanager/providers/workspace_provider.dart';
import 'package:usermanager/screens/calendar/calendar_screen.dart';
import 'package:usermanager/screens/settings/settings_screen.dart';
import 'package:usermanager/widgets/codex/codex_action_grid.dart';
import 'package:usermanager/widgets/codex/codex_bottom_nav.dart';
import 'package:usermanager/widgets/codex/codex_hero_card.dart';
import 'package:usermanager/widgets/codex/codex_quick_stats.dart';
import 'package:usermanager/widgets/codex/codex_role_header.dart';
import 'package:usermanager/widgets/codex/codex_soft_background.dart';
import 'package:usermanager/widgets/codex_list_divider.dart';
import 'package:usermanager/widgets/codex_shell_body.dart';
import 'package:usermanager/widgets/primary_button.dart';

/// Unified role home (Employee / DM / GM) — design 3 shell, role-scoped content.
class RoleDashboardScreen extends StatefulWidget {
  const RoleDashboardScreen({super.key, this.animateFromLogin = false});

  final bool animateFromLogin;

  @override
  State<RoleDashboardScreen> createState() => _RoleDashboardScreenState();
}

class _RoleDashboardScreenState extends State<RoleDashboardScreen> {
  var _tabIndex = 0;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      final auth = context.read<AuthProvider>();
      final user = auth.user;
      if (user != null) {
        unawaited(
          context.read<WorkspaceProvider>().loadFor(
            user,
            demoSession: auth.isDemoSession,
          ),
        );
      }
    });
  }

  String _roleLabel(AppLocalizations l10n, UserModel user) {
    return switch (user.role) {
      UserRole.generalManager => l10n.roleGeneralManager,
      UserRole.departmentManager =>
        user.departmentName ?? l10n.roleDepartmentManager,
      UserRole.employee =>
        '${user.departmentName ?? l10n.roleEmployee}'
            '${user.jobTitle != null ? ' — ${user.jobTitle}' : ''}',
      null => l10n.dashboardRoleFallback,
    };
  }

  Future<void> _openCenter(UserModel user) async {
    if (Authorization.isDepartmentManager(user)) {
      await showModalBottomSheet<void>(
        context: context,
        showDragHandle: true,
        builder: (_) => const Padding(
          padding: EdgeInsets.fromLTRB(16, 0, 16, 24),
          child: _DmActionsSheet(),
        ),
      );
      return;
    }
    if (Authorization.canSubmitDailyReport(user)) {
      await Navigator.of(context).pushNamed(AppRoutes.dailyReportForm);
    }
  }

  List<CodexGridAction> _actions(
    AppLocalizations l10n,
    UserModel user,
  ) {
    void go(String route, [Object? args]) {
      unawaited(Navigator.of(context).pushNamed(route, arguments: args));
    }

    if (Authorization.isGeneralManager(user)) {
      return [
        CodexGridAction(
          icon: Icons.apartment_rounded,
          label: l10n.gridDepartments,
          onTap: () => go(AppRoutes.departmentsOverview),
        ),
        CodexGridAction(
          icon: Icons.checklist_rounded,
          label: l10n.gridAllTasks,
          onTap: () => setState(() => _tabIndex = 0),
        ),
        CodexGridAction(
          icon: Icons.groups_rounded,
          label: l10n.gridEmployees,
          onTap: () => go(AppRoutes.departmentsOverview),
        ),
        CodexGridAction(
          icon: Icons.insights_rounded,
          label: l10n.gridReports,
          onTap: () => go(AppRoutes.dailyReports),
        ),
        CodexGridAction(
          icon: Icons.campaign_rounded,
          label: l10n.gridAnnouncements,
          onTap: () => go(AppRoutes.createAnnouncement),
        ),
        CodexGridAction(
          icon: Icons.calendar_month_rounded,
          label: l10n.calendarOpenAction,
          onTap: () => setState(() => _tabIndex = 1),
        ),
      ];
    }

    if (Authorization.isDepartmentManager(user)) {
      return [
        CodexGridAction(
          icon: Icons.add_task_rounded,
          label: l10n.gridAssignTask,
          onTap: () => go(AppRoutes.assignTask),
        ),
        CodexGridAction(
          icon: Icons.list_alt_rounded,
          label: l10n.gridDeptTasks,
          onTap: () => go(AppRoutes.reviewQueue),
        ),
        CodexGridAction(
          icon: Icons.groups_rounded,
          label: l10n.gridEmployees,
          onTap: () {},
        ),
        CodexGridAction(
          icon: Icons.handshake_outlined,
          label: l10n.gridAssistance,
          onTap: () => go(AppRoutes.assistanceRequest),
        ),
        CodexGridAction(
          icon: Icons.insights_rounded,
          label: l10n.gridReports,
          onTap: () => go(AppRoutes.dailyReports),
        ),
        CodexGridAction(
          icon: Icons.campaign_rounded,
          label: l10n.gridAnnouncements,
          onTap: () => go(AppRoutes.createAnnouncement),
        ),
      ];
    }

    return [
      CodexGridAction(
        icon: Icons.checklist_rounded,
        label: l10n.gridMyTasks,
        onTap: () => setState(() => _tabIndex = 0),
      ),
      CodexGridAction(
        icon: Icons.edit_note_rounded,
        label: l10n.gridDailyReport,
        onTap: () => go(AppRoutes.dailyReportForm),
      ),
      CodexGridAction(
        icon: Icons.calendar_month_rounded,
        label: l10n.calendarOpenAction,
        onTap: () => setState(() => _tabIndex = 1),
      ),
      CodexGridAction(
        icon: Icons.notifications_none_rounded,
        label: l10n.notificationsTitle,
        onTap: () => go(AppRoutes.notifications),
      ),
      CodexGridAction(
        icon: Icons.insights_rounded,
        label: l10n.gridReports,
        onTap: () => go(AppRoutes.dailyReports),
      ),
      CodexGridAction(
        icon: Icons.settings_rounded,
        label: l10n.navSettings,
        onTap: () => setState(() => _tabIndex = 3),
      ),
    ];
  }

  (String, String, IconData) _hero(AppLocalizations l10n, UserModel user) {
    if (Authorization.isGeneralManager(user)) {
      return (
        l10n.heroCompanyTitle,
        l10n.heroCompanySubtitle,
        Icons.apartment_rounded,
      );
    }
    if (Authorization.isDepartmentManager(user)) {
      return (
        l10n.heroDeptTasksTitle,
        l10n.heroDeptTasksSubtitle,
        Icons.assignment_rounded,
      );
    }
    return (
      l10n.heroMyTasksTitle,
      l10n.heroMyTasksSubtitle,
      Icons.task_alt_rounded,
    );
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final auth = context.watch<AuthProvider>();
    final workspace = context.watch<WorkspaceProvider>();
    final user = auth.user;

    if (user == null) {
      return Scaffold(
        body: Center(
          child: PrimaryButton(
            label: l10n.signInAction,
            onPressed: () {
              unawaited(SessionNavigator.goToLogin(context));
            },
          ),
        ),
      );
    }

    final hero = _hero(l10n, user);
    final showCenter = Authorization.canUseCenterAction(user);

    return AnnotatedRegion<SystemUiOverlayStyle>(
      value: AppColors.isDark(context)
          ? SystemUiOverlayStyle.light
          : SystemUiOverlayStyle.dark,
      child: Scaffold(
        extendBody: true,
        body: CodexSoftBackground(
          child: CodexShellBody(
            child: SafeArea(
              bottom: false,
              child: Column(
                children: [
                  if (auth.isDemoSession)
                    Material(
                      color: AppColors.brand,
                      child: Padding(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 16,
                          vertical: 6,
                        ),
                        child: Text(
                          l10n.demoSessionBanner,
                          style: const TextStyle(
                            color: Colors.white,
                            fontSize: 12,
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                      ),
                    ),
                  Expanded(
                    child: switch (_tabIndex) {
                      1 => const CalendarScreen(showBack: false),
                      2 => _ReportsTab(
                          onOpen: () {
                            unawaited(
                              Navigator.of(context)
                                  .pushNamed(AppRoutes.dailyReports),
                            );
                          },
                        ),
                      3 => const SettingsScreen(showAppBar: false),
                      _ => _HomeTab(
                        user: user,
                        roleLabel: _roleLabel(l10n, user),
                        unread: workspace.unreadNotifications,
                        readOnly: Authorization.isGeneralManager(user),
                        heroTitle: hero.$1,
                        heroSubtitle: hero.$2,
                        heroIcon: hero.$3,
                        actions: _actions(l10n, user),
                        stats: workspace.stats,
                        tasks: workspace.tasks.take(5).toList(),
                        onNotifications: () {
                          unawaited(
                            Navigator.of(context)
                                .pushNamed(AppRoutes.notifications),
                          );
                        },
                        onProfile: () => setState(() => _tabIndex = 3),
                        onHeroTap: () {
                          if (Authorization.isGeneralManager(user)) {
                            unawaited(
                              Navigator.of(context)
                                  .pushNamed(AppRoutes.departmentsOverview),
                            );
                          } else if (Authorization.isDepartmentManager(user)) {
                            unawaited(
                              Navigator.of(context)
                                  .pushNamed(AppRoutes.reviewQueue),
                            );
                          } else if (workspace.tasks.isNotEmpty) {
                            unawaited(
                              Navigator.of(context, rootNavigator: true)
                                  .pushNamed(
                                AppRoutes.taskDetail,
                                arguments: workspace.tasks.first.id,
                              ),
                            );
                          }
                        },
                        onOpenTask: (task) {
                          unawaited(
                            Navigator.of(context, rootNavigator: true)
                                .pushNamed(
                              AppRoutes.taskDetail,
                              arguments: task.id,
                            ),
                          );
                        },
                      ),
                    },
                  ),
                ],
              ),
            ),
          ),
        ),
        bottomNavigationBar: CodexBottomNav(
          index: _tabIndex,
          showCenter: showCenter,
          onCenterTap: showCenter ? () => unawaited(_openCenter(user)) : null,
          onChanged: (value) => setState(() => _tabIndex = value),
        ),
      ),
    );
  }
}

class _HomeTab extends StatelessWidget {
  const _HomeTab({
    required this.user,
    required this.roleLabel,
    required this.unread,
    required this.readOnly,
    required this.heroTitle,
    required this.heroSubtitle,
    required this.heroIcon,
    required this.actions,
    required this.stats,
    required this.tasks,
    required this.onNotifications,
    required this.onProfile,
    required this.onHeroTap,
    required this.onOpenTask,
  });

  final UserModel user;
  final String roleLabel;
  final int unread;
  final bool readOnly;
  final String heroTitle;
  final String heroSubtitle;
  final IconData heroIcon;
  final List<CodexGridAction> actions;
  final EmployeeTaskStats stats;
  final List<WorkTask> tasks;
  final VoidCallback onNotifications;
  final VoidCallback onProfile;
  final VoidCallback onHeroTap;
  final ValueChanged<WorkTask> onOpenTask;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);

    return ListView(
      padding: const EdgeInsets.only(bottom: 16),
      children: [
        CodexRoleHeader(
          user: user,
          roleLabel: roleLabel,
          unread: unread,
          readOnly: readOnly,
          onNotifications: onNotifications,
          onProfile: onProfile,
        ),
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 18),
          child: Column(
            children: [
              CodexHeroCard(
                title: heroTitle,
                subtitle: heroSubtitle,
                icon: heroIcon,
                onTap: onHeroTap,
              ),
              const SizedBox(height: 16),
              CodexActionGrid(actions: actions),
              const SizedBox(height: 16),
              CodexQuickStats(stats: stats),
              if (tasks.isNotEmpty) ...[
                const SizedBox(height: 18),
                Align(
                  alignment: AlignmentDirectional.centerStart,
                  child: Text(
                    l10n.tasksSectionTitle,
                    style: TextStyle(
                      fontWeight: FontWeight.w800,
                      fontSize: 15,
                      color: AppColors.textPrimaryOf(context),
                    ),
                  ),
                ),
                const SizedBox(height: 10),
                for (final task in tasks)
                  Padding(
                    padding: const EdgeInsets.only(bottom: 10),
                    child: ListTile(
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(14),
                        side: BorderSide(color: AppColors.borderOf(context)),
                      ),
                      tileColor: AppColors.card(context),
                      title: Text(
                        task.title,
                        style: const TextStyle(fontWeight: FontWeight.w700),
                      ),
                      subtitle: Text(task.assigneeName),
                      trailing: const Icon(Icons.chevron_right_rounded),
                      onTap: () => onOpenTask(task),
                    ),
                  ),
              ],
            ],
          ),
        ),
      ],
    );
  }
}

class _ReportsTab extends StatelessWidget {
  const _ReportsTab({required this.onOpen});

  final VoidCallback onOpen;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(32),
        child: PrimaryButton(label: l10n.dailyReportsTitle, onPressed: onOpen),
      ),
    );
  }
}

class _DmActionsSheet extends StatelessWidget {
  const _DmActionsSheet();

  @override
  Widget build(BuildContext context) {
    // Drawer owns review / daily reports; keep create/action shortcuts here.
    final l10n = AppLocalizations.of(context);
    final entries = [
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
    ];

    return Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Text(
          l10n.quickActionsTitle,
          style: const TextStyle(fontWeight: FontWeight.w800, fontSize: 16),
        ),
        const SizedBox(height: 12),
        ...codexDividedChildren([
          for (final e in entries)
            ListTile(
              leading: Icon(e.$1, color: AppColors.brand),
              title: Text(e.$2),
              onTap: () {
                Navigator.pop(context);
                Navigator.of(context).pushNamed(e.$3);
              },
            ),
        ]),
      ],
    );
  }
}
