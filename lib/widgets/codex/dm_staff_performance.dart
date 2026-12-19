import 'package:flutter/material.dart';
import 'package:usermanager/core/theme/app_colors.dart';
import 'package:usermanager/core/utils/dm_copy.dart';
import 'package:usermanager/models/work_task.dart';
import 'package:usermanager/widgets/user_avatar.dart';

class DmStaffPerformanceList extends StatelessWidget {
  const DmStaffPerformanceList({
    super.key,
    required this.items,
    required this.onOpenEmployee,
  });

  final List<StaffPerformance> items;
  final ValueChanged<StaffPerformance> onOpenEmployee;

  @override
  Widget build(BuildContext context) {
    if (items.isEmpty) {
      return Text(
        DmCopy.emptyStaff(context),
        style: TextStyle(color: AppColors.textSecondaryOf(context)),
      );
    }

    return Column(
      children: [
        for (final item in items) ...[
          _StaffCard(item: item, onTap: () => onOpenEmployee(item)),
          const SizedBox(height: 10),
        ],
      ],
    );
  }
}

class _StaffCard extends StatelessWidget {
  const _StaffCard({required this.item, required this.onTap});

  final StaffPerformance item;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final e = item.employee;
    final s = item.stats;
    final rate = (s.completionRate * 100).round();

    return Material(
      color: AppColors.card(context),
      borderRadius: BorderRadius.circular(18),
      child: InkWell(
        borderRadius: BorderRadius.circular(18),
        onTap: onTap,
        child: Container(
          padding: const EdgeInsets.all(14),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(18),
            border: Border.all(color: AppColors.borderOf(context)),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  UserAvatar(user: e, radius: 21),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          e.name,
                          style: TextStyle(
                            fontWeight: FontWeight.w800,
                            color: AppColors.textPrimaryOf(context),
                          ),
                        ),
                        Text(
                          e.jobTitle ?? e.email,
                          style: TextStyle(
                            fontSize: 12,
                            color: AppColors.textSecondaryOf(context),
                          ),
                        ),
                      ],
                    ),
                  ),
                  Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 10,
                      vertical: 6,
                    ),
                    decoration: BoxDecoration(
                      color: AppColors.brand.withValues(alpha: 0.12),
                      borderRadius: BorderRadius.circular(999),
                    ),
                    child: Text(
                      '$rate%',
                      style: const TextStyle(
                        color: AppColors.brand,
                        fontWeight: FontWeight.w800,
                        fontSize: 12,
                      ),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 12),
              Wrap(
                spacing: 8,
                runSpacing: 6,
                children: [
                  _Pill(label: DmCopy.assigned(context), value: '${s.total}'),
                  _Pill(label: DmCopy.done(context), value: '${s.completed}'),
                  _Pill(label: DmCopy.stuck(context), value: '${s.blocked}'),
                  _Pill(label: DmCopy.overdue(context), value: '${s.overdue}'),
                  _Pill(
                    label: DmCopy.awaitingReview(context),
                    value: '${s.underReview}',
                  ),
                ],
              ),
              const SizedBox(height: 8),
              Align(
                alignment: AlignmentDirectional.centerEnd,
                child: Text(
                  DmCopy.seeEmployee(context),
                  style: const TextStyle(
                    color: AppColors.brand,
                    fontWeight: FontWeight.w700,
                    fontSize: 12,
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

class _Pill extends StatelessWidget {
  const _Pill({required this.label, required this.value});

  final String label;
  final String value;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
      decoration: BoxDecoration(
        color: AppColors.canvas(context),
        borderRadius: BorderRadius.circular(999),
        border: Border.all(color: AppColors.borderOf(context)),
      ),
      child: Text(
        '$label · $value',
        style: TextStyle(
          fontSize: 11,
          fontWeight: FontWeight.w600,
          color: AppColors.textSecondaryOf(context),
        ),
      ),
    );
  }
}
