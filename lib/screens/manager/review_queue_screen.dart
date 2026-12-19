import 'dart:async';

import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:usermanager/core/auth/authorization.dart';
import 'package:usermanager/core/constants/app_routes.dart';
import 'package:usermanager/core/theme/app_colors.dart';
import 'package:usermanager/core/utils/dm_copy.dart';
import 'package:usermanager/core/utils/employee_copy.dart';
import 'package:usermanager/l10n/app_localizations.dart';
import 'package:usermanager/models/work_task.dart';
import 'package:usermanager/providers/auth_provider.dart';
import 'package:usermanager/providers/workspace_provider.dart';
import 'package:usermanager/widgets/codex_ambient_background.dart';

class ReviewQueueScreen extends StatelessWidget {
  const ReviewQueueScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final user = context.watch<AuthProvider>().user;
    final workspace = context.watch<WorkspaceProvider>();

    if (!Authorization.isDepartmentManager(user) ||
        user?.departmentId == null) {
      return Scaffold(
        appBar: AppBar(title: Text(l10n.reviewQueueTitle)),
        body: Center(child: Text(l10n.comingSoonTab)),
      );
    }

    final items = workspace.underReview(departmentId: user!.departmentId);

    return Scaffold(
      appBar: AppBar(title: Text(l10n.reviewQueueTitle)),
      body: CodexAmbientBackground(
        child: workspace.isLoading
            ? const Center(child: CircularProgressIndicator())
            : items.isEmpty
                ? Center(
                    child: Padding(
                      padding: const EdgeInsets.all(24),
                      child: Text(
                        DmCopy.emptyActionQueue(context),
                        textAlign: TextAlign.center,
                        style: TextStyle(
                          color: AppColors.textSecondaryOf(context),
                          fontWeight: FontWeight.w600,
                          fontSize: 15,
                        ),
                      ),
                    ),
                  )
                : ListView.separated(
                    padding: const EdgeInsets.fromLTRB(16, 12, 16, 24),
                    itemCount: items.length,
                    separatorBuilder: (_, _) => const SizedBox(height: 10),
                    itemBuilder: (context, index) {
                      return _ReviewCard(task: items[index]);
                    },
                  ),
      ),
    );
  }
}

class _ReviewCard extends StatelessWidget {
  const _ReviewCard({required this.task});

  final WorkTask task;

  Future<void> _act(
    BuildContext context,
    WorkTaskStatus to, {
    String? reason,
  }) async {
    final user = context.read<AuthProvider>().user;
    if (user == null) return;
    await context.read<WorkspaceProvider>().transitionTask(
          actor: user,
          taskId: task.id,
          to: to,
          reason: reason,
        );
  }

  Future<void> _return(BuildContext context) async {
    final l10n = AppLocalizations.of(context);
    final controller = TextEditingController();
    final ok = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: Text(l10n.returnTask),
        content: TextField(
          controller: controller,
          decoration: InputDecoration(labelText: l10n.rejectReasonLabel),
          maxLines: 3,
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: Text(l10n.cancelAction),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(context, true),
            child: Text(l10n.saveAction),
          ),
        ],
      ),
    );
    if (ok != true || !context.mounted) return;
    if (controller.text.trim().isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(l10n.reasonRequired)),
      );
      return;
    }
    await _act(context, WorkTaskStatus.returned, reason: controller.text);
  }

  void _openDetail(BuildContext context) {
    unawaited(
      Navigator.of(context, rootNavigator: true).pushNamed(
        AppRoutes.taskDetail,
        arguments: task.id,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return Material(
      color: AppColors.card(context),
      borderRadius: BorderRadius.circular(16),
      child: InkWell(
        borderRadius: BorderRadius.circular(16),
        onTap: () => _openDetail(context),
        child: Container(
          width: double.infinity,
          padding: const EdgeInsets.all(14),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(16),
            border: Border.all(color: AppColors.borderOf(context)),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                EmployeeCopy.taskStatus(l10n, task.status).toUpperCase(),
                style: const TextStyle(
                  color: AppColors.brand,
                  fontSize: 10,
                  fontWeight: FontWeight.w800,
                  letterSpacing: 0.4,
                ),
              ),
              const SizedBox(height: 6),
              Text(
                task.title,
                style: TextStyle(
                  fontWeight: FontWeight.w800,
                  fontSize: 15,
                  color: AppColors.textPrimaryOf(context),
                ),
              ),
              const SizedBox(height: 4),
              Text(
                task.assigneeName,
                style: TextStyle(
                  color: AppColors.textSecondaryOf(context),
                  fontWeight: FontWeight.w600,
                ),
              ),
              if (task.completionNote != null &&
                  task.completionNote!.trim().isNotEmpty) ...[
                const SizedBox(height: 8),
                Text(
                  task.completionNote!,
                  maxLines: 3,
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(
                    fontSize: 13,
                    color: AppColors.textSecondaryOf(context),
                  ),
                ),
              ],
              const SizedBox(height: 12),
              Row(
                children: [
                  Expanded(
                    child: FilledButton(
                      onPressed: () => unawaited(
                        _act(context, WorkTaskStatus.completed),
                      ),
                      style: FilledButton.styleFrom(
                        backgroundColor: AppColors.brand,
                        foregroundColor: Colors.white,
                        minimumSize: const Size.fromHeight(44),
                        padding: const EdgeInsets.symmetric(horizontal: 12),
                      ),
                      child: Text(l10n.approveTask),
                    ),
                  ),
                  const SizedBox(width: 8),
                  Expanded(
                    child: OutlinedButton(
                      onPressed: () => unawaited(_return(context)),
                      style: OutlinedButton.styleFrom(
                        minimumSize: const Size.fromHeight(44),
                        foregroundColor: AppColors.textPrimaryOf(context),
                        side: BorderSide(color: AppColors.borderOf(context)),
                        padding: const EdgeInsets.symmetric(horizontal: 12),
                      ),
                      child: Text(l10n.returnTask),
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
