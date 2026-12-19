import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:provider/provider.dart';
import 'package:usermanager/core/auth/user_role.dart';
import 'package:usermanager/core/constants/app_routes.dart';
import 'package:usermanager/core/navigation/nav_destinations.dart';
import 'package:usermanager/core/navigation/session_navigator.dart';
import 'package:usermanager/core/theme/app_colors.dart';
import 'package:usermanager/data/sample_dashboard_data.dart';
import 'package:usermanager/l10n/app_localizations.dart';
import 'package:usermanager/models/ad_banner_model.dart';
import 'package:usermanager/models/dashboard_task_model.dart';
import 'package:usermanager/models/user_model.dart';
import 'package:usermanager/providers/auth_provider.dart';
import 'package:usermanager/providers/workspace_provider.dart';
import 'package:usermanager/screens/calendar/calendar_screen.dart';
import 'package:usermanager/screens/settings/settings_screen.dart';
import 'package:usermanager/widgets/ad_board.dart';
import 'package:usermanager/widgets/codex_ambient_background.dart';
import 'package:usermanager/widgets/codex_center_fab_nav.dart';
import 'package:usermanager/widgets/codex_logo.dart';
import 'package:usermanager/widgets/codex_shell_body.dart';
import 'package:usermanager/widgets/primary_button.dart';
import 'package:usermanager/widgets/task_list_tile.dart';
import 'package:usermanager/widgets/user_avatar.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key, this.animateFromLogin = false});

  /// Continues the navy cover from sign-in and settles it into the top header.
  final bool animateFromLogin;

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen>
    with SingleTickerProviderStateMixin {
  /// Compact settled header — scrolls with page content after settle.
  static const _headerRestHeight = 210.0;
  static const _settleDuration = Duration(milliseconds: 850);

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
  var _headerPill = 0;
  var _taskFilter = DashboardTaskStatus.all;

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

  Future<void> _signOut() async {
    await context.read<AuthProvider>().logout();
    if (!mounted) return;
    // AuthGate may also redirect; SessionNavigator dedupes to a single Login.
    await SessionNavigator.goToLogin(context);
  }

  void _toast(String message) {
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(SnackBar(content: Text(message)));
  }

  bool _isNavId(UserRole? role, AppLocalizations l10n, String id, int index) {
    return NavDestinations.indexOf(role, l10n, id) == index;
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final auth = context.watch<AuthProvider>();
    final workspace = context.watch<WorkspaceProvider>();
    final user = auth.user;
    final size = MediaQuery.sizeOf(context);
    final topInset = MediaQuery.paddingOf(context).top;
    final theme = Theme.of(context);

    if (user == null) {
      return Scaffold(
        body: SafeArea(
          child: Padding(
            padding: const EdgeInsets.all(24),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Text(
                  l10n.noActiveSession,
                  style: theme.textTheme.titleLarge,
                ),
                const SizedBox(height: 8),
                Text(
                  l10n.signInToLoadAccount,
                  style: theme.textTheme.bodyLarge,
                ),
                const SizedBox(height: 24),
                PrimaryButton(
                  label: l10n.signInAction,
                  onPressed: () {
                    unawaited(SessionNavigator.goToLogin(context));
                  },
                ),
              ],
            ),
          ),
        ),
      );
    }

    final tasks = SampleDashboardData.tasks(l10n);
    final filtered = _taskFilter == DashboardTaskStatus.all
        ? tasks
        : tasks.where((task) => task.status == _taskFilter).toList();
    return AnnotatedRegion<SystemUiOverlayStyle>(
      value: AppColors.isDark(context)
          ? SystemUiOverlayStyle.light
          : SystemUiOverlayStyle.dark,
      child: Scaffold(
        backgroundColor: AppColors.canvas(context),
        body: CodexAmbientBackground(
          child: CodexShellBody(
            child: Column(
              children: [
                if (auth.isDemoSession)
                  Material(
                    color: AppColors.brand,
                    child: SafeArea(
                      bottom: false,
                      child: Padding(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 16,
                          vertical: 8,
                        ),
                        child: Row(
                          children: [
                            const Icon(
                              Icons.science_outlined,
                              color: Colors.white,
                              size: 16,
                            ),
                            const SizedBox(width: 8),
                            Expanded(
                              child: Text(
                                l10n.demoSessionBanner,
                                style: const TextStyle(
                                  color: Colors.white,
                                  fontSize: 12,
                                  fontWeight: FontWeight.w700,
                                ),
                              ),
                            ),
                          ],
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

                  if (_isNavId(user.role, l10n, 'settings', _tabIndex)) {
                    return const SettingsScreen(showAppBar: false);
                  }
                  if (_isNavId(user.role, l10n, 'reports', _tabIndex)) {
                    return _ReportsShortcutPane(
                      onOpen: () {
                        unawaited(
                          Navigator.of(context).pushNamed(AppRoutes.dailyReports),
                        );
                      },
                    );
                  }
                  if (_isNavId(user.role, l10n, 'calendar', _tabIndex)) {
                    return const CalendarScreen(showBack: false);
                  }
                  if (_tabIndex != 0) {
                    return _ComingSoonPane(message: l10n.comingSoonTab);
                  }

                  if (settled || !widget.animateFromLogin) {
                    return _DashboardBody(
                      controller: _scrollController,
                      ads: SampleDashboardData.ads(l10n),
                      tasks: filtered,
                      allTasks: tasks,
                      filter: _taskFilter,
                      onFilterChanged: (value) {
                        setState(() => _taskFilter = value);
                      },
                      onSeeAll: () => _toast(l10n.viewAll),
                      onTaskTap: () => _toast(l10n.detailsAction),
                      header: _NavyHeaderShell(
                        curveSize: 36,
                        child: _StitchHeader(
                          user: user,
                          topInset: topInset,
                          selectedPill: _headerPill,
                          unread: workspace.unreadNotifications,
                          onPillChanged: (value) {
                            setState(() => _headerPill = value);
                          },
                          onSearch: () => _toast(l10n.searchTooltip),
                          onNotifications: () {
                            unawaited(
                              Navigator.of(context)
                                  .pushNamed(AppRoutes.notifications),
                            );
                          },
                          onSignOut: () => unawaited(_signOut()),
                          compact: false,
                        ),
                      ),
                    );
                  }

                  final headerHeight = size.height -
                      ((size.height - (_headerRestHeight + topInset)) * settle);

                  return Stack(
                    children: [
                      Positioned(
                        top: 0,
                        left: 0,
                        right: 0,
                        height: headerHeight,
                        child: _NavyHeaderShell(
                          curveSize: 46 * settle,
                          child: Opacity(
                            opacity: (0.4 + settle * 0.6).clamp(0.0, 1.0),
                            child: _StitchHeader(
                              user: user,
                              topInset: topInset,
                              selectedPill: _headerPill,
                              unread: workspace.unreadNotifications,
                              onPillChanged: (value) {
                                setState(() => _headerPill = value);
                              },
                              onSearch: () => _toast(l10n.searchTooltip),
                              onNotifications: () {
                                unawaited(
                                  Navigator.of(context)
                                      .pushNamed(AppRoutes.notifications),
                                );
                              },
                              onSignOut: () => unawaited(_signOut()),
                              compact: settle < 0.55,
                            ),
                          ),
                        ),
                      ),
                      Positioned(
                        top: headerHeight - (18 * settle),
                        left: 0,
                        right: 0,
                        bottom: 0,
                        child: Opacity(
                          opacity: settle.clamp(0.0, 1.0),
                          child: _DashboardBody(
                            controller: _scrollController,
                            ads: SampleDashboardData.ads(l10n),
                            tasks: filtered,
                            allTasks: tasks,
                            filter: _taskFilter,
                            onFilterChanged: (value) {
                              setState(() => _taskFilter = value);
                            },
                            onSeeAll: () => _toast(l10n.viewAll),
                            onTaskTap: () => _toast(l10n.detailsAction),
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
}

class _NavyHeaderShell extends StatelessWidget {
  const _NavyHeaderShell({required this.curveSize, required this.child});

  final double curveSize;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    // Clean white/dark header shell — no navy waves or heavy gradients.
    return DecoratedBox(
      decoration: BoxDecoration(
        color: Colors.transparent,
        border: Border(
          bottom: BorderSide(color: AppColors.borderOf(context)),
        ),
      ),
      child: child,
    );
  }
}

class _ReportsShortcutPane extends StatelessWidget {
  const _ReportsShortcutPane({required this.onOpen});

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

class _StitchHeader extends StatelessWidget {
  const _StitchHeader({
    required this.user,
    required this.topInset,
    required this.selectedPill,
    required this.onPillChanged,
    required this.onSearch,
    required this.onNotifications,
    required this.onSignOut,
    required this.compact,
    this.unread = 0,
  });

  final UserModel user;
  final double topInset;
  final int selectedPill;
  final ValueChanged<int> onPillChanged;
  final VoidCallback onSearch;
  final VoidCallback onNotifications;
  final VoidCallback onSignOut;
  final bool compact;
  final int unread;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final firstName = user.name.trim().split(RegExp(r'\s+')).first;
    final role = user.roleDisplayLabel(fallback: l10n.dashboardRoleFallback);
    final myTasksCount = SampleDashboardData.tasks(l10n)
        .where((task) => task.status != DashboardTaskStatus.done)
        .length;

    final primary = AppColors.textPrimaryOf(context);
    final secondary = AppColors.textSecondaryOf(context);

    return Padding(
      padding: EdgeInsets.fromLTRB(18, topInset + 6, 18, 22),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            children: [
              const CodexLogo(height: 22),
              const Spacer(),
              _RoundIconButton(
                icon: Icons.search_rounded,
                tooltip: l10n.searchTooltip,
                onPressed: onSearch,
              ),
              const SizedBox(width: 8),
              _RoundIconButton(
                icon: Icons.notifications_none_rounded,
                tooltip: l10n.notificationsTooltip,
                onPressed: onNotifications,
                badge: unread > 0 ? unread : null,
              ),
              const SizedBox(width: 4),
              IconButton(
                tooltip: l10n.signOut,
                onPressed: onSignOut,
                icon: Icon(Icons.logout_rounded, color: secondary),
              ),
            ],
          ),
          const SizedBox(height: 14),
          Row(
            children: [
              _ProfileBadge(user: user),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Flexible(
                          child: Text(
                            l10n.dashboardGreeting(firstName),
                            style: TextStyle(
                              color: secondary,
                              fontSize: 12,
                              fontWeight: FontWeight.w500,
                            ),
                          ),
                        ),
                        const SizedBox(width: 4),
                        const Text('👋', style: TextStyle(fontSize: 13)),
                      ],
                    ),
                    const SizedBox(height: 2),
                    Text(
                      user.name,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: TextStyle(
                        color: primary,
                        fontSize: 18,
                        fontWeight: FontWeight.w800,
                      ),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      role,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(
                        color: AppColors.brand,
                        fontSize: 11,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                  ],
                ),
              ),
              if (!compact)
                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 10,
                    vertical: 8,
                  ),
                  decoration: BoxDecoration(
                    color: AppColors.brandWash(context),
                    borderRadius: const BorderRadius.all(Radius.circular(14)),
                    border: Border.all(color: AppColors.borderOf(context)),
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        l10n.weeklyAchievement,
                        style: TextStyle(color: secondary, fontSize: 10),
                      ),
                      Text(
                        '${SampleDashboardData.weeklyAchievement}%',
                        style: const TextStyle(
                          color: AppColors.brand,
                          fontSize: 14,
                          fontWeight: FontWeight.w800,
                        ),
                      ),
                    ],
                  ),
                ),
            ],
          ),
          if (!compact) ...[
            const SizedBox(height: 16),
            Container(
              padding: const EdgeInsets.all(5),
              decoration: BoxDecoration(
                color: AppColors.mutedFill(context),
                borderRadius: const BorderRadius.all(Radius.circular(18)),
                border: Border.all(color: AppColors.borderOf(context)),
              ),
              child: Row(
                children: [
                  _HeaderPill(
                    label: '${l10n.myTasksTab} ($myTasksCount)',
                    selected: selectedPill == 0,
                    onTap: () => onPillChanged(0),
                  ),
                  _HeaderPill(
                    label: l10n.teamTab,
                    selected: selectedPill == 1,
                    onTap: () => onPillChanged(1),
                  ),
                  _HeaderPill(
                    label: l10n.projectsTab,
                    selected: selectedPill == 2,
                    onTap: () => onPillChanged(2),
                  ),
                ],
              ),
            ),
          ],
        ],
      ),
    );
  }
}

class _HeaderPill extends StatelessWidget {
  const _HeaderPill({
    required this.label,
    required this.selected,
    required this.onTap,
  });

  final String label;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Expanded(
      child: InkWell(
        onTap: onTap,
        borderRadius: const BorderRadius.all(Radius.circular(14)),
        child: Ink(
          padding: const EdgeInsets.symmetric(vertical: 10),
          decoration: BoxDecoration(
            color: selected ? AppColors.brand : Colors.transparent,
            borderRadius: const BorderRadius.all(Radius.circular(14)),
            boxShadow: selected
                ? [
                    BoxShadow(
                      color: AppColors.brand.withValues(alpha: 0.2),
                      blurRadius: 8,
                      offset: const Offset(0, 3),
                    ),
                  ]
                : null,
          ),
          child: Text(
            label,
            textAlign: TextAlign.center,
            style: TextStyle(
              color: selected
                  ? Colors.white
                  : AppColors.textSecondaryOf(context),
              fontSize: 12,
              fontWeight: selected ? FontWeight.w800 : FontWeight.w600,
            ),
          ),
        ),
      ),
    );
  }
}

class _RoundIconButton extends StatelessWidget {
  const _RoundIconButton({
    required this.icon,
    required this.tooltip,
    required this.onPressed,
    this.badge,
  });

  final IconData icon;
  final String tooltip;
  final VoidCallback onPressed;
  final int? badge;

  @override
  Widget build(BuildContext context) {
    return Tooltip(
      message: tooltip,
      child: Stack(
        clipBehavior: Clip.none,
        children: [
          Material(
            color: Colors.transparent,
            child: InkWell(
              onTap: onPressed,
              borderRadius: const BorderRadius.all(Radius.circular(999)),
              child: Ink(
                width: 36,
                height: 36,
                decoration: BoxDecoration(
                  color: AppColors.mutedFill(context),
                  shape: BoxShape.circle,
                  border: Border.all(color: AppColors.borderOf(context)),
                ),
                child: Icon(
                  icon,
                  size: 16,
                  color: AppColors.textSecondaryOf(context),
                ),
              ),
            ),
          ),
          if (badge != null && badge! > 0)
            Positioned(
              top: -2,
              right: -2,
              child: Container(
                width: 16,
                height: 16,
                alignment: Alignment.center,
                decoration: const BoxDecoration(
                  color: AppColors.brand,
                  shape: BoxShape.circle,
                ),
                child: Text(
                  '$badge',
                  style: const TextStyle(
                    color: Colors.white,
                    fontSize: 9,
                    fontWeight: FontWeight.w800,
                  ),
                ),
              ),
            ),
        ],
      ),
    );
  }
}

class _ProfileBadge extends StatelessWidget {
  const _ProfileBadge({required this.user});

  final UserModel user;

  @override
  Widget build(BuildContext context) {
    return Stack(
      clipBehavior: Clip.none,
      children: [
        Container(
          padding: const EdgeInsets.all(2),
          decoration: const BoxDecoration(
            borderRadius: BorderRadius.all(Radius.circular(16)),
            gradient: LinearGradient(
              begin: Alignment.bottomLeft,
              end: Alignment.topRight,
              colors: [AppColors.brand, Color(0xFFF472B6)],
            ),
          ),
          child: UserAvatar(
            user: user,
            radius: 24,
            backgroundColor: const Color(0xFF1E293B),
            foregroundColor: const Color(0xFFFBCFE8),
            borderRadius: const BorderRadius.all(Radius.circular(14)),
          ),
        ),
        Positioned(
          bottom: -2,
          left: -2,
          child: Container(
            width: 14,
            height: 14,
            decoration: BoxDecoration(
              color: AppColors.success,
              shape: BoxShape.circle,
              border: Border.all(color: AppColors.signInNavy, width: 2),
            ),
          ),
        ),
      ],
    );
  }
}

class _DashboardBody extends StatelessWidget {
  const _DashboardBody({
    required this.ads,
    required this.tasks,
    required this.allTasks,
    required this.filter,
    required this.onFilterChanged,
    required this.onSeeAll,
    required this.onTaskTap,
    this.controller,
    this.header,
  });

  final ScrollController? controller;
  final Widget? header;
  final List<AdBannerModel> ads;
  final List<DashboardTaskModel> tasks;
  final List<DashboardTaskModel> allTasks;
  final DashboardTaskStatus filter;
  final ValueChanged<DashboardTaskStatus> onFilterChanged;
  final VoidCallback onSeeAll;
  final VoidCallback onTaskTap;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final isRtl = Directionality.of(context) == TextDirection.rtl;
    final theme = Theme.of(context);

    return ListView(
      controller: controller,
      padding: EdgeInsets.fromLTRB(18, header == null ? 10 : 0, 18, 16),
      children: [
        if (header != null) ...[
          header!,
          Transform.translate(
            offset: const Offset(0, -14),
            child: AdBoard(ads: ads),
          ),
        ] else
          AdBoard(ads: ads),
        const SizedBox(height: 8),
        Row(
          children: [
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    l10n.currentTasksTitle,
                    style: theme.textTheme.titleMedium?.copyWith(
                      fontWeight: FontWeight.w800,
                    ),
                  ),
                  const SizedBox(height: 2),
                  Text(
                    l10n.currentTasksSubtitle,
                    style: theme.textTheme.bodySmall,
                  ),
                ],
              ),
            ),
            TextButton(
              onPressed: onSeeAll,
              style: TextButton.styleFrom(
                foregroundColor: AppColors.brand,
                padding: EdgeInsets.zero,
                minimumSize: Size.zero,
                tapTargetSize: MaterialTapTargetSize.shrinkWrap,
              ),
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Text(
                    l10n.viewAll,
                    style: const TextStyle(
                      fontSize: 12,
                      fontWeight: FontWeight.w800,
                    ),
                  ),
                  Icon(
                    isRtl
                        ? Icons.chevron_left_rounded
                        : Icons.chevron_right_rounded,
                    size: 16,
                  ),
                ],
              ),
            ),
          ],
        ),
        const SizedBox(height: 12),
        SingleChildScrollView(
          scrollDirection: Axis.horizontal,
          child: Row(
            children: [
              _FilterChip(
                label: l10n.filterAll,
                count: allTasks.length,
                selected: filter == DashboardTaskStatus.all,
                onTap: () => onFilterChanged(DashboardTaskStatus.all),
              ),
              _FilterChip(
                label: l10n.filterInProgress,
                count: allTasks
                    .where((task) => task.status == DashboardTaskStatus.inProgress)
                    .length,
                selected: filter == DashboardTaskStatus.inProgress,
                onTap: () => onFilterChanged(DashboardTaskStatus.inProgress),
              ),
              _FilterChip(
                label: l10n.filterReview,
                count: allTasks
                    .where((task) => task.status == DashboardTaskStatus.review)
                    .length,
                selected: filter == DashboardTaskStatus.review,
                onTap: () => onFilterChanged(DashboardTaskStatus.review),
              ),
              _FilterChip(
                label: l10n.filterDone,
                count: allTasks
                    .where((task) => task.status == DashboardTaskStatus.done)
                    .length,
                selected: filter == DashboardTaskStatus.done,
                onTap: () => onFilterChanged(DashboardTaskStatus.done),
              ),
            ],
          ),
        ),
        const SizedBox(height: 14),
        for (final task in tasks) ...[
          TaskListTile(task: task, onTap: onTaskTap),
          const SizedBox(height: 12),
        ],
      ],
    );
  }
}

class _FilterChip extends StatelessWidget {
  const _FilterChip({
    required this.label,
    required this.count,
    required this.selected,
    required this.onTap,
  });

  final String label;
  final int count;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsetsDirectional.only(end: 8),
      child: InkWell(
        onTap: onTap,
        borderRadius: const BorderRadius.all(Radius.circular(999)),
        child: Ink(
          padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
          decoration: BoxDecoration(
            color: selected ? AppColors.signInNavy : AppColors.card(context),
            borderRadius: const BorderRadius.all(Radius.circular(999)),
            border: Border.all(
              color: selected
                  ? AppColors.signInNavy
                  : AppColors.borderOf(context),
            ),
          ),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(
                label,
                style: TextStyle(
                  color: selected
                      ? Colors.white
                      : AppColors.textSecondaryOf(context),
                  fontSize: 12,
                  fontWeight: FontWeight.w700,
                ),
              ),
              const SizedBox(width: 6),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 1),
                decoration: BoxDecoration(
                  color: selected
                      ? Colors.white.withValues(alpha: 0.18)
                      : (AppColors.isDark(context)
                          ? AppColors.darkBorder
                          : const Color(0xFFF1F5F9)),
                  borderRadius: const BorderRadius.all(Radius.circular(999)),
                ),
                child: Text(
                  '$count',
                  style: TextStyle(
                    color: selected
                        ? Colors.white
                        : AppColors.textSecondaryOf(context),
                    fontSize: 10,
                    fontWeight: FontWeight.w700,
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

class _ComingSoonPane extends StatelessWidget {
  const _ComingSoonPane({required this.message});

  final String message;

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(32),
        child: Text(
          message,
          textAlign: TextAlign.center,
          style: Theme.of(context).textTheme.bodyLarge?.copyWith(
                fontWeight: FontWeight.w600,
              ),
        ),
      ),
    );
  }
}
