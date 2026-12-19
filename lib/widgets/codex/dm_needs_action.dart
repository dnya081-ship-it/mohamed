import 'package:flutter/material.dart';
import 'package:usermanager/core/theme/app_colors.dart';
import 'package:usermanager/core/utils/dm_copy.dart';
import 'package:usermanager/core/utils/employee_copy.dart';
import 'package:usermanager/l10n/app_localizations.dart';
import 'package:usermanager/models/work_task.dart';

class DmNeedsActionList extends StatelessWidget {
  const DmNeedsActionList({
    super.key,
    required this.tasks,
    required this.onOpen,
  });

  final List<WorkTask> tasks;
  final ValueChanged<WorkTask> onOpen;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    if (tasks.isEmpty) {
      return Text(
        DmCopy.emptyActionQueue(context),
        style: TextStyle(color: AppColors.textSecondaryOf(context)),
      );
    }

    return Column(
      children: [
        for (final task in tasks.take(8)) ...[
          Material(
            color: AppColors.card(context),
            borderRadius: BorderRadius.circular(16),
            child: InkWell(
              borderRadius: BorderRadius.circular(16),
              onTap: () => onOpen(task),
              child: Container(
                width: double.infinity,
                padding: const EdgeInsets.all(14),
                decoration: BoxDecoration(
                  borderRadius: BorderRadius.circular(16),
                  border: Border.all(color: AppColors.borderOf(context)),
                ),
                child: Row(
                  children: [
                    Container(
                      width: 10,
                      height: 10,
                      decoration: BoxDecoration(
                        color: _colorFor(task.status),
                        shape: BoxShape.circle,
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            task.title,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: TextStyle(
                              fontWeight: FontWeight.w800,
                              color: AppColors.textPrimaryOf(context),
                            ),
                          ),
                          const SizedBox(height: 2),
                          Text(
                            '${task.assigneeName} · ${EmployeeCopy.taskStatus(l10n, task.status)}',
                            style: TextStyle(
                              fontSize: 12,
                              color: AppColors.textSecondaryOf(context),
                            ),
                          ),
                          if (task.blockReason != null ||
                              task.rejectReason != null) ...[
                            const SizedBox(height: 4),
                            Text(
                              task.blockReason ?? task.rejectReason ?? '',
                              maxLines: 2,
                              overflow: TextOverflow.ellipsis,
                              style: TextStyle(
                                fontSize: 11,
                                color: AppColors.warning,
                              ),
                            ),
                          ],
                        ],
                      ),
                    ),
                    const Icon(Icons.chevron_right_rounded),
                  ],
                ),
              ),
            ),
          ),
          const SizedBox(height: 8),
        ],
      ],
    );
  }

  Color _colorFor(WorkTaskStatus status) {
    return switch (status) {
      WorkTaskStatus.underReview => AppColors.brand,
      WorkTaskStatus.blocked => AppColors.warning,
      WorkTaskStatus.overdue => AppColors.error,
      WorkTaskStatus.rejected => const Color(0xFF7C3AED),
      WorkTaskStatus.returned => AppColors.info,
      _ => AppColors.brandDark,
    };
  }
}
