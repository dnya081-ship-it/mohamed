import 'dart:async';
import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:usermanager/core/utils/app_date_formats.dart';
import 'package:provider/provider.dart';
import 'package:usermanager/core/constants/app_routes.dart';
import 'package:usermanager/core/navigation/session_navigator.dart';
import 'package:usermanager/core/theme/app_colors.dart';
import 'package:usermanager/core/utils/employee_copy.dart';
import 'package:usermanager/l10n/app_localizations.dart';
import 'package:usermanager/models/announcement.dart';
import 'package:usermanager/models/task_model.dart';
import 'package:usermanager/models/user_model.dart';
import 'package:usermanager/models/work_task.dart';
import 'package:usermanager/providers/auth_provider.dart';
import 'package:usermanager/providers/workspace_provider.dart';
import 'package:usermanager/services/task_service.dart';
import 'package:usermanager/screens/calendar/calendar_screen.dart';
import 'package:usermanager/screens/settings/settings_screen.dart';
import 'package:usermanager/widgets/codex_ambient_background.dart';
import 'package:usermanager/widgets/codex_center_fab_nav.dart';
import 'package:usermanager/widgets/codex_shell_app_bar.dart';
import 'package:usermanager/widgets/codex_shell_body.dart';
import 'package:usermanager/widgets/dashboard_sheet_clipper.dart';
import 'package:usermanager/widgets/incoming_task_bottom_sheet.dart';
import 'package:usermanager/widgets/page_dot_indicator.dart';
import 'package:usermanager/widgets/primary_button.dart';
import 'package:usermanager/widgets/user_avatar.dart';

/// Employee home: navy cover settles (with flip) into profile header, then content.
class EmployeeHomeScreen extends StatefulWidget {
  const EmployeeHomeScreen({super.key, this.animateFromLogin = false});

  final bool animateFromLogin;

  @override
  State<EmployeeHomeScreen> createState() => _EmployeeHomeScreenState();
}

class _EmployeeHomeScreenState extends State<EmployeeHomeScreen>
    with SingleTickerProviderStateMixin {
  /// Compact settled navy header — scrolls with page content.
  static const _headerRestHeight = 168.0;
  static const _settleDuration = Duration(milliseconds: 900);

  late final AnimationController _settleController = AnimationController(
    vsync: this,
    duration: _settleDuration,
    value: widget.animateFromLogin ? 0 : 1,
  );
  late final Animation<double> _settleAnimation = CurvedAnimation(
    parent: _settleController,
    curve: Curves.easeInOutCubic,
  );

  final _scrollController = ScrollController();
  var _tabIndex = 0;
  var _taskFilter = _TaskFilter.all;
  var _announcementIndex = 0;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      final auth = context.read<AuthProvider>();
      final user = auth.user;
      if (user != null) {
        context.read<TaskService>().demoMode = auth.isDemoSession;
        unawaited(
          context.read<WorkspaceProvider>().loadFor(
            user,
            demoSession: auth.isDemoSession,
          ),
        );
      }
      if (widget.animateFromLogin) {
        unawaited(_settleController.forward());
      }
    });
  }

  @override
  void dispose() {
    _settleController.dispose();
    _scrollController.dispose();
    super.dispose();
  }

  void _openTask(WorkTask task) {
    unawaited(
      Navigator.of(context, rootNavigator: true).pushNamed(
        AppRoutes.taskDetail,
        arguments: task.id,
      ),
    );
  }

  Future<void> _simulateIncomingTask() async {
    final l10n = AppLocalizations.of(context);
    final now = DateTime.now();
    final sample = TaskModel(
      id: 4092,
      title: 'Build Employee Task API Integration',
      description:
          'Connect the Flutter task dashboard with the Laravel Sanctum endpoints and test real-time push notifications across live team devices.',
      assignedBy: 'Omar Faris',
      assignedByTitle: 'IT Department Lead',
      priority: 'high',
      dueDate: DateTime(now.year, now.month, now.day, 17),
      status: 'pending',
      branchTag: 'feat/api-sanctum',
      estimateLabel: '2.5 hrs',
      kpiPoints: 120,
      verified: true,
    );

    final result = await IncomingTaskBottomSheet.show(context, sample);
    if (!mounted || result == null) return;
    final message = switch (result) {
      IncomingTaskSheetResult.accepted => l10n.incomingTaskAcceptedSnack,
      IncomingTaskSheetResult.declined => l10n.incomingTaskDeclinedSnack,
      IncomingTaskSheetResult.timedOut => l10n.incomingTaskTimedOut,
      IncomingTaskSheetResult.dismissed => null,
    };
    if (message == null) return;
    ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(message)));
  }

  Future<void> _quickTransition(WorkTask task, WorkTaskStatus to) async {
    final user = context.read<AuthProvider>().user;
    if (user == null) return;
    try {
      await context.read<WorkspaceProvider>().transitionTask(
            actor: user,
            taskId: task.id,
            to: to,
            reason: to == WorkTaskStatus.rejected ? 'Declined' : null,
            completionNote:
                to == WorkTaskStatus.completed ? 'Marked complete' : null,
          );
    } catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(e.toString())),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final auth = context.watch<AuthProvider>();
    final workspace = context.watch<WorkspaceProvider>();
    final user = auth.user;
    final size = MediaQuery.sizeOf(context);
    final topInset = MediaQuery.paddingOf(context).top;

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

    final filtered = _filterTasks(workspace.tasks, _taskFilter);

    return AnnotatedRegion<SystemUiOverlayStyle>(
      value: AppColors.isDark(context)
          ? SystemUiOverlayStyle.light
          : SystemUiOverlayStyle.dark,
      child: Scaffold(
        backgroundColor: AppColors.canvas(context),
        appBar: const CodexShellAppBar(showProfile: true),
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
                  child: AnimatedBuilder(
                  animation: _settleAnimation,
                  builder: (context, child) {
                    final settle = _settleAnimation.value;
                    final settled = settle >= 0.995;

                    if (settled || !widget.animateFromLogin) {
                      return _tabBody(
                        l10n: l10n,
                        auth: auth,
                        user: user,
                        workspace: workspace,
                        filtered: filtered,
                        topInset: topInset,
                        embedHeader: true,
                      );
                    }

                    final headerHeight = size.height -
                        ((size.height - (_headerRestHeight + topInset)) *
                            settle);

                    // Continuity with login navy cover + gentle flip settle.
                    final flip = (1.0 - settle) * 0.55;

                    return Stack(
                      children: [
                        Positioned(
                          top: 0,
                          left: 0,
                          right: 0,
                          height: headerHeight,
                          child: Transform(
                            alignment: Alignment.bottomCenter,
                            transform: Matrix4.identity()
                              ..setEntry(3, 2, 0.0012)
                              ..rotateX(flip),
                            child: _NavyHeaderShell(
                              curveSize: 36 * settle,
                              child: Opacity(
                                opacity:
                                    (0.35 + settle * 0.65).clamp(0.0, 1.0),
                                child: _EmployeeHeader(
                                  user: user,
                                  topInset: 0,
                                  compact: settle < 0.55,
                                ),
                              ),
                            ),
                          ),
                        ),
                        Positioned(
                          top: headerHeight - (22 * settle),
                          left: 0,
                          right: 0,
                          bottom: 0,
                          child: Opacity(
                            opacity: settle.clamp(0.0, 1.0),
                            child: _tabBody(
                              l10n: l10n,
                              auth: auth,
                              user: user,
                              workspace: workspace,
                              filtered: filtered,
                              topInset: topInset,
                              embedHeader: false,
                            ),
                          ),
                        ),
                      ],
                    );
                  },
                ),
              ),
            ],
            ),
          ),
        ),
        extendBody: true,
        bottomNavigationBar: CodexCenterFabNav(
          index: _tabIndex,
          user: user,
          onChanged: (value) {
            setState(() => _tabIndex = value);
          },
        ),
      ),
    );
  }

  Widget _tabBody({
    required AppLocalizations l10n,
    required AuthProvider auth,
    required UserModel user,
    required WorkspaceProvider workspace,
    required List<WorkTask> filtered,
    required double topInset,
    required bool embedHeader,
  }) {
    return switch (_tabIndex) {
      1 => _TasksPane(
          tasks: filtered,
          filter: _taskFilter,
          onFilterChanged: (value) => setState(() => _taskFilter = value),
          onOpen: _openTask,
          onQuick: _quickTransition,
          scrollController: _scrollController,
        ),
      2 => const CalendarScreen(showBack: false),
      3 => const SettingsScreen(showAppBar: false),
      _ => _HomeScroll(
          controller: _scrollController,
          isDemo: auth.isDemoSession,
          onSimulateIncoming: () => unawaited(_simulateIncomingTask()),
          stats: workspace.stats,
          announcements: workspace.announcements,
          announcementIndex: _announcementIndex,
          onAnnouncementIndex: (value) {
            setState(() => _announcementIndex = value);
          },
          tasks: filtered.take(4).toList(),
          filter: _taskFilter,
          onFilterChanged: (value) => setState(() => _taskFilter = value),
          onOpenTask: _openTask,
          onQuick: _quickTransition,
          onSeeAllTasks: () => setState(() => _tabIndex = 1),
          loading: workspace.isLoading,
          header: embedHeader
              ? _NavyHeaderShell(
                  curveSize: 34,
                  child: _EmployeeHeader(
                    user: user,
                    topInset: 0,
                    compact: false,
                  ),
                )
              : null,
        ),
    };
  }

  List<WorkTask> _filterTasks(List<WorkTask> tasks, _TaskFilter filter) {
    return switch (filter) {
      _TaskFilter.all => tasks,
      _TaskFilter.created => tasks
          .where((t) => t.status == WorkTaskStatus.pendingAcceptance)
          .toList(),
      _TaskFilter.inProgress => tasks
          .where(
            (t) =>
                t.status == WorkTaskStatus.inProgress ||
                t.status == WorkTaskStatus.accepted ||
                t.status == WorkTaskStatus.returned,
          )
          .toList(),
      _TaskFilter.completed =>
        tasks.where((t) => t.status == WorkTaskStatus.completed).toList(),
    };
  }
}

enum _TaskFilter { all, created, inProgress, completed }

/// Settled header shell — brand identity fill + wave clip (transition preserved).
class _NavyHeaderShell extends StatelessWidget {
  const _NavyHeaderShell({required this.curveSize, required this.child});

  final double curveSize;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    return ClipPath(
      clipper: DashboardHeaderClipper(curveSize: math.max(24.0, curveSize)),
      child: DecoratedBox(
        decoration: const BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            colors: [
              AppColors.brandDark,
              AppColors.brand,
              Color(0xFFB01058),
            ],
          ),
        ),
        child: child,
      ),
    );
  }
}

class _EmployeeHeader extends StatelessWidget {
  const _EmployeeHeader({
    required this.user,
    required this.topInset,
    required this.compact,
  });

  final UserModel user;
  final double topInset;
  final bool compact;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final firstName = user.name.trim().split(RegExp(r'\s+')).first;
    final greeting = EmployeeCopy.greeting(l10n, DateTime.now());
    final title = user.jobTitle ?? l10n.jobTitleFallback;

    return Padding(
      padding: EdgeInsets.fromLTRB(18, topInset + 8, 18, compact ? 28 : 36),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          _Avatar(user: user),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  greeting,
                  style: TextStyle(
                    color: Colors.white.withValues(alpha: 0.72),
                    fontSize: 12,
                    fontWeight: FontWeight.w500,
                  ),
                ),
                const SizedBox(height: 2),
                Text(
                  user.name.isEmpty ? firstName : user.name,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(
                    color: Colors.white,
                    fontSize: 18,
                    fontWeight: FontWeight.w800,
                  ),
                ),
                if (!compact) ...[
                  const SizedBox(height: 8),
                  Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 10,
                      vertical: 5,
                    ),
                    decoration: BoxDecoration(
                      color: Colors.white.withValues(alpha: 0.12),
                      borderRadius: BorderRadius.circular(999),
                      border: Border.all(
                        color: Colors.white.withValues(alpha: 0.14),
                      ),
                    ),
                    child: Text(
                      title,
                      style: const TextStyle(
                        color: Color(0xFFF9A8D4),
                        fontSize: 11,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                  ),
                ],
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _Avatar extends StatelessWidget {
  const _Avatar({required this.user});

  final UserModel user;

  @override
  Widget build(BuildContext context) {
    return Stack(
      clipBehavior: Clip.none,
      children: [
        UserAvatar(
          user: user,
          radius: 26,
          backgroundColor: const Color(0xFF1E293B),
          foregroundColor: const Color(0xFFFBCFE8),
          border: Border.all(
            color: Colors.white.withValues(alpha: 0.35),
            width: 2,
          ),
        ),
        Positioned(
          bottom: 1,
          right: 1,
          child: Container(
            width: 12,
            height: 12,
            decoration: BoxDecoration(
              color: AppColors.success,
              shape: BoxShape.circle,
              border: Border.all(color: AppColors.brandDark, width: 2),
            ),
          ),
        ),
      ],
    );
  }
}

class _HomeScroll extends StatelessWidget {
  const _HomeScroll({
    required this.controller,
    required this.isDemo,
    required this.onSimulateIncoming,
    required this.stats,
    required this.announcements,
    required this.announcementIndex,
    required this.onAnnouncementIndex,
    required this.tasks,
    required this.filter,
    required this.onFilterChanged,
    required this.onOpenTask,
    required this.onQuick,
    required this.onSeeAllTasks,
    required this.loading,
    this.header,
  });

  final ScrollController controller;
  final bool isDemo;
  final VoidCallback onSimulateIncoming;
  final EmployeeTaskStats stats;
  final List<Announcement> announcements;
  final int announcementIndex;
  final ValueChanged<int> onAnnouncementIndex;
  final List<WorkTask> tasks;
  final _TaskFilter filter;
  final ValueChanged<_TaskFilter> onFilterChanged;
  final ValueChanged<WorkTask> onOpenTask;
  final Future<void> Function(WorkTask task, WorkTaskStatus to) onQuick;
  final VoidCallback onSeeAllTasks;
  final bool loading;
  final Widget? header;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);

    return ListView(
      controller: controller,
      padding: EdgeInsets.only(bottom: 16, top: header == null ? 8 : 0),
      children: [
        ?header,
        Transform.translate(
          offset: Offset(0, header == null ? 0 : -22),
          child: Padding(
            padding: const EdgeInsets.fromLTRB(16, 0, 16, 0),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                _StatsRow(stats: stats),
                if (isDemo) ...[
                  const SizedBox(height: 10),
                  Text(
                    l10n.demoDataNotice,
                    style: TextStyle(
                      color: AppColors.textSecondaryOf(context),
                      fontSize: 12,
                    ),
                  ),
                  const SizedBox(height: 12),
                  SizedBox(
                    width: double.infinity,
                    height: 46,
                    child: OutlinedButton.icon(
                      onPressed: onSimulateIncoming,
                      style: OutlinedButton.styleFrom(
                        foregroundColor: AppColors.brand,
                        side: const BorderSide(color: AppColors.brand),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(14),
                        ),
                      ),
                      icon: const Icon(Icons.notifications_active_outlined),
                      label: Text(
                        l10n.simulateIncomingTask,
                        style: const TextStyle(fontWeight: FontWeight.w800),
                      ),
                    ),
                  ),
                ],
                const SizedBox(height: 14),
                _AnnouncementsCard(
                  announcements: announcements,
                  index: announcementIndex,
                  onIndexChanged: onAnnouncementIndex,
                ),
                const SizedBox(height: 16),
                Row(
                  children: [
                    Expanded(
                      child: Text(
                        l10n.myTasksTitle,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: TextStyle(
                          fontSize: 17,
                          fontWeight: FontWeight.w800,
                          color: AppColors.textPrimaryOf(context),
                        ),
                      ),
                    ),
                    TextButton(
                      onPressed: onSeeAllTasks,
                      style: TextButton.styleFrom(
                        foregroundColor: AppColors.brand,
                        padding: EdgeInsets.zero,
                        minimumSize: Size.zero,
                        tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                      ),
                      child: Text(
                        l10n.viewAll,
                        style: const TextStyle(fontWeight: FontWeight.w800),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 8),
                _TaskFilters(filter: filter, onChanged: onFilterChanged),
                const SizedBox(height: 12),
                if (loading)
                  const Padding(
                    padding: EdgeInsets.all(24),
                    child: Center(child: CircularProgressIndicator()),
                  )
                else if (tasks.isEmpty)
                  Padding(
                    padding: const EdgeInsets.all(20),
                    child: Text(
                      l10n.emptyTasks,
                      style: TextStyle(
                        color: AppColors.textSecondaryOf(context),
                      ),
                    ),
                  )
                else
                  for (final task in tasks) ...[
                    _TaskCard(
                      task: task,
                      onTap: () => onOpenTask(task),
                      onQuick: onQuick,
                    ),
                    const SizedBox(height: 10),
                  ],
              ],
            ),
          ),
        ),
      ],
    );
  }
}

class _StatsRow extends StatelessWidget {
  const _StatsRow({required this.stats});

  final EmployeeTaskStats stats;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return Row(
      children: [
        Expanded(
          child: _StatTile(
            label: l10n.statTotalTasks,
            value: '${stats.total}',
            color: AppColors.textPrimaryOf(context),
          ),
        ),
        const SizedBox(width: 8),
        Expanded(
          child: _StatTile(
            label: l10n.statCompleted,
            value: '${stats.completed}',
            color: AppColors.success,
          ),
        ),
        const SizedBox(width: 8),
        Expanded(
          child: _StatTile(
            label: l10n.statInProgress,
            value: '${stats.inProgress}',
            color: AppColors.info,
          ),
        ),
        const SizedBox(width: 8),
        Expanded(
          child: _StatTile(
            label: l10n.statOverdue,
            value: '${stats.overdue}',
            color: AppColors.error,
          ),
        ),
      ],
    );
  }
}

class _StatTile extends StatelessWidget {
  const _StatTile({
    required this.label,
    required this.value,
    required this.color,
  });

  final String label;
  final String value;
  final Color color;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(vertical: 12, horizontal: 6),
      decoration: BoxDecoration(
        color: AppColors.card(context),
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: AppColors.borderOf(context)),
        boxShadow: AppColors.cardShadow(context),
      ),
      child: Column(
        children: [
          Text(
            value,
            style: TextStyle(
              color: color,
              fontSize: 18,
              fontWeight: FontWeight.w800,
            ),
          ),
          const SizedBox(height: 2),
          Text(
            label,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: TextStyle(
              color: AppColors.textSecondaryOf(context),
              fontSize: 10,
              fontWeight: FontWeight.w600,
            ),
          ),
        ],
      ),
    );
  }
}

class _AnnouncementsCard extends StatefulWidget {
  const _AnnouncementsCard({
    required this.announcements,
    required this.index,
    required this.onIndexChanged,
  });

  final List<Announcement> announcements;
  final int index;
  final ValueChanged<int> onIndexChanged;

  @override
  State<_AnnouncementsCard> createState() => _AnnouncementsCardState();
}

class _AnnouncementsCardState extends State<_AnnouncementsCard> {
  late final PageController _controller;

  @override
  void initState() {
    super.initState();
    _controller = PageController(initialPage: widget.index);
  }

  @override
  void didUpdateWidget(covariant _AnnouncementsCard oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.index != widget.index &&
        _controller.hasClients &&
        _controller.page?.round() != widget.index) {
      _controller.jumpToPage(widget.index);
    }
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    if (widget.announcements.isEmpty) {
      return _SectionShell(
        bordered: false,
        child: Text(
          l10n.emptyAnnouncements,
          style: TextStyle(color: AppColors.textSecondaryOf(context)),
        ),
      );
    }

    final safeIndex = widget.index.clamp(0, widget.announcements.length - 1);

    return _SectionShell(
      bordered: false,
      child: Column(
        children: [
          SizedBox(
            height: 196,
            child: PageView.builder(
              itemCount: widget.announcements.length,
              controller: _controller,
              onPageChanged: widget.onIndexChanged,
              itemBuilder: (context, i) {
                return _AnnouncementSlide(
                  announcement: widget.announcements[i],
                );
              },
            ),
          ),
          const SizedBox(height: 12),
          PageDotIndicator(
            count: widget.announcements.length,
            index: safeIndex,
          ),
        ],
      ),
    );
  }
}

class _AnnouncementSlide extends StatelessWidget {
  const _AnnouncementSlide({required this.announcement});

  final Announcement announcement;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.fromLTRB(18, 18, 18, 16),
      decoration: BoxDecoration(
        color: AppColors.brandWash(context),
        borderRadius: const BorderRadius.all(Radius.circular(20)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                decoration: BoxDecoration(
                  color: AppColors.brand,
                  borderRadius: BorderRadius.circular(999),
                ),
                child: Text(
                  EmployeeCopy.announcementPriority(
                    l10n,
                    announcement.priority,
                  ),
                  style: const TextStyle(
                    color: Colors.white,
                    fontSize: 11,
                    fontWeight: FontWeight.w800,
                  ),
                ),
              ),
              const Spacer(),
              const Icon(Icons.campaign_rounded, size: 22, color: AppColors.brand),
            ],
          ),
          const SizedBox(height: 14),
          Text(
            announcement.title,
            maxLines: 2,
            overflow: TextOverflow.ellipsis,
            style: TextStyle(
              fontWeight: FontWeight.w800,
              fontSize: 16,
              height: 1.25,
              color: AppColors.textPrimaryOf(context),
            ),
          ),
          const SizedBox(height: 8),
          Expanded(
            child: Text(
              announcement.content,
              maxLines: 4,
              overflow: TextOverflow.ellipsis,
              style: TextStyle(
                color: AppColors.textSecondaryOf(context),
                height: 1.4,
                fontSize: 14,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _SectionShell extends StatelessWidget {
  const _SectionShell({
    required this.child,
    this.bordered = true,
  });

  final Widget child;
  final bool bordered;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.fromLTRB(14, 14, 14, 12),
      decoration: BoxDecoration(
        color: AppColors.card(context),
        borderRadius: const BorderRadius.all(Radius.circular(22)),
        border: bordered
            ? Border.all(color: AppColors.borderOf(context))
            : null,
        boxShadow: AppColors.cardShadow(context),
      ),
      child: child,
    );
  }
}

class _TaskFilters extends StatelessWidget {
  const _TaskFilters({required this.filter, required this.onChanged});

  final _TaskFilter filter;
  final ValueChanged<_TaskFilter> onChanged;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final items = <(_TaskFilter, String)>[
      (_TaskFilter.all, l10n.filterAll),
      (_TaskFilter.created, l10n.filterNew),
      (_TaskFilter.inProgress, l10n.filterInProgress),
      (_TaskFilter.completed, l10n.filterDone),
    ];

    return Container(
      padding: const EdgeInsets.all(4),
      decoration: BoxDecoration(
        color: AppColors.mutedFill(context),
        borderRadius: BorderRadius.circular(999),
        border: Border.all(color: AppColors.borderOf(context)),
      ),
      child: Row(
        children: [
          for (final item in items)
            Expanded(
              child: GestureDetector(
                onTap: () => onChanged(item.$1),
                child: AnimatedContainer(
                  duration: const Duration(milliseconds: 180),
                  padding: const EdgeInsets.symmetric(vertical: 8),
                  decoration: BoxDecoration(
                    color: filter == item.$1
                        ? AppColors.card(context)
                        : Colors.transparent,
                    borderRadius: BorderRadius.circular(999),
                    boxShadow: filter == item.$1
                        ? AppColors.cardShadow(context)
                        : null,
                  ),
                  alignment: Alignment.center,
                  child: Text(
                    item.$2,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: TextStyle(
                      color: filter == item.$1
                          ? AppColors.textPrimaryOf(context)
                          : AppColors.textSecondaryOf(context),
                      fontWeight: FontWeight.w700,
                      fontSize: 11,
                    ),
                  ),
                ),
              ),
            ),
        ],
      ),
    );
  }
}

class _TaskCard extends StatelessWidget {
  const _TaskCard({
    required this.task,
    required this.onTap,
    required this.onQuick,
  });

  final WorkTask task;
  final VoidCallback onTap;
  final Future<void> Function(WorkTask task, WorkTaskStatus to) onQuick;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final date = AppDateFormats.mediumDateTime(context, task.dueDate);
    final statusColor = switch (task.status) {
      WorkTaskStatus.completed => AppColors.success,
      WorkTaskStatus.overdue || WorkTaskStatus.blocked => AppColors.error,
      WorkTaskStatus.underReview || WorkTaskStatus.returned =>
        AppColors.warning,
      WorkTaskStatus.inProgress || WorkTaskStatus.accepted => AppColors.info,
      WorkTaskStatus.pendingAcceptance || WorkTaskStatus.rejected =>
        AppColors.brand,
    };

    final canAccept =
        TaskTransitions.canTransition(task.status, WorkTaskStatus.accepted);
    final canComplete =
        TaskTransitions.canTransition(task.status, WorkTaskStatus.completed) &&
            task.status != WorkTaskStatus.underReview;
    final canReject =
        TaskTransitions.canTransition(task.status, WorkTaskStatus.rejected);

    return Material(
      color: AppColors.card(context),
      borderRadius: const BorderRadius.all(Radius.circular(24)),
      child: InkWell(
        onTap: onTap,
        borderRadius: const BorderRadius.all(Radius.circular(24)),
        child: Ink(
          padding: const EdgeInsets.all(16),
          decoration: BoxDecoration(
            borderRadius: const BorderRadius.all(Radius.circular(24)),
            border: Border.all(color: AppColors.borderOf(context)),
            boxShadow: AppColors.cardShadow(context),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          EmployeeCopy.taskStatus(l10n, task.status)
                              .toUpperCase(),
                          style: TextStyle(
                            color: statusColor,
                            fontSize: 10,
                            fontWeight: FontWeight.w800,
                            letterSpacing: 0.4,
                          ),
                        ),
                        const SizedBox(height: 4),
                        Text(
                          task.title,
                          style: TextStyle(
                            fontSize: 15,
                            fontWeight: FontWeight.w800,
                            color: AppColors.textPrimaryOf(context),
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(width: 8),
                  Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 10,
                      vertical: 5,
                    ),
                    decoration: BoxDecoration(
                      color: AppColors.brand.withValues(alpha: 0.12),
                      borderRadius: const BorderRadius.all(Radius.circular(999)),
                    ),
                    child: Text(
                      l10n.priorityBadge(
                        EmployeeCopy.taskPriority(l10n, task.priority),
                      ),
                      style: const TextStyle(
                        color: AppColors.brand,
                        fontSize: 10,
                        fontWeight: FontWeight.w800,
                      ),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 8),
              Text(
                task.description,
                maxLines: 2,
                overflow: TextOverflow.ellipsis,
                style: TextStyle(
                  color: AppColors.textSecondaryOf(context),
                  fontSize: 12.5,
                  height: 1.4,
                ),
              ),
              const SizedBox(height: 12),
              Row(
                children: [
                  Expanded(
                    child: Container(
                      padding: const EdgeInsets.all(8),
                      decoration: BoxDecoration(
                        color: AppColors.mutedFill(context),
                        borderRadius: BorderRadius.circular(14),
                      ),
                      child: Row(
                        children: [
                          CircleAvatar(
                            radius: 12,
                            backgroundColor:
                                AppColors.brand.withValues(alpha: 0.14),
                            child: Text(
                              task.assigneeName.isEmpty
                                  ? '?'
                                  : task.assigneeName.characters.first
                                      .toUpperCase(),
                              style: const TextStyle(
                                color: AppColors.brand,
                                fontSize: 11,
                                fontWeight: FontWeight.w800,
                              ),
                            ),
                          ),
                          const SizedBox(width: 8),
                          Expanded(
                            child: Text(
                              task.assigneeName,
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: TextStyle(
                                fontSize: 12,
                                fontWeight: FontWeight.w700,
                                color: AppColors.textPrimaryOf(context),
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                  const SizedBox(width: 8),
                  Expanded(
                    child: Container(
                      padding: const EdgeInsets.all(8),
                      decoration: BoxDecoration(
                        color: AppColors.mutedFill(context),
                        borderRadius: BorderRadius.circular(14),
                      ),
                      child: Row(
                        children: [
                          Icon(
                            Icons.event_rounded,
                            size: 16,
                            color: AppColors.brand,
                          ),
                          const SizedBox(width: 6),
                          Expanded(
                            child: Text(
                              date,
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: TextStyle(
                                fontSize: 12,
                                fontWeight: FontWeight.w700,
                                color: AppColors.textPrimaryOf(context),
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 12),
              Row(
                children: [
                  if (canReject)
                    _MiniAction(
                      icon: Icons.report_problem_outlined,
                      color: AppColors.error,
                      fill: AppColors.error.withValues(alpha: 0.1),
                      onTap: () => onQuick(task, WorkTaskStatus.rejected),
                    ),
                  if (canReject) const SizedBox(width: 8),
                  if (canAccept)
                    Expanded(
                      child: _PillAction(
                        label: l10n.acceptAndContinue,
                        color: AppColors.brand,
                        onTap: () => onQuick(task, WorkTaskStatus.accepted),
                      ),
                    ),
                  if (canAccept && canComplete) const SizedBox(width: 8),
                  if (canComplete)
                    Expanded(
                      child: _PillAction(
                        label: l10n.completeTask,
                        color: AppColors.brand,
                        icon: Icons.check_rounded,
                        onTap: () => onQuick(task, WorkTaskStatus.completed),
                      ),
                    ),
                  if (!canAccept && !canComplete && !canReject)
                    Expanded(
                      child: _PillAction(
                        label: l10n.detailsAction,
                        color: AppColors.brand,
                        onTap: onTap,
                      ),
                    ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _MiniAction extends StatelessWidget {
  const _MiniAction({
    required this.icon,
    required this.color,
    required this.fill,
    required this.onTap,
  });

  final IconData icon;
  final Color color;
  final Color fill;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Material(
      color: fill,
      borderRadius: BorderRadius.circular(12),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(12),
        child: SizedBox(
          width: 42,
          height: 40,
          child: Icon(icon, color: color, size: 20),
        ),
      ),
    );
  }
}

class _PillAction extends StatelessWidget {
  const _PillAction({
    required this.label,
    required this.color,
    required this.onTap,
    this.icon,
  });

  final String label;
  final Color color;
  final VoidCallback onTap;
  final IconData? icon;

  @override
  Widget build(BuildContext context) {
    return Material(
      color: color.withValues(alpha: 0.12),
      borderRadius: BorderRadius.circular(12),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(12),
        child: SizedBox(
          height: 40,
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 8),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                if (icon != null) ...[
                  Icon(icon, size: 16, color: color),
                  const SizedBox(width: 4),
                ],
                Flexible(
                  child: Text(
                    label,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    textAlign: TextAlign.center,
                    style: TextStyle(
                      color: color,
                      fontWeight: FontWeight.w800,
                      fontSize: 12,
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

class _TasksPane extends StatelessWidget {
  const _TasksPane({
    required this.tasks,
    required this.filter,
    required this.onFilterChanged,
    required this.onOpen,
    required this.onQuick,
    required this.scrollController,
  });

  final List<WorkTask> tasks;
  final _TaskFilter filter;
  final ValueChanged<_TaskFilter> onFilterChanged;
  final ValueChanged<WorkTask> onOpen;
  final Future<void> Function(WorkTask task, WorkTaskStatus to) onQuick;
  final ScrollController scrollController;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return ListView.builder(
      controller: scrollController,
      padding: const EdgeInsets.fromLTRB(18, 16, 18, 16),
      itemCount: tasks.isEmpty ? 3 : tasks.length + 2,
      itemBuilder: (context, index) {
        if (index == 0) {
          return Text(
            l10n.myTasksTitle,
            style: TextStyle(
              fontSize: 18,
              fontWeight: FontWeight.w800,
              color: AppColors.textPrimaryOf(context),
            ),
          );
        }
        if (index == 1) {
          return Padding(
            padding: const EdgeInsets.only(top: 12, bottom: 12),
            child: _TaskFilters(filter: filter, onChanged: onFilterChanged),
          );
        }
        if (tasks.isEmpty) {
          return Text(l10n.emptyTasks);
        }
        final task = tasks[index - 2];
        return Padding(
          padding: const EdgeInsets.only(bottom: 10),
          child: _TaskCard(
            task: task,
            onTap: () => onOpen(task),
            onQuick: onQuick,
          ),
        );
      },
    );
  }
}

