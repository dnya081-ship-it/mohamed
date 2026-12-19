import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:provider/provider.dart';
import 'package:usermanager/core/auth/authorization.dart';
import 'package:usermanager/core/constants/app_routes.dart';
import 'package:usermanager/core/navigation/session_navigator.dart';
import 'package:usermanager/core/theme/app_colors.dart';
import 'package:usermanager/core/utils/dm_copy.dart';
import 'package:usermanager/core/utils/employee_copy.dart';
import 'package:usermanager/l10n/app_localizations.dart';
import 'package:usermanager/models/user_model.dart';
import 'package:usermanager/models/work_task.dart';
import 'package:usermanager/providers/auth_provider.dart';
import 'package:usermanager/providers/workspace_provider.dart';
import 'package:usermanager/core/navigation/nav_destinations.dart';
import 'package:usermanager/screens/reports/daily_reports_screen.dart';
import 'package:usermanager/widgets/codex/dm_dept_stats_grid.dart';
import 'package:usermanager/widgets/codex/dm_needs_action.dart';
import 'package:usermanager/widgets/codex/dm_staff_performance.dart';
import 'package:usermanager/widgets/codex/dm_task_filters.dart';
import 'package:usermanager/widgets/codex_ambient_background.dart';
import 'package:usermanager/widgets/codex_center_fab_nav.dart';
import 'package:usermanager/widgets/codex_dm_drawer.dart';
import 'package:usermanager/widgets/codex_shell_app_bar.dart';
import 'package:usermanager/widgets/codex_shell_body.dart';
import 'package:usermanager/widgets/primary_button.dart';
import 'package:usermanager/widgets/user_avatar.dart';

/// Department Manager home — same visual language as employee shell.
class DepartmentManagerHomeScreen extends StatefulWidget {
  const DepartmentManagerHomeScreen({super.key, this.animateFromLogin = false});

  final bool animateFromLogin;

  @override
  State<DepartmentManagerHomeScreen> createState() =>
      _DepartmentManagerHomeScreenState();
}

class _DepartmentManagerHomeScreenState
    extends State<DepartmentManagerHomeScreen> {
  final _scaffoldKey = GlobalKey<ScaffoldState>();
  var _tabIndex = 0;
  var _quickFilter = DmQuickStatusFilter.all;
  final _selectedStatuses = <WorkTaskStatus>{};
  final _selectedAssignees = <int>{};
  final _selectedPriorities = <WorkTaskPriority>{};
  var _lateOnly = false;
  var _stuckOnly = false;
  var _reviewOnly = false;

  void _openDrawer() => _scaffoldKey.currentState?.openDrawer();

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

  List<WorkTask> _filtered(List<WorkTask> all) {
    final quickStatuses = _quickFilter.statuses;
    return all.where((t) {
      if (_selectedStatuses.isNotEmpty) {
        if (!_selectedStatuses.contains(t.status)) return false;
      } else if (quickStatuses.isNotEmpty &&
          !quickStatuses.contains(t.status)) {
        return false;
      }
      if (_selectedAssignees.isNotEmpty &&
          !_selectedAssignees.contains(t.assigneeId)) {
        return false;
      }
      if (_selectedPriorities.isNotEmpty &&
          !_selectedPriorities.contains(t.priority)) {
        return false;
      }
      if (_lateOnly && t.status != WorkTaskStatus.overdue) return false;
      if (_stuckOnly && t.status != WorkTaskStatus.blocked) return false;
      if (_reviewOnly && t.status != WorkTaskStatus.underReview) return false;
      return true;
    }).toList();
  }

  void _clearFilters() {
    setState(() {
      _quickFilter = DmQuickStatusFilter.all;
      _selectedStatuses.clear();
      _selectedAssignees.clear();
      _selectedPriorities.clear();
      _lateOnly = false;
      _stuckOnly = false;
      _reviewOnly = false;
    });
  }

  void _setQuickFilter(DmQuickStatusFilter value) {
    setState(() {
      _quickFilter = value;
      // Quick pills own the status lane; clear advanced status picks.
      _selectedStatuses.clear();
      if (value != DmQuickStatusFilter.review) {
        _reviewOnly = false;
      }
    });
  }

  Future<void> _openTask(String id) async {
    await Navigator.of(context, rootNavigator: true).pushNamed(
      AppRoutes.taskDetail,
      arguments: id,
    );
  }

  Future<void> _openEmployee(StaffPerformance item) async {
    await Navigator.of(context, rootNavigator: true).pushNamed(
      AppRoutes.dmEmployeeDetail,
      arguments: item.employee.id,
    );
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final auth = context.watch<AuthProvider>();
    final workspace = context.watch<WorkspaceProvider>();
    final user = auth.user;

    if (user == null || !Authorization.isDepartmentManager(user)) {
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

    final deptId = user.departmentId;
    final filtered = _filtered(workspace.tasks);
    final actionQueue = deptId == null
        ? const <WorkTask>[]
        : workspace.needsManagerAction(departmentId: deptId);
    final staff = deptId == null
        ? const <StaffPerformance>[]
        : workspace.staffPerformance(departmentId: deptId);

    return AnnotatedRegion<SystemUiOverlayStyle>(
      value: AppColors.isDark(context)
          ? SystemUiOverlayStyle.light
          : SystemUiOverlayStyle.dark,
      child: Scaffold(
        key: _scaffoldKey,
        backgroundColor: AppColors.canvas(context),
        extendBody: true,
        drawer: CodexDmDrawer(user: user),
        appBar: CodexShellAppBar(onOpenDrawer: _openDrawer),
        body: CodexAmbientBackground(
          child: CodexShellBody(
            child: Column(
              children: [
                if (auth.isDemoSession)
                  Material(
                    color: AppColors.brand,
                    child: Padding(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 16,
                        vertical: 7,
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
                  child: Builder(
                    builder: (context) {
                      final nav = NavDestinations.forRole(user.role, l10n);
                      final id = (_tabIndex >= 0 && _tabIndex < nav.length)
                          ? nav[_tabIndex].id
                          : 'home';
                      return switch (id) {
                        'tasks' => _DmTasksPane(
                            tasks: filtered,
                            staff: staff,
                            quick: _quickFilter,
                            selectedStatuses: _selectedStatuses,
                            selectedAssignees: _selectedAssignees,
                            selectedPriorities: _selectedPriorities,
                            lateOnly: _lateOnly,
                            stuckOnly: _stuckOnly,
                            reviewOnly: _reviewOnly,
                            onQuickChanged: _setQuickFilter,
                            onClear: _clearFilters,
                            onOpen: (t) => unawaited(_openTask(t.id)),
                            onApplyAdvanced: ({
                              required statuses,
                              required assignees,
                              required priorities,
                              required lateOnly,
                              required stuckOnly,
                              required reviewOnly,
                            }) {
                              setState(() {
                                _quickFilter = DmQuickStatusFilter.all;
                                _selectedStatuses
                                  ..clear()
                                  ..addAll(statuses);
                                _selectedAssignees
                                  ..clear()
                                  ..addAll(assignees);
                                _selectedPriorities
                                  ..clear()
                                  ..addAll(priorities);
                                _lateOnly = lateOnly;
                                _stuckOnly = stuckOnly;
                                _reviewOnly = reviewOnly;
                              });
                            },
                            onRemoveStatus: (s) => setState(() {
                              _selectedStatuses.remove(s);
                            }),
                            onRemoveAssignee: (id) => setState(() {
                              _selectedAssignees.remove(id);
                            }),
                            onRemovePriority: (p) => setState(() {
                              _selectedPriorities.remove(p);
                            }),
                            onClearLate: () => setState(() => _lateOnly = false),
                            onClearStuck: () =>
                                setState(() => _stuckOnly = false),
                            onClearReview: () =>
                                setState(() => _reviewOnly = false),
                          ),
                        'reports' =>
                            const DailyReportsScreen(showAppBar: false),
                        'employees' => _DmEmployeesPane(
                            staff: staff,
                            onOpen: (s) => unawaited(_openEmployee(s)),
                          ),
                        _ => _DmHomeScroll(
                        user: user,
                        stats: workspace.stats,
                        staff: staff,
                        actionQueue: actionQueue,
                        loading: workspace.isLoading,
                        onOpenTask: (t) => unawaited(_openTask(t.id)),
                        onOpenStaff: (s) => unawaited(_openEmployee(s)),
                        onAssign: () => unawaited(
                          Navigator.of(context).pushNamed(AppRoutes.assignTask),
                        ),
                        onAssistance: () => unawaited(
                          Navigator.of(context)
                              .pushNamed(AppRoutes.assistanceRequest),
                        ),
                        onAnnounce: () => unawaited(
                          Navigator.of(context)
                              .pushNamed(AppRoutes.createAnnouncement),
                        ),
                        onSeeAllTasks: () {
                          final tasksIndex = NavDestinations.indexOf(
                            user.role,
                            l10n,
                            'tasks',
                          );
                          setState(() => _tabIndex = tasksIndex < 0 ? 1 : tasksIndex);
                        },
                      ),
                      };
                    },
                  ),
                ),
              ],
            ),
          ),
        ),
        bottomNavigationBar: CodexCenterFabNav(
          index: _tabIndex,
          user: user,
          onChanged: (value) => setState(() => _tabIndex = value),
        ),
      ),
    );
  }
}

class _DmHomeScroll extends StatelessWidget {
  const _DmHomeScroll({
    required this.user,
    required this.stats,
    required this.staff,
    required this.actionQueue,
    required this.loading,
    required this.onOpenTask,
    required this.onOpenStaff,
    required this.onAssign,
    required this.onAssistance,
    required this.onAnnounce,
    required this.onSeeAllTasks,
  });

  final UserModel user;
  final EmployeeTaskStats stats;
  final List<StaffPerformance> staff;
  final List<WorkTask> actionQueue;
  final bool loading;
  final ValueChanged<WorkTask> onOpenTask;
  final ValueChanged<StaffPerformance> onOpenStaff;
  final VoidCallback onAssign;
  final VoidCallback onAssistance;
  final VoidCallback onAnnounce;
  final VoidCallback onSeeAllTasks;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);

    return ListView(
      padding: const EdgeInsets.fromLTRB(18, 12, 18, 24),
      children: [
        Row(
          children: [
            UserAvatar(user: user, radius: 24),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    user.name,
                    style: TextStyle(
                      fontWeight: FontWeight.w800,
                      fontSize: 18,
                      color: AppColors.textPrimaryOf(context),
                    ),
                  ),
                  Text(
                    user.departmentName ?? l10n.roleDepartmentManager,
                    style: TextStyle(
                      color: AppColors.textSecondaryOf(context),
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
        const SizedBox(height: 14),
        Text(
          DmCopy.deptDashboard(context),
          style: TextStyle(
            fontSize: 20,
            fontWeight: FontWeight.w800,
            letterSpacing: -0.3,
            color: AppColors.textPrimaryOf(context),
          ),
        ),
        const SizedBox(height: 4),
        Text(
          user.departmentName ?? l10n.roleDepartmentManager,
          style: TextStyle(
            fontSize: 13,
            fontWeight: FontWeight.w600,
            color: AppColors.textSecondaryOf(context),
          ),
        ),
        const SizedBox(height: 16),
        _DmPrimaryAction(
          icon: Icons.add_task_rounded,
          label: l10n.gridAssignTask,
          onTap: onAssign,
        ),
        const SizedBox(height: 10),
        LayoutBuilder(
          builder: (context, constraints) {
            final gap = 10.0;
            final tileW = (constraints.maxWidth - gap) / 2;
            // Review / reports live in the side drawer only.
            final actions = <(IconData, String, Color, VoidCallback)>[
              (
                Icons.handshake_outlined,
                l10n.gridAssistance,
                AppColors.info,
                onAssistance,
              ),
              (
                Icons.campaign_outlined,
                l10n.gridAnnouncements,
                AppColors.warning,
                onAnnounce,
              ),
              (
                Icons.list_alt_rounded,
                DmCopy.openTasks(context),
                AppColors.brandDark,
                onSeeAllTasks,
              ),
            ];
            return Wrap(
              spacing: gap,
              runSpacing: gap,
              children: [
                for (final a in actions)
                  SizedBox(
                    width: tileW,
                    child: _DmActionTile(
                      icon: a.$1,
                      label: a.$2,
                      accent: a.$3,
                      onTap: a.$4,
                    ),
                  ),
              ],
            );
          },
        ),
        const SizedBox(height: 20),
        if (loading)
          const Padding(
            padding: EdgeInsets.all(24),
            child: Center(child: CircularProgressIndicator()),
          )
        else ...[
          DmDeptStatsGrid(stats: stats),
          const SizedBox(height: 20),
          _SectionTitle(title: DmCopy.needsAction(context)),
          const SizedBox(height: 10),
          DmNeedsActionList(tasks: actionQueue, onOpen: onOpenTask),
          const SizedBox(height: 20),
          _SectionTitle(title: DmCopy.staffPerformance(context)),
          const SizedBox(height: 10),
          DmStaffPerformanceList(items: staff, onOpenEmployee: onOpenStaff),
        ],
      ],
    );
  }
}

class _SectionTitle extends StatelessWidget {
  const _SectionTitle({required this.title});

  final String title;

  @override
  Widget build(BuildContext context) {
    return Align(
      alignment: AlignmentDirectional.centerStart,
      child: Text(
        title,
        style: TextStyle(
          fontWeight: FontWeight.w800,
          fontSize: 15,
          color: AppColors.textPrimaryOf(context),
        ),
      ),
    );
  }
}

class _DmPrimaryAction extends StatelessWidget {
  const _DmPrimaryAction({
    required this.icon,
    required this.label,
    required this.onTap,
  });

  final IconData icon;
  final String label;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Material(
      color: Colors.transparent,
      borderRadius: BorderRadius.circular(18),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(18),
        child: Ink(
          height: 56,
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(18),
            gradient: const LinearGradient(
              begin: Alignment.centerRight,
              end: Alignment.centerLeft,
              colors: [AppColors.brand, AppColors.brandDark],
            ),
            boxShadow: [
              BoxShadow(
                color: AppColors.brand.withValues(alpha: 0.28),
                blurRadius: 16,
                offset: const Offset(0, 8),
              ),
            ],
          ),
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16),
            child: Row(
              children: [
                Container(
                  width: 36,
                  height: 36,
                  decoration: BoxDecoration(
                    color: Colors.white.withValues(alpha: 0.18),
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: Icon(icon, color: Colors.white, size: 20),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Text(
                    label,
                    style: const TextStyle(
                      color: Colors.white,
                      fontWeight: FontWeight.w800,
                      fontSize: 15,
                    ),
                  ),
                ),
                Icon(
                  Icons.arrow_forward_ios_rounded,
                  size: 14,
                  color: Colors.white.withValues(alpha: 0.9),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _DmActionTile extends StatelessWidget {
  const _DmActionTile({
    required this.icon,
    required this.label,
    required this.accent,
    required this.onTap,
  });

  final IconData icon;
  final String label;
  final Color accent;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Material(
      color: AppColors.card(context),
      borderRadius: BorderRadius.circular(18),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(18),
        child: Container(
          constraints: const BoxConstraints(minHeight: 88),
          padding: const EdgeInsets.fromLTRB(14, 14, 14, 12),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(18),
            border: Border.all(color: AppColors.borderOf(context)),
            boxShadow: AppColors.cardShadow(context),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Container(
                width: 38,
                height: 38,
                decoration: BoxDecoration(
                  color: accent.withValues(alpha: 0.12),
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Icon(icon, size: 20, color: accent),
              ),
              const SizedBox(height: 12),
              Text(
                label,
                maxLines: 2,
                overflow: TextOverflow.ellipsis,
                style: TextStyle(
                  fontWeight: FontWeight.w800,
                  fontSize: 13,
                  height: 1.25,
                  color: AppColors.textPrimaryOf(context),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _DmEmployeesPane extends StatelessWidget {
  const _DmEmployeesPane({
    required this.staff,
    required this.onOpen,
  });

  final List<StaffPerformance> staff;
  final ValueChanged<StaffPerformance> onOpen;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);

    return ListView(
      padding: const EdgeInsets.fromLTRB(16, 12, 16, 24),
      children: [
        Text(
          l10n.navEmployees,
          style: TextStyle(
            fontWeight: FontWeight.w800,
            fontSize: 17,
            color: AppColors.textPrimaryOf(context),
          ),
        ),
        const SizedBox(height: 14),
        if (staff.isEmpty)
          Text(
            DmCopy.emptyStaff(context),
            style: TextStyle(color: AppColors.textSecondaryOf(context)),
          )
        else
          for (final item in staff) ...[
            Material(
              color: AppColors.card(context),
              borderRadius: BorderRadius.circular(16),
              child: InkWell(
                borderRadius: BorderRadius.circular(16),
                onTap: () => onOpen(item),
                child: Container(
                  padding: const EdgeInsets.all(14),
                  decoration: BoxDecoration(
                    borderRadius: BorderRadius.circular(16),
                    border: Border.all(color: AppColors.borderOf(context)),
                  ),
                  child: Row(
                    children: [
                      UserAvatar(user: item.employee, radius: 24),
                      const SizedBox(width: 12),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              item.employee.name,
                              style: TextStyle(
                                fontWeight: FontWeight.w800,
                                color: AppColors.textPrimaryOf(context),
                              ),
                            ),
                            const SizedBox(height: 2),
                            Text(
                              item.employee.jobTitle ??
                                  item.employee.email,
                              style: TextStyle(
                                fontSize: 12,
                                color: AppColors.textSecondaryOf(context),
                              ),
                            ),
                            const SizedBox(height: 4),
                            Text(
                              '${item.stats.total} · ${DmCopy.assigned(context)}'
                              ' · ${(item.stats.completionRate * 100).round()}%',
                              style: TextStyle(
                                fontSize: 11,
                                fontWeight: FontWeight.w700,
                                color: AppColors.brand,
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
            const SizedBox(height: 10),
          ],
      ],
    );
  }
}

class _DmTasksPane extends StatelessWidget {
  const _DmTasksPane({
    required this.tasks,
    required this.staff,
    required this.quick,
    required this.selectedStatuses,
    required this.selectedAssignees,
    required this.selectedPriorities,
    required this.lateOnly,
    required this.stuckOnly,
    required this.reviewOnly,
    required this.onQuickChanged,
    required this.onClear,
    required this.onOpen,
    required this.onApplyAdvanced,
    required this.onRemoveStatus,
    required this.onRemoveAssignee,
    required this.onRemovePriority,
    required this.onClearLate,
    required this.onClearStuck,
    required this.onClearReview,
  });

  final List<WorkTask> tasks;
  final List<StaffPerformance> staff;
  final DmQuickStatusFilter quick;
  final Set<WorkTaskStatus> selectedStatuses;
  final Set<int> selectedAssignees;
  final Set<WorkTaskPriority> selectedPriorities;
  final bool lateOnly;
  final bool stuckOnly;
  final bool reviewOnly;
  final ValueChanged<DmQuickStatusFilter> onQuickChanged;
  final VoidCallback onClear;
  final ValueChanged<WorkTask> onOpen;
  final void Function({
    required Set<WorkTaskStatus> statuses,
    required Set<int> assignees,
    required Set<WorkTaskPriority> priorities,
    required bool lateOnly,
    required bool stuckOnly,
    required bool reviewOnly,
  }) onApplyAdvanced;
  final ValueChanged<WorkTaskStatus> onRemoveStatus;
  final ValueChanged<int> onRemoveAssignee;
  final ValueChanged<WorkTaskPriority> onRemovePriority;
  final VoidCallback onClearLate;
  final VoidCallback onClearStuck;
  final VoidCallback onClearReview;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);

    return ListView(
      padding: const EdgeInsets.fromLTRB(16, 12, 16, 24),
      children: [
        Row(
          children: [
            Expanded(
              child: Text(
                DmCopy.openTasks(context),
                style: TextStyle(
                  fontWeight: FontWeight.w800,
                  fontSize: 17,
                  color: AppColors.textPrimaryOf(context),
                ),
              ),
            ),
            TextButton(
              onPressed: onClear,
              child: Text(DmCopy.clearFilters(context)),
            ),
          ],
        ),
        const SizedBox(height: 12),
        DmTaskFilterBar(
          quick: quick,
          onQuickChanged: onQuickChanged,
          selectedStatuses: selectedStatuses,
          selectedAssignees: selectedAssignees,
          selectedPriorities: selectedPriorities,
          lateOnly: lateOnly,
          stuckOnly: stuckOnly,
          reviewOnly: reviewOnly,
          staff: staff,
          onClear: onClear,
          onRemoveStatus: onRemoveStatus,
          onRemoveAssignee: onRemoveAssignee,
          onRemovePriority: onRemovePriority,
          onClearLate: onClearLate,
          onClearStuck: onClearStuck,
          onClearReview: onClearReview,
          onOpenAdvanced: () => unawaited(
            showDmTaskFilterSheet(
              context: context,
              selectedStatuses: selectedStatuses,
              selectedAssignees: selectedAssignees,
              selectedPriorities: selectedPriorities,
              lateOnly: lateOnly,
              stuckOnly: stuckOnly,
              reviewOnly: reviewOnly,
              staff: staff,
              onApply: onApplyAdvanced,
            ),
          ),
        ),
        const SizedBox(height: 14),
        if (tasks.isEmpty)
          Padding(
            padding: const EdgeInsets.all(24),
            child: Text(
              l10n.emptyTasks,
              textAlign: TextAlign.center,
              style: TextStyle(color: AppColors.textSecondaryOf(context)),
            ),
          )
        else
          for (final task in tasks) ...[
            ListTile(
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(14),
                side: BorderSide(color: AppColors.borderOf(context)),
              ),
              tileColor: AppColors.card(context),
              title: Text(
                task.title,
                style: const TextStyle(fontWeight: FontWeight.w700),
              ),
              subtitle: Text(
                '${task.assigneeName} · ${EmployeeCopy.taskStatus(l10n, task.status)}',
              ),
              trailing: const Icon(Icons.chevron_right_rounded),
              onTap: () => onOpen(task),
            ),
            const SizedBox(height: 8),
          ],
      ],
    );
  }
}
