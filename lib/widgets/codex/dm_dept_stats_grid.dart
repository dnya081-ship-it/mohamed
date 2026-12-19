import 'package:flutter/material.dart';
import 'package:usermanager/core/theme/app_colors.dart';
import 'package:usermanager/core/utils/dm_copy.dart';
import 'package:usermanager/models/work_task.dart';
import 'package:usermanager/widgets/codex/codex_quick_stats.dart';

/// Department manager stats — reuses employee quick-stats card + metric chips.
class DmDeptStatsGrid extends StatelessWidget {
  const DmDeptStatsGrid({super.key, required this.stats});

  final EmployeeTaskStats stats;

  @override
  Widget build(BuildContext context) {
    final chips = [
      (DmCopy.neu(context), stats.neu, AppColors.info),
      (DmCopy.awaitingReview(context), stats.underReview, AppColors.brand),
      (DmCopy.approved(context), stats.completed, AppColors.success),
      (DmCopy.stuck(context), stats.blocked, AppColors.warning),
      (DmCopy.overdue(context), stats.overdue, AppColors.error),
      (DmCopy.rejected(context), stats.rejected, const Color(0xFF7C3AED)),
      (DmCopy.returned(context), stats.returned, AppColors.textSecondaryOf(context)),
      (
        DmCopy.assigned(context),
        stats.inProgress,
        AppColors.brandDark,
      ),
    ];

    return Column(
      children: [
        CodexQuickStats(stats: stats),
        const SizedBox(height: 12),
        LayoutBuilder(
          builder: (context, constraints) {
            final wide = constraints.maxWidth > 420;
            return Wrap(
              spacing: 8,
              runSpacing: 8,
              children: [
                for (final c in chips)
                  SizedBox(
                    width: wide
                        ? (constraints.maxWidth - 24) / 4
                        : (constraints.maxWidth - 8) / 2,
                    child: _MetricChip(
                      label: c.$1,
                      value: '${c.$2}',
                      color: c.$3,
                    ),
                  ),
              ],
            );
          },
        ),
      ],
    );
  }
}

class _MetricChip extends StatelessWidget {
  const _MetricChip({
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
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 12),
      decoration: BoxDecoration(
        color: AppColors.card(context),
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: AppColors.borderOf(context)),
      ),
      child: Row(
        children: [
          Container(
            width: 8,
            height: 8,
            decoration: BoxDecoration(color: color, shape: BoxShape.circle),
          ),
          const SizedBox(width: 8),
          Expanded(
            child: Text(
              label,
              maxLines: 2,
              overflow: TextOverflow.ellipsis,
              style: TextStyle(
                fontSize: 11,
                fontWeight: FontWeight.w600,
                color: AppColors.textSecondaryOf(context),
              ),
            ),
          ),
          Text(
            value,
            style: TextStyle(
              fontSize: 14,
              fontWeight: FontWeight.w800,
              color: AppColors.textPrimaryOf(context),
            ),
          ),
        ],
      ),
    );
  }
}
