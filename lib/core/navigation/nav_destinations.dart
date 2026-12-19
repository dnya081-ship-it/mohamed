import 'package:flutter/material.dart';
import 'package:usermanager/core/auth/user_role.dart';
import 'package:usermanager/l10n/app_localizations.dart';

class NavDestination {
  const NavDestination({
    required this.id,
    required this.icon,
    required this.label,
  });

  final String id;
  final IconData icon;
  final String label;
}

/// Bottom-nav items filtered by role.
class NavDestinations {
  const NavDestinations._();

  static List<NavDestination> forRole(
    UserRole? role,
    AppLocalizations l10n,
  ) {
    final home = NavDestination(
      id: 'home',
      icon: Icons.home_rounded,
      label: l10n.navHome,
    );
    final tasks = NavDestination(
      id: 'tasks',
      icon: Icons.work_rounded,
      label: l10n.navTasks,
    );
    final calendar = NavDestination(
      id: 'calendar',
      icon: Icons.calendar_month_rounded,
      label: l10n.calendarOpenAction,
    );
    final departments = NavDestination(
      id: 'departments',
      icon: Icons.apartment_rounded,
      label: l10n.navDepartments,
    );
    final reports = NavDestination(
      id: 'reports',
      icon: Icons.insights_rounded,
      label: l10n.navReports,
    );
    final settings = NavDestination(
      id: 'settings',
      icon: Icons.tune_rounded,
      label: l10n.navSettings,
    );
    final employees = NavDestination(
      id: 'employees',
      icon: Icons.groups_rounded,
      label: l10n.navEmployees,
    );

    return switch (role) {
      UserRole.generalManager => [
        home,
        departments,
        reports,
        calendar,
      ],
      UserRole.departmentManager => [
        home,
        tasks,
        reports,
        employees,
      ],
      UserRole.employee => [home, tasks, calendar, settings],
      null => [home, tasks, calendar, settings],
    };
  }

  static int indexOf(UserRole? role, AppLocalizations l10n, String id) {
    final items = forRole(role, l10n);
    return items.indexWhere((e) => e.id == id);
  }
}
