import 'package:usermanager/l10n/app_localizations.dart';
import 'package:usermanager/models/announcement.dart';
import 'package:usermanager/models/work_task.dart';

class EmployeeCopy {
  const EmployeeCopy._();

  static String greeting(AppLocalizations l10n, DateTime now) {
    final hour = now.hour;
    if (hour < 12) return l10n.greetingMorning;
    if (hour < 17) return l10n.greetingAfternoon;
    return l10n.greetingEvening;
  }

  static String taskStatus(AppLocalizations l10n, WorkTaskStatus status) {
    return switch (status) {
      WorkTaskStatus.pendingAcceptance => l10n.taskStatusPendingAcceptance,
      WorkTaskStatus.accepted => l10n.taskStatusAccepted,
      WorkTaskStatus.rejected => l10n.taskStatusRejected,
      WorkTaskStatus.inProgress => l10n.taskStatusInProgress,
      WorkTaskStatus.blocked => l10n.taskStatusBlocked,
      WorkTaskStatus.underReview => l10n.taskStatusUnderReview,
      WorkTaskStatus.returned => l10n.taskStatusReturned,
      WorkTaskStatus.completed => l10n.taskStatusCompleted,
      WorkTaskStatus.overdue => l10n.taskStatusOverdue,
    };
  }

  static String taskPriority(AppLocalizations l10n, WorkTaskPriority priority) {
    return switch (priority) {
      WorkTaskPriority.high => l10n.priorityHigh,
      WorkTaskPriority.medium => l10n.priorityMedium,
      WorkTaskPriority.low => l10n.priorityLow,
    };
  }

  static String announcementPriority(
    AppLocalizations l10n,
    AnnouncementPriority priority,
  ) {
    return switch (priority) {
      AnnouncementPriority.normal => l10n.announcementPriorityNormal,
      AnnouncementPriority.high => l10n.announcementPriorityHigh,
      AnnouncementPriority.urgent => l10n.announcementPriorityUrgent,
    };
  }
}
