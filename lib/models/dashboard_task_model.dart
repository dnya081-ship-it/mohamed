import 'package:flutter/material.dart';
import 'package:usermanager/core/theme/app_colors.dart';

/// Legacy dashboard-card task shape used by [TaskListTile] / sample home data.
enum DashboardTaskStatus { all, inProgress, review, done }

enum DashboardTaskPriority { high, medium, low }

class DashboardTaskAssignee {
  const DashboardTaskAssignee({required this.initials, required this.color});

  final String initials;
  final Color color;
}

class DashboardTaskModel {
  const DashboardTaskModel({
    required this.id,
    required this.title,
    required this.subtitle,
    required this.timeLabel,
    required this.status,
    required this.priority,
    required this.progress,
    this.badgeCount = 0,
    this.assignees = const [],
  });

  final String id;
  final String title;
  final String subtitle;
  final String timeLabel;
  final DashboardTaskStatus status;
  final DashboardTaskPriority priority;
  final double progress;
  final int badgeCount;
  final List<DashboardTaskAssignee> assignees;

  Color get statusColor => switch (status) {
        DashboardTaskStatus.inProgress => AppColors.info,
        DashboardTaskStatus.review => AppColors.warning,
        DashboardTaskStatus.done => AppColors.success,
        DashboardTaskStatus.all => AppColors.brand,
      };
}
