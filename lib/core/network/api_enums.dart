import 'package:usermanager/models/announcement.dart';
import 'package:usermanager/models/app_notification.dart';
import 'package:usermanager/models/assistance_request.dart';
import 'package:usermanager/models/calendar_event.dart';
import 'package:usermanager/models/daily_report.dart';
import 'package:usermanager/models/work_task.dart';

/// Snake_case API codecs shared by Api* repositories and model fromJson.
class ApiEnums {
  const ApiEnums._();

  static String workTaskStatus(WorkTaskStatus value) => switch (value) {
        WorkTaskStatus.pendingAcceptance => 'pending_acceptance',
        WorkTaskStatus.accepted => 'accepted',
        WorkTaskStatus.rejected => 'rejected',
        WorkTaskStatus.inProgress => 'in_progress',
        WorkTaskStatus.blocked => 'blocked',
        WorkTaskStatus.underReview => 'under_review',
        WorkTaskStatus.returned => 'returned',
        WorkTaskStatus.completed => 'completed',
        WorkTaskStatus.overdue => 'overdue',
      };

  static WorkTaskStatus parseWorkTaskStatus(Object? raw) {
    final key = _norm(raw);
    return switch (key) {
      'pending_acceptance' || 'pendingacceptance' || 'pending' =>
        WorkTaskStatus.pendingAcceptance,
      'accepted' => WorkTaskStatus.accepted,
      'rejected' => WorkTaskStatus.rejected,
      'in_progress' || 'inprogress' => WorkTaskStatus.inProgress,
      'blocked' => WorkTaskStatus.blocked,
      'under_review' || 'underreview' => WorkTaskStatus.underReview,
      'returned' => WorkTaskStatus.returned,
      'completed' || 'done' => WorkTaskStatus.completed,
      'overdue' => WorkTaskStatus.overdue,
      _ => WorkTaskStatus.pendingAcceptance,
    };
  }

  static String workTaskPriority(WorkTaskPriority value) => value.name;

  static WorkTaskPriority parseWorkTaskPriority(Object? raw) {
    final key = _norm(raw);
    return switch (key) {
      'high' => WorkTaskPriority.high,
      'low' => WorkTaskPriority.low,
      _ => WorkTaskPriority.medium,
    };
  }

  static String announcementKind(AnnouncementKind value) => value.name;

  static AnnouncementKind parseAnnouncementKind(Object? raw) {
    return _norm(raw) == 'image' ? AnnouncementKind.image : AnnouncementKind.text;
  }

  static String announcementPriority(AnnouncementPriority value) => value.name;

  static AnnouncementPriority parseAnnouncementPriority(Object? raw) {
    final key = _norm(raw);
    return switch (key) {
      'high' => AnnouncementPriority.high,
      'urgent' => AnnouncementPriority.urgent,
      _ => AnnouncementPriority.normal,
    };
  }

  static String dailyReportStatus(DailyReportStatus value) => value.name;

  static DailyReportStatus parseDailyReportStatus(Object? raw) {
    return _norm(raw) == 'reviewed'
        ? DailyReportStatus.reviewed
        : DailyReportStatus.submitted;
  }

  static String notificationKind(AppNotificationKind value) => switch (value) {
        AppNotificationKind.taskAssigned => 'task_assigned',
        AppNotificationKind.taskStatusChanged => 'task_status_changed',
        AppNotificationKind.announcement => 'announcement',
        AppNotificationKind.assistance => 'assistance',
        AppNotificationKind.dailyReport => 'daily_report',
        AppNotificationKind.general => 'general',
      };

  static AppNotificationKind parseNotificationKind(Object? raw) {
    final key = _norm(raw);
    return switch (key) {
      'task_assigned' || 'taskassigned' => AppNotificationKind.taskAssigned,
      'task_status_changed' || 'taskstatuschanged' =>
        AppNotificationKind.taskStatusChanged,
      'announcement' => AppNotificationKind.announcement,
      'assistance' => AppNotificationKind.assistance,
      'daily_report' || 'dailyreport' => AppNotificationKind.dailyReport,
      _ => AppNotificationKind.general,
    };
  }

  static String assistanceStatus(AssistanceRequestStatus value) =>
      switch (value) {
        AssistanceRequestStatus.pendingManager => 'pending_manager',
        AssistanceRequestStatus.pendingReceivingManager =>
          'pending_receiving_manager',
        AssistanceRequestStatus.approved => 'approved',
        AssistanceRequestStatus.rejected => 'rejected',
        AssistanceRequestStatus.pendingHelper => 'pending_helper',
        AssistanceRequestStatus.helperAccepted => 'helper_accepted',
        AssistanceRequestStatus.helperRejected => 'helper_rejected',
        AssistanceRequestStatus.closed => 'closed',
      };

  static AssistanceRequestStatus parseAssistanceStatus(Object? raw) {
    final key = _norm(raw);
    return switch (key) {
      'pending_manager' || 'pendingmanager' =>
        AssistanceRequestStatus.pendingManager,
      'pending_receiving_manager' || 'pendingreceivingmanager' =>
        AssistanceRequestStatus.pendingReceivingManager,
      'approved' => AssistanceRequestStatus.approved,
      'rejected' => AssistanceRequestStatus.rejected,
      'pending_helper' || 'pendinghelper' =>
        AssistanceRequestStatus.pendingHelper,
      'helper_accepted' || 'helperaccepted' =>
        AssistanceRequestStatus.helperAccepted,
      'helper_rejected' || 'helperrejected' =>
        AssistanceRequestStatus.helperRejected,
      'closed' => AssistanceRequestStatus.closed,
      _ => AssistanceRequestStatus.pendingManager,
    };
  }

  static String calendarKind(CalendarEventKind value) => value.name;

  static CalendarEventKind parseCalendarKind(Object? raw) {
    final key = _norm(raw);
    return switch (key) {
      'meeting' => CalendarEventKind.meeting,
      'appointment' => CalendarEventKind.appointment,
      _ => CalendarEventKind.task,
    };
  }

  static String calendarStatus(CalendarItemStatus value) => switch (value) {
        CalendarItemStatus.neu => 'neu',
        CalendarItemStatus.accepted => 'accepted',
        CalendarItemStatus.inProgress => 'in_progress',
        CalendarItemStatus.completed => 'completed',
        CalendarItemStatus.delayed => 'delayed',
        CalendarItemStatus.blocked => 'blocked',
        CalendarItemStatus.meeting => 'meeting',
      };

  static CalendarItemStatus parseCalendarStatus(Object? raw) {
    final key = _norm(raw);
    return switch (key) {
      'accepted' => CalendarItemStatus.accepted,
      'in_progress' || 'inprogress' => CalendarItemStatus.inProgress,
      'completed' => CalendarItemStatus.completed,
      'delayed' || 'overdue' => CalendarItemStatus.delayed,
      'blocked' => CalendarItemStatus.blocked,
      'meeting' => CalendarItemStatus.meeting,
      _ => CalendarItemStatus.neu,
    };
  }

  static String _norm(Object? raw) =>
      (raw?.toString() ?? '').trim().toLowerCase().replaceAll('-', '_');
}
