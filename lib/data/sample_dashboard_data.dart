import 'package:flutter/material.dart';
import 'package:usermanager/l10n/app_localizations.dart';
import 'package:usermanager/models/ad_banner_model.dart';
import 'package:usermanager/models/dashboard_task_model.dart';

/// Local dashboard placeholders until Laravel endpoints are wired.
class SampleDashboardData {
  const SampleDashboardData._();

  static const weeklyAchievement = 94.8;
  static const notificationCount = 3;

  static List<AdBannerModel> ads(AppLocalizations l10n) => [
        AdBannerModel(
          id: 'ad-1',
          tag: l10n.companyAnnouncement,
          badge: l10n.urgentThursday,
          title: l10n.codexUpdateTitle,
          subtitle: l10n.codexUpdateBody,
        ),
        AdBannerModel(
          id: 'ad-2',
          tag: l10n.companyAnnouncement,
          badge: l10n.thisWeek,
          title: l10n.handbookTitle,
          subtitle: l10n.handbookBody,
        ),
        AdBannerModel(
          id: 'ad-3',
          tag: l10n.companyAnnouncement,
          badge: l10n.reminder,
          title: l10n.standupTitle,
          subtitle: l10n.standupBody,
        ),
      ];

  static List<DashboardTaskModel> tasks(AppLocalizations l10n) => [
        DashboardTaskModel(
          id: 'task-1',
          title: l10n.taskDesignScreensTitle,
          subtitle: l10n.taskDesignScreensSubtitle,
          timeLabel: l10n.taskDueToday,
          status: DashboardTaskStatus.inProgress,
          priority: DashboardTaskPriority.high,
          progress: 0.75,
          badgeCount: 3,
          assignees: const [
            DashboardTaskAssignee(initials: 'أح', color: Color(0xFFFDE68A)),
            DashboardTaskAssignee(initials: 'مع', color: Color(0xFFC7D2FE)),
            DashboardTaskAssignee(initials: 'S', color: Color(0xFFA7F3D0)),
          ],
        ),
        DashboardTaskModel(
          id: 'task-2',
          title: l10n.taskAttendanceTitle,
          subtitle: l10n.taskAttendanceSubtitle,
          timeLabel: l10n.taskDueTomorrow,
          status: DashboardTaskStatus.inProgress,
          priority: DashboardTaskPriority.medium,
          progress: 0.40,
          assignees: const [
            DashboardTaskAssignee(initials: 'رم', color: Color(0xFFE9D5FF)),
            DashboardTaskAssignee(initials: 'فق', color: Color(0xFF99F6E4)),
          ],
        ),
        DashboardTaskModel(
          id: 'task-3',
          title: l10n.taskAuthFlowTitle,
          subtitle: l10n.taskAuthFlowSubtitle,
          timeLabel: l10n.taskDueNov15,
          status: DashboardTaskStatus.review,
          priority: DashboardTaskPriority.medium,
          progress: 0.90,
          badgeCount: 2,
          assignees: const [
            DashboardTaskAssignee(initials: 'نخ', color: Color(0xFFFECDD3)),
            DashboardTaskAssignee(initials: 'عس', color: Color(0xFFBAE6FD)),
          ],
        ),
        DashboardTaskModel(
          id: 'task-4',
          title: l10n.taskOnboardingTitle,
          subtitle: l10n.taskOnboardingSubtitle,
          timeLabel: l10n.taskDueFriday,
          status: DashboardTaskStatus.done,
          priority: DashboardTaskPriority.low,
          progress: 1,
          assignees: const [
            DashboardTaskAssignee(initials: 'هد', color: Color(0xFFFBCFE8)),
          ],
        ),
      ];
}
