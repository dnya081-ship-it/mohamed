import 'dart:async';

import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:usermanager/core/auth/authorization.dart';
import 'package:usermanager/core/constants/app_routes.dart';
import 'package:usermanager/core/theme/app_colors.dart';
import 'package:usermanager/core/utils/dm_copy.dart';
import 'package:usermanager/core/utils/employee_copy.dart';
import 'package:usermanager/l10n/app_localizations.dart';
import 'package:usermanager/models/user_model.dart';
import 'package:usermanager/models/work_task.dart';
import 'package:usermanager/providers/auth_provider.dart';
import 'package:usermanager/providers/workspace_provider.dart';
import 'package:usermanager/widgets/codex_ambient_background.dart';
import 'package:usermanager/widgets/user_avatar.dart';

/// Department-manager view of one employee: profile fields + assigned tasks.
class DmEmployeeDetailScreen extends StatelessWidget {
  const DmEmployeeDetailScreen({super.key, required this.employeeId});

  final int employeeId;

  UserModel? _resolveEmployee(WorkspaceProvider workspace, int? deptId) {
    final fromStaff = deptId == null
        ? const <StaffPerformance>[]
        : workspace.staffPerformance(departmentId: deptId);
    for (final s in fromStaff) {
      if (s.employee.id == employeeId) return s.employee;
    }
    for (final e in workspace.employeesForDepartment(deptId ?? -1)) {
      if (e.id == employeeId) return e;
    }
    return null;
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final authUser = context.watch<AuthProvider>().user;
    final workspace = context.watch<WorkspaceProvider>();

    if (authUser == null || !Authorization.isDepartmentManager(authUser)) {
      return Scaffold(
        appBar: AppBar(title: Text(DmCopy.employeeFile(context))),
        body: Center(child: Text(l10n.signInAction)),
      );
    }

    final deptId = authUser.departmentId;
    final employee = _resolveEmployee(workspace, deptId);
    if (employee == null ||
        (deptId != null &&
            employee.departmentId != null &&
            employee.departmentId != deptId)) {
      return Scaffold(
        appBar: AppBar(title: Text(DmCopy.employeeFile(context))),
        body: Center(
          child: Text(
            DmCopy.emptyStaff(context),
            style: TextStyle(color: AppColors.textSecondaryOf(context)),
          ),
        ),
      );
    }

    final tasks = workspace.tasks
        .where((t) => t.assigneeId == employee.id)
        .toList()
      ..sort((a, b) => b.createdAt.compareTo(a.createdAt));
    final stats = EmployeeTaskStats.fromTasks(tasks);

    return Scaffold(
      appBar: AppBar(title: Text(DmCopy.employeeFile(context))),
      body: CodexAmbientBackground(
        child: ListView(
          padding: const EdgeInsets.fromLTRB(16, 12, 16, 28),
          children: [
            _ProfileHeader(employee: employee, stats: stats),
            const SizedBox(height: 16),
            _InfoCard(employee: employee),
            const SizedBox(height: 20),
            Text(
              DmCopy.assignedTasks(context),
              style: TextStyle(
                fontWeight: FontWeight.w800,
                fontSize: 15,
                color: AppColors.textPrimaryOf(context),
              ),
            ),
            const SizedBox(height: 10),
            if (tasks.isEmpty)
              Text(
                DmCopy.noAssignedTasks(context),
                style: TextStyle(color: AppColors.textSecondaryOf(context)),
              )
            else
              for (final task in tasks) ...[
                _TaskTile(
                  task: task,
                  onTap: () => unawaited(
                    Navigator.of(context, rootNavigator: true).pushNamed(
                      AppRoutes.taskDetail,
                      arguments: task.id,
                    ),
                  ),
                ),
                const SizedBox(height: 8),
              ],
          ],
        ),
      ),
    );
  }
}

class _ProfileHeader extends StatelessWidget {
  const _ProfileHeader({required this.employee, required this.stats});

  final UserModel employee;
  final EmployeeTaskStats stats;

  @override
  Widget build(BuildContext context) {
    final rate = (stats.completionRate * 100).round();
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: AppColors.card(context),
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: AppColors.borderOf(context)),
      ),
      child: Row(
        children: [
          UserAvatar(user: employee, radius: 32),
          const SizedBox(width: 14),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  employee.name,
                  style: TextStyle(
                    fontWeight: FontWeight.w800,
                    fontSize: 18,
                    color: AppColors.textPrimaryOf(context),
                  ),
                ),
                const SizedBox(height: 2),
                Text(
                  employee.jobTitle ??
                      employee.departmentName ??
                      AppLocalizations.of(context).roleEmployee,
                  style: TextStyle(
                    fontWeight: FontWeight.w600,
                    color: AppColors.textSecondaryOf(context),
                  ),
                ),
                const SizedBox(height: 8),
                Wrap(
                  spacing: 6,
                  runSpacing: 6,
                  children: [
                    _Chip(label: '${stats.total}', hint: DmCopy.assigned(context)),
                    _Chip(
                      label: '${stats.completed}',
                      hint: DmCopy.done(context),
                      color: AppColors.success,
                    ),
                    _Chip(
                      label: '$rate%',
                      hint: DmCopy.completionRate(context),
                      color: AppColors.brand,
                    ),
                  ],
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _Chip extends StatelessWidget {
  const _Chip({
    required this.label,
    required this.hint,
    this.color,
  });

  final String label;
  final String hint;
  final Color? color;

  @override
  Widget build(BuildContext context) {
    final c = color ?? AppColors.textSecondaryOf(context);
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
      decoration: BoxDecoration(
        color: c.withValues(alpha: 0.12),
        borderRadius: BorderRadius.circular(999),
      ),
      child: Text(
        '$label · $hint',
        style: TextStyle(
          fontSize: 11,
          fontWeight: FontWeight.w800,
          color: c,
        ),
      ),
    );
  }
}

class _InfoCard extends StatelessWidget {
  const _InfoCard({required this.employee});

  final UserModel employee;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final rows = <(String, String)>[
      (l10n.profileFullName, employee.name),
      (l10n.emailLabel, employee.email),
      if (employee.phone != null && employee.phone!.trim().isNotEmpty)
        (l10n.phoneLabel, employee.phone!),
      if (employee.jobTitle != null)
        (l10n.profileJobTitle, employee.jobTitle!),
      if (employee.departmentName != null)
        (l10n.profileDepartment, employee.departmentName!),
    ];

    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: AppColors.card(context),
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: AppColors.borderOf(context)),
      ),
      child: Column(
        children: [
          for (var i = 0; i < rows.length; i++) ...[
            if (i > 0) const SizedBox(height: 12),
            Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                SizedBox(
                  width: 110,
                  child: Text(
                    rows[i].$1,
                    style: TextStyle(
                      fontSize: 12,
                      fontWeight: FontWeight.w700,
                      color: AppColors.textSecondaryOf(context),
                    ),
                  ),
                ),
                Expanded(
                  child: Text(
                    rows[i].$2,
                    style: TextStyle(
                      fontWeight: FontWeight.w700,
                      color: AppColors.textPrimaryOf(context),
                    ),
                  ),
                ),
              ],
            ),
          ],
        ],
      ),
    );
  }
}

class _TaskTile extends StatelessWidget {
  const _TaskTile({required this.task, required this.onTap});

  final WorkTask task;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return Material(
      color: AppColors.card(context),
      borderRadius: BorderRadius.circular(16),
      child: InkWell(
        borderRadius: BorderRadius.circular(16),
        onTap: onTap,
        child: Container(
          width: double.infinity,
          padding: const EdgeInsets.all(14),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(16),
            border: Border.all(color: AppColors.borderOf(context)),
          ),
          child: Row(
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      EmployeeCopy.taskStatus(l10n, task.status),
                      style: const TextStyle(
                        color: AppColors.brand,
                        fontSize: 11,
                        fontWeight: FontWeight.w800,
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      task.title,
                      style: TextStyle(
                        fontWeight: FontWeight.w800,
                        color: AppColors.textPrimaryOf(context),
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
    );
  }
}
