import 'dart:async';

import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:usermanager/core/auth/authorization.dart';
import 'package:usermanager/core/theme/app_colors.dart';
import 'package:usermanager/core/utils/dm_copy.dart';
import 'package:usermanager/core/utils/gm_copy.dart';
import 'package:usermanager/l10n/app_localizations.dart';
import 'package:usermanager/models/work_task.dart';
import 'package:usermanager/providers/auth_provider.dart';
import 'package:usermanager/providers/workspace_provider.dart';
import 'package:usermanager/widgets/codex_ambient_background.dart';
import 'package:usermanager/widgets/gm_send_note_sheet.dart';

/// GM read-only department directory with per-department stats + notes.
class DepartmentsOverviewScreen extends StatelessWidget {
  const DepartmentsOverviewScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final user = context.watch<AuthProvider>().user;
    final workspace = context.watch<WorkspaceProvider>();
    final tasks = workspace.tasks;

    if (!Authorization.canAccessCompanyWide(user)) {
      return Scaffold(
        appBar: AppBar(title: Text(l10n.departmentsOverviewTitle)),
        body: Center(child: Text(l10n.comingSoonTab)),
      );
    }

    return Scaffold(
      appBar: AppBar(
        title: Text(l10n.departmentsOverviewTitle),
        actions: [
          if (user != null)
            IconButton(
              tooltip: GmCopy.sendNoteToHead(context),
              onPressed: () => unawaited(
                showGmSendNoteSheet(context: context, from: user),
              ),
              icon: const Icon(Icons.mail_outline_rounded),
            ),
        ],
      ),
      body: CodexAmbientBackground(
        child: ListView.separated(
          padding: const EdgeInsets.all(16),
          itemCount: workspace.departments.length,
          separatorBuilder: (_, _) => const SizedBox(height: 10),
          itemBuilder: (context, index) {
            final dept = workspace.departments[index];
            final deptTasks =
                tasks.where((t) => t.departmentId == dept.id).toList();
            final stats = EmployeeTaskStats.fromTasks(deptTasks);
            final rate = (stats.completionRate * 100).round();
            final head = workspace.headForDepartment(dept.id);

            return Container(
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: AppColors.card(context),
                borderRadius: BorderRadius.circular(16),
                border: Border.all(color: AppColors.borderOf(context)),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      const Icon(
                        Icons.apartment_rounded,
                        color: AppColors.brand,
                      ),
                      const SizedBox(width: 10),
                      Expanded(
                        child: Text(
                          dept.name,
                          style: const TextStyle(
                            fontWeight: FontWeight.w800,
                            fontSize: 15,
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
                  if (head != null) ...[
                    const SizedBox(height: 6),
                    Text(
                      '${GmCopy.departmentHead(context)}: ${head.name}',
                      style: TextStyle(
                        fontSize: 12,
                        fontWeight: FontWeight.w600,
                        color: AppColors.textSecondaryOf(context),
                      ),
                    ),
                  ],
                  const SizedBox(height: 10),
                  Text(
                    '${l10n.statTotalTasksLabel}: ${stats.total} · '
                    '${DmCopy.awaitingReview(context)}: ${stats.underReview} · '
                    '${DmCopy.stuck(context)}: ${stats.blocked} · '
                    '${DmCopy.overdue(context)}: ${stats.overdue}',
                    style: TextStyle(
                      color: AppColors.textSecondaryOf(context),
                      fontSize: 12,
                    ),
                  ),
                  if (user != null) ...[
                    const SizedBox(height: 8),
                    Align(
                      alignment: AlignmentDirectional.centerEnd,
                      child: TextButton.icon(
                        onPressed: () => unawaited(
                          showGmSendNoteSheet(
                            context: context,
                            from: user,
                            initialDepartmentId: dept.id,
                          ),
                        ),
                        icon: const Icon(Icons.mail_outline_rounded, size: 18),
                        label: Text(GmCopy.sendNoteToHead(context)),
                        style: TextButton.styleFrom(
                          foregroundColor: AppColors.brand,
                        ),
                      ),
                    ),
                  ],
                ],
              ),
            );
          },
        ),
      ),
    );
  }
}
