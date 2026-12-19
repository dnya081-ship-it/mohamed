import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:intl/intl.dart';
import 'package:provider/provider.dart';
import 'package:usermanager/core/auth/authorization.dart';
import 'package:usermanager/core/constants/app_routes.dart';
import 'package:usermanager/core/navigation/nav_destinations.dart';
import 'package:usermanager/core/navigation/session_navigator.dart';
import 'package:usermanager/core/theme/app_colors.dart';
import 'package:usermanager/core/utils/dm_copy.dart';
import 'package:usermanager/core/utils/employee_copy.dart';
import 'package:usermanager/core/utils/gm_copy.dart';
import 'package:usermanager/l10n/app_localizations.dart';
import 'package:usermanager/models/gm_department_note.dart';
import 'package:usermanager/models/user_model.dart';
import 'package:usermanager/models/work_task.dart';
import 'package:usermanager/providers/auth_provider.dart';
import 'package:usermanager/providers/workspace_provider.dart';
import 'package:usermanager/screens/calendar/calendar_screen.dart';
import 'package:usermanager/screens/reports/daily_reports_screen.dart';
import 'package:usermanager/widgets/codex/codex_quick_stats.dart';
import 'package:usermanager/widgets/codex/dm_needs_action.dart';
import 'package:usermanager/widgets/codex_ambient_background.dart';
import 'package:usermanager/widgets/codex_center_fab_nav.dart';
import 'package:usermanager/widgets/codex_gm_drawer.dart';
import 'package:usermanager/widgets/codex_list_divider.dart';
import 'package:usermanager/widgets/codex_shell_app_bar.dart';
import 'package:usermanager/widgets/codex_shell_body.dart';
import 'package:usermanager/widgets/gm_send_note_sheet.dart';
import 'package:usermanager/widgets/primary_button.dart';
import 'package:usermanager/widgets/user_avatar.dart';

/// General Manager home — company-wide read-only oversight + notes to DMs.
class GeneralManagerHomeScreen extends StatefulWidget {
  const GeneralManagerHomeScreen({super.key, this.animateFromLogin = false});

  final bool animateFromLogin;

  @override
  State<GeneralManagerHomeScreen> createState() =>
      _GeneralManagerHomeScreenState();
}

class _GeneralManagerHomeScreenState extends State<GeneralManagerHomeScreen> {
  final _scaffoldKey = GlobalKey<ScaffoldState>();
  var _tabIndex = 0;
  int? _deptFilter;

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

  Future<void> _openTask(String id) async {
    await Navigator.of(context, rootNavigator: true).pushNamed(
      AppRoutes.taskDetail,
      arguments: id,
    );
  }

  Future<void> _sendNote({int? departmentId}) async {
    final user = context.read<AuthProvider>().user;
    if (user == null) return;
    final ok = await showGmSendNoteSheet(
      context: context,
      from: user,
      initialDepartmentId: departmentId,
    );
    if (ok && mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(GmCopy.noteSent(context))),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final auth = context.watch<AuthProvider>();
    final workspace = context.watch<WorkspaceProvider>();
    final user = auth.user;

    if (user == null || !Authorization.isGeneralManager(user)) {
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

    final deptStats = workspace.departmentStats();
    final actionQueue = workspace.needsManagerAction();
    final tasks = _deptFilter == null
        ? workspace.tasks
        : workspace.tasks
            .where((t) => t.departmentId == _deptFilter)
            .toList();

    return AnnotatedRegion<SystemUiOverlayStyle>(
      value: AppColors.isDark(context)
          ? SystemUiOverlayStyle.light
          : SystemUiOverlayStyle.dark,
      child: Scaffold(
        key: _scaffoldKey,
        backgroundColor: AppColors.canvas(context),
        extendBody: true,
        drawer: CodexGmDrawer(
          user: user,
          onSendNote: () => unawaited(_sendNote()),
        ),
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
                        'departments' => _GmDepartmentsPane(
                            items: deptStats,
                            onNote: (deptId) =>
                                unawaited(_sendNote(departmentId: deptId)),
                          ),
                        'calendar' => const CalendarScreen(showBack: false),
                        'reports' =>
                            const DailyReportsScreen(showAppBar: false),
                        _ => _GmHomeScroll(
                            user: user,
                            stats: workspace.stats,
                            deptStats: deptStats,
                            actionQueue: actionQueue.take(8).toList(),
                            notes: workspace.gmNotes,
                            loading: workspace.isLoading,
                            onOpenTask: (t) => unawaited(_openTask(t.id)),
                            onSendNote: () => unawaited(_sendNote()),
                            onNoteForDept: (id) =>
                                unawaited(_sendNote(departmentId: id)),
                            onOpenDepartments: () {
                              final i = NavDestinations.indexOf(
                                user.role,
                                l10n,
                                'departments',
                              );
                              setState(() => _tabIndex = i < 0 ? 1 : i);
                            },
                            onSeeTasks: () {
                              setState(() => _deptFilter = null);
                            },
                            deptFilter: _deptFilter,
                            onDeptFilter: (id) =>
                                setState(() => _deptFilter = id),
                            filteredTasks: tasks.take(12).toList(),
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

class _GmHomeScroll extends StatelessWidget {
  const _GmHomeScroll({
    required this.user,
    required this.stats,
    required this.deptStats,
    required this.actionQueue,
    required this.notes,
    required this.loading,
    required this.onOpenTask,
    required this.onSendNote,
    required this.onNoteForDept,
    required this.onOpenDepartments,
    required this.onSeeTasks,
    required this.deptFilter,
    required this.onDeptFilter,
    required this.filteredTasks,
  });

  final UserModel user;
  final EmployeeTaskStats stats;
  final List<({int id, String name, EmployeeTaskStats stats})> deptStats;
  final List<WorkTask> actionQueue;
  final List<GmDepartmentNote> notes;
  final bool loading;
  final ValueChanged<WorkTask> onOpenTask;
  final VoidCallback onSendNote;
  final ValueChanged<int> onNoteForDept;
  final VoidCallback onOpenDepartments;
  final VoidCallback onSeeTasks;
  final int? deptFilter;
  final ValueChanged<int?> onDeptFilter;
  final List<WorkTask> filteredTasks;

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
                    l10n.roleGeneralManager,
                    style: TextStyle(
                      color: AppColors.textSecondaryOf(context),
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ],
              ),
            ),
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
              decoration: BoxDecoration(
                color: AppColors.brand.withValues(alpha: 0.12),
                borderRadius: BorderRadius.circular(999),
              ),
              child: Text(
                GmCopy.readOnlyBadge(context),
                style: const TextStyle(
                  color: AppColors.brand,
                  fontWeight: FontWeight.w800,
                  fontSize: 11,
                ),
              ),
            ),
          ],
        ),
        const SizedBox(height: 14),
        Text(
          GmCopy.companyDashboard(context),
          style: TextStyle(
            fontSize: 20,
            fontWeight: FontWeight.w800,
            letterSpacing: -0.3,
            color: AppColors.textPrimaryOf(context),
          ),
        ),
        const SizedBox(height: 14),
        _GmPrimaryAction(
          icon: Icons.mail_outline_rounded,
          label: GmCopy.sendNoteToHead(context),
          onTap: onSendNote,
        ),
        const SizedBox(height: 10),
        Row(
          children: [
            Expanded(
              child: _GmMiniAction(
                icon: Icons.apartment_rounded,
                label: l10n.navDepartments,
                onTap: onOpenDepartments,
              ),
            ),
            const SizedBox(width: 10),
            Expanded(
              child: _GmMiniAction(
                icon: Icons.list_alt_rounded,
                label: GmCopy.companyTasks(context),
                onTap: onSeeTasks,
              ),
            ),
          ],
        ),
        const SizedBox(height: 18),
        if (loading)
          const Padding(
            padding: EdgeInsets.all(24),
            child: Center(child: CircularProgressIndicator()),
          )
        else ...[
          CodexQuickStats(stats: stats),
          const SizedBox(height: 20),
          _SectionTitle(title: GmCopy.departmentsCompare(context)),
          const SizedBox(height: 10),
          for (final d in deptStats) ...[
            _DeptCompareCard(
              name: d.name,
              stats: d.stats,
              selected: deptFilter == d.id,
              onTap: () =>
                  onDeptFilter(deptFilter == d.id ? null : d.id),
              onNote: () => onNoteForDept(d.id),
            ),
            const SizedBox(height: 10),
          ],
          const SizedBox(height: 8),
          _SectionTitle(title: GmCopy.companyNeedsAttention(context)),
          const SizedBox(height: 10),
          DmNeedsActionList(tasks: actionQueue, onOpen: onOpenTask),
          const SizedBox(height: 20),
          _SectionTitle(title: GmCopy.companyTasks(context)),
          const SizedBox(height: 8),
          SizedBox(
            height: 36,
            child: ListView(
              scrollDirection: Axis.horizontal,
              children: [
                _FilterPill(
                  label: l10n.filterAll,
                  selected: deptFilter == null,
                  onTap: () => onDeptFilter(null),
                ),
                for (final d in deptStats)
                  _FilterPill(
                    label: d.name,
                    selected: deptFilter == d.id,
                    onTap: () => onDeptFilter(d.id),
                  ),
              ],
            ),
          ),
          const SizedBox(height: 10),
          if (filteredTasks.isEmpty)
            Text(
              l10n.emptyTasks,
              style: TextStyle(color: AppColors.textSecondaryOf(context)),
            )
          else
            for (final task in filteredTasks) ...[
              _ReadonlyTaskTile(
                task: task,
                onTap: () => onOpenTask(task),
              ),
              const SizedBox(height: 8),
            ],
          const SizedBox(height: 16),
          _SectionTitle(title: GmCopy.recentNotes(context)),
          const SizedBox(height: 10),
          if (notes.isEmpty)
            Text(
              GmCopy.emptyNotes(context),
              style: TextStyle(color: AppColors.textSecondaryOf(context)),
            )
          else
            for (final n in notes.take(5)) ...[
              _NoteTile(note: n),
              const CodexListDivider(indent: 0, endIndent: 0),
            ],
        ],
      ],
    );
  }
}

class _GmDepartmentsPane extends StatelessWidget {
  const _GmDepartmentsPane({
    required this.items,
    required this.onNote,
  });

  final List<({int id, String name, EmployeeTaskStats stats})> items;
  final ValueChanged<int> onNote;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);

    return ListView(
      padding: const EdgeInsets.fromLTRB(16, 12, 16, 24),
      children: [
        Text(
          l10n.departmentsOverviewTitle,
          style: TextStyle(
            fontWeight: FontWeight.w800,
            fontSize: 17,
            color: AppColors.textPrimaryOf(context),
          ),
        ),
        const SizedBox(height: 6),
        Text(
          GmCopy.readOnlyBadge(context),
          style: TextStyle(
            color: AppColors.textSecondaryOf(context),
            fontWeight: FontWeight.w600,
          ),
        ),
        const SizedBox(height: 14),
        for (final d in items) ...[
          _DeptCompareCard(
            name: d.name,
            stats: d.stats,
            selected: false,
            onTap: () => onNote(d.id),
            onNote: () => onNote(d.id),
            emphasizeNote: true,
          ),
          const SizedBox(height: 10),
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

class _GmPrimaryAction extends StatelessWidget {
  const _GmPrimaryAction({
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
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _GmMiniAction extends StatelessWidget {
  const _GmMiniAction({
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
      color: AppColors.card(context),
      borderRadius: BorderRadius.circular(16),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(16),
        child: Container(
          padding: const EdgeInsets.all(14),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(16),
            border: Border.all(color: AppColors.borderOf(context)),
          ),
          child: Row(
            children: [
              Icon(icon, color: AppColors.brand, size: 20),
              const SizedBox(width: 10),
              Expanded(
                child: Text(
                  label,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(
                    fontWeight: FontWeight.w800,
                    fontSize: 13,
                    color: AppColors.textPrimaryOf(context),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _DeptCompareCard extends StatelessWidget {
  const _DeptCompareCard({
    required this.name,
    required this.stats,
    required this.selected,
    required this.onTap,
    required this.onNote,
    this.emphasizeNote = false,
  });

  final String name;
  final EmployeeTaskStats stats;
  final bool selected;
  final VoidCallback onTap;
  final VoidCallback onNote;
  final bool emphasizeNote;

  @override
  Widget build(BuildContext context) {
    final rate = (stats.completionRate * 100).round();
    return Material(
      color: AppColors.card(context),
      borderRadius: BorderRadius.circular(18),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(18),
        child: Container(
          padding: const EdgeInsets.all(14),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(18),
            border: Border.all(
              color: selected ? AppColors.brand : AppColors.borderOf(context),
              width: selected ? 1.4 : 1,
            ),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  const Icon(Icons.apartment_rounded, color: AppColors.brand),
                  const SizedBox(width: 10),
                  Expanded(
                    child: Text(
                      name,
                      style: TextStyle(
                        fontWeight: FontWeight.w800,
                        color: AppColors.textPrimaryOf(context),
                      ),
                    ),
                  ),
                  Text(
                    '$rate%',
                    style: const TextStyle(
                      color: AppColors.brand,
                      fontWeight: FontWeight.w800,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 10),
              Text(
                '${DmCopy.assigned(context)} ${stats.total} · '
                '${DmCopy.awaitingReview(context)} ${stats.underReview} · '
                '${DmCopy.stuck(context)} ${stats.blocked} · '
                '${DmCopy.overdue(context)} ${stats.overdue}',
                style: TextStyle(
                  fontSize: 12,
                  color: AppColors.textSecondaryOf(context),
                ),
              ),
              const SizedBox(height: 10),
              Align(
                alignment: AlignmentDirectional.centerEnd,
                child: TextButton.icon(
                  onPressed: onNote,
                  icon: const Icon(Icons.mail_outline_rounded, size: 18),
                  label: Text(
                    emphasizeNote
                        ? GmCopy.sendNoteToHead(context)
                        : GmCopy.sendNoteToHead(context),
                  ),
                  style: TextButton.styleFrom(foregroundColor: AppColors.brand),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _FilterPill extends StatelessWidget {
  const _FilterPill({
    required this.label,
    required this.selected,
    required this.onTap,
  });

  final String label;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsetsDirectional.only(end: 6),
      child: ChoiceChip(
        label: Text(label),
        selected: selected,
        onSelected: (_) => onTap(),
        selectedColor: AppColors.brand.withValues(alpha: 0.15),
        labelStyle: TextStyle(
          fontWeight: FontWeight.w700,
          fontSize: 12,
          color: selected
              ? AppColors.brand
              : AppColors.textSecondaryOf(context),
        ),
        side: BorderSide(
          color: selected ? AppColors.brand : AppColors.borderOf(context),
        ),
      ),
    );
  }
}

class _ReadonlyTaskTile extends StatelessWidget {
  const _ReadonlyTaskTile({required this.task, required this.onTap});

  final WorkTask task;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final workspace = context.watch<WorkspaceProvider>();
    final dept = workspace.departmentName(task.departmentId);
    return Material(
      color: AppColors.card(context),
      borderRadius: BorderRadius.circular(14),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(14),
        child: Container(
          padding: const EdgeInsets.all(14),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(14),
            border: Border.all(color: AppColors.borderOf(context)),
          ),
          child: Row(
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      task.title,
                      style: TextStyle(
                        fontWeight: FontWeight.w800,
                        color: AppColors.textPrimaryOf(context),
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      '$dept · ${task.assigneeName} · '
                      '${EmployeeCopy.taskStatus(l10n, task.status)}',
                      style: TextStyle(
                        fontSize: 12,
                        color: AppColors.textSecondaryOf(context),
                      ),
                    ),
                  ],
                ),
              ),
              Icon(
                Icons.visibility_outlined,
                color: AppColors.textSecondaryOf(context),
                size: 20,
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _NoteTile extends StatelessWidget {
  const _NoteTile({required this.note});

  final GmDepartmentNote note;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 10),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            '${note.departmentName} · ${note.toUserName}',
            style: TextStyle(
              fontWeight: FontWeight.w800,
              color: AppColors.textPrimaryOf(context),
            ),
          ),
          const SizedBox(height: 4),
          Text(
            note.body,
            style: TextStyle(color: AppColors.textSecondaryOf(context)),
          ),
          const SizedBox(height: 4),
          Text(
            DateFormat.yMMMd().add_jm().format(note.createdAt),
            style: TextStyle(
              fontSize: 11,
              color: AppColors.textSecondaryOf(context),
            ),
          ),
        ],
      ),
    );
  }
}
