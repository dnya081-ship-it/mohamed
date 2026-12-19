import 'package:usermanager/models/announcement.dart';
import 'package:usermanager/models/app_notification.dart';
import 'package:usermanager/models/daily_report.dart';
import 'package:usermanager/models/user_model.dart';
import 'package:usermanager/models/work_task.dart';
import 'package:usermanager/core/auth/user_role.dart';

/// Local-only seed data for workspace demos.
class DemoWorkspaceData {
  const DemoWorkspaceData._();

  static final _now = DateTime.now();

  static const departmentEmployees = <UserModel>[
    UserModel(
      id: 9003,
      name: 'Sarah Jenkins',
      email: 'demo.emp@codex.local',
      role: UserRole.employee,
      departmentId: 12,
      departmentName: 'Information Technology',
      jobTitle: 'Flutter Developer',
    ),
    UserModel(
      id: 9004,
      name: 'Nour Haddad',
      email: 'demo.emp2@codex.local',
      role: UserRole.employee,
      departmentId: 12,
      departmentName: 'Information Technology',
      jobTitle: 'QA Engineer',
    ),
    UserModel(
      id: 9005,
      name: 'Karim Said',
      email: 'demo.emp3@codex.local',
      role: UserRole.employee,
      departmentId: 12,
      departmentName: 'Information Technology',
      jobTitle: 'Backend Developer',
    ),
    UserModel(
      id: 9014,
      name: 'Maya Saleh',
      email: 'demo.emp.hr@codex.local',
      role: UserRole.employee,
      departmentId: 14,
      departmentName: 'Human Resources',
      jobTitle: 'HR Specialist',
    ),
    UserModel(
      id: 9019,
      name: 'Rami Qasim',
      email: 'demo.emp.fin@codex.local',
      role: UserRole.employee,
      departmentId: 18,
      departmentName: 'Finance',
      jobTitle: 'Accountant',
    ),
  ];

  static const departments = <({int id, String name})>[
    (id: 12, name: 'Information Technology'),
    (id: 14, name: 'Human Resources'),
    (id: 18, name: 'Finance'),
  ];

  /// Department heads (one DM per department) for GM notes / overview.
  static const departmentHeads = <UserModel>[
    UserModel(
      id: 9002,
      name: 'Omar Faris',
      email: 'demo.dm@codex.local',
      role: UserRole.departmentManager,
      departmentId: 12,
      departmentName: 'Information Technology',
      jobTitle: 'IT Department Manager',
    ),
    UserModel(
      id: 9012,
      name: 'Hana Mansour',
      email: 'demo.dm.hr@codex.local',
      role: UserRole.departmentManager,
      departmentId: 14,
      departmentName: 'Human Resources',
      jobTitle: 'HR Department Manager',
    ),
    UserModel(
      id: 9018,
      name: 'Yousef Nader',
      email: 'demo.dm.fin@codex.local',
      role: UserRole.departmentManager,
      departmentId: 18,
      departmentName: 'Finance',
      jobTitle: 'Finance Department Manager',
    ),
  ];

  static UserModel? headForDepartment(int departmentId) {
    for (final h in departmentHeads) {
      if (h.departmentId == departmentId) return h;
    }
    return null;
  }

  static List<WorkTask> seedTasks() {
    return [
      WorkTask(
        id: 'wt-1',
        title: 'Polish employee home transition',
        description:
            'Refine the navy cover settle animation and header stats layout.',
        assigneeId: 9003,
        assigneeName: 'Sarah Jenkins',
        departmentId: 12,
        createdById: 9002,
        createdByName: 'Omar Faris',
        priority: WorkTaskPriority.high,
        status: WorkTaskStatus.inProgress,
        createdAt: _now.subtract(const Duration(days: 2)),
        dueDate: _now.add(const Duration(hours: 6)),
        updatedAt: _now.subtract(const Duration(hours: 2)),
        blockReason: 'Waiting on approved asset files from the department lead.',
        history: [
          TaskHistoryEntry(
            at: _now.subtract(const Duration(days: 1, hours: 14, minutes: 30)),
            from: WorkTaskStatus.pendingAcceptance,
            to: WorkTaskStatus.accepted,
            actorId: 9003,
            note: 'Assignment accepted without remarks.',
          ),
          TaskHistoryEntry(
            at: _now.subtract(const Duration(days: 1, hours: 13, minutes: 45)),
            from: WorkTaskStatus.accepted,
            to: WorkTaskStatus.inProgress,
            actorId: 9003,
            note: 'Started layout and motion polish on employee home.',
          ),
          TaskHistoryEntry(
            at: _now.subtract(const Duration(hours: 10, minutes: 40)),
            from: WorkTaskStatus.inProgress,
            to: WorkTaskStatus.blocked,
            actorId: 9003,
            note: 'Waiting on approved asset files from the department lead.',
          ),
          TaskHistoryEntry(
            at: _now.subtract(const Duration(hours: 2, minutes: 15)),
            from: WorkTaskStatus.blocked,
            to: WorkTaskStatus.inProgress,
            actorId: 9003,
            note:
                'Received approved files; continuing final layout QA and render checks.',
          ),
        ],
      ),
      WorkTask(
        id: 'wt-2',
        title: 'Review announcement cards',
        description:
            'Validate text and image announcement rendering for IT department.',
        assigneeId: 9003,
        assigneeName: 'Sarah Jenkins',
        departmentId: 12,
        createdById: 9002,
        createdByName: 'Omar Faris',
        priority: WorkTaskPriority.medium,
        status: WorkTaskStatus.pendingAcceptance,
        createdAt: _now.subtract(const Duration(days: 1)),
        dueDate: _now.add(const Duration(days: 1)),
      ),
      WorkTask(
        id: 'wt-3',
        title: 'Submit weekly progress notes',
        description: 'Add notes and send the checklist task for review.',
        assigneeId: 9003,
        assigneeName: 'Sarah Jenkins',
        departmentId: 12,
        createdById: 9002,
        createdByName: 'Omar Faris',
        priority: WorkTaskPriority.medium,
        status: WorkTaskStatus.underReview,
        createdAt: _now.subtract(const Duration(days: 4)),
        dueDate: _now.subtract(const Duration(hours: 2)),
      ),
      WorkTask(
        id: 'wt-4',
        title: 'Complete onboarding checklist',
        description: 'Finish remaining HR onboarding items for the new kit.',
        assigneeId: 9003,
        assigneeName: 'Sarah Jenkins',
        departmentId: 12,
        createdById: 9002,
        createdByName: 'Omar Faris',
        priority: WorkTaskPriority.low,
        status: WorkTaskStatus.completed,
        createdAt: _now.subtract(const Duration(days: 10)),
        dueDate: _now.subtract(const Duration(days: 3)),
        updatedAt: _now.subtract(const Duration(days: 3)),
        completionNote: 'All HR items finished.',
      ),
      WorkTask(
        id: 'wt-5',
        title: 'Fix overdue status sync',
        description: 'Ensure overdue tasks surface correctly on the home stats.',
        assigneeId: 9003,
        assigneeName: 'Sarah Jenkins',
        departmentId: 12,
        createdById: 9002,
        createdByName: 'Omar Faris',
        priority: WorkTaskPriority.high,
        status: WorkTaskStatus.overdue,
        createdAt: _now.subtract(const Duration(days: 6)),
        dueDate: _now.subtract(const Duration(days: 1)),
      ),
      WorkTask(
        id: 'wt-6',
        title: 'Write regression checklist',
        description: 'Cover login and employee home smoke paths.',
        assigneeId: 9004,
        assigneeName: 'Nour Haddad',
        departmentId: 12,
        createdById: 9002,
        createdByName: 'Omar Faris',
        priority: WorkTaskPriority.medium,
        status: WorkTaskStatus.accepted,
        createdAt: _now.subtract(const Duration(hours: 10)),
        dueDate: _now.add(const Duration(days: 2)),
      ),
      WorkTask(
        id: 'wt-7',
        title: 'API contract walkthrough',
        description: 'Clarify payload contracts with the backend team.',
        assigneeId: 9005,
        assigneeName: 'Karim Said',
        departmentId: 12,
        createdById: 9002,
        createdByName: 'Omar Faris',
        priority: WorkTaskPriority.high,
        status: WorkTaskStatus.blocked,
        blockReason: 'Missing access to staging credentials.',
        createdAt: _now.subtract(const Duration(days: 3)),
        dueDate: _now.add(const Duration(hours: 8)),
        updatedAt: _now.subtract(const Duration(hours: 5)),
      ),
      WorkTask(
        id: 'wt-8',
        title: 'QA smoke for calendar filters',
        description: 'Verify employee-only calendar scope.',
        assigneeId: 9004,
        assigneeName: 'Nour Haddad',
        departmentId: 12,
        createdById: 9002,
        createdByName: 'Omar Faris',
        priority: WorkTaskPriority.medium,
        status: WorkTaskStatus.rejected,
        rejectReason: 'Workload conflict with sprint demo prep.',
        createdAt: _now.subtract(const Duration(days: 2)),
        dueDate: _now.add(const Duration(days: 1)),
      ),
      WorkTask(
        id: 'wt-9',
        title: 'Polish review notes export',
        description: 'Export manager review comments for the weekly pack.',
        assigneeId: 9005,
        assigneeName: 'Karim Said',
        departmentId: 12,
        createdById: 9002,
        createdByName: 'Omar Faris',
        priority: WorkTaskPriority.low,
        status: WorkTaskStatus.returned,
        createdAt: _now.subtract(const Duration(days: 5)),
        dueDate: _now.subtract(const Duration(hours: 4)),
        notes: const ['Missing export filename convention.'],
      ),
      WorkTask(
        id: 'wt-hr-1',
        title: 'Update onboarding pack',
        description: 'Refresh HR onboarding checklist for Q2 hires.',
        assigneeId: 9014,
        assigneeName: 'Maya Saleh',
        departmentId: 14,
        createdById: 9012,
        createdByName: 'Hana Mansour',
        priority: WorkTaskPriority.high,
        status: WorkTaskStatus.inProgress,
        createdAt: _now.subtract(const Duration(days: 2)),
        dueDate: _now.add(const Duration(days: 3)),
      ),
      WorkTask(
        id: 'wt-hr-2',
        title: 'Leave policy FAQ',
        description: 'Publish FAQ for annual leave requests.',
        assigneeId: 9014,
        assigneeName: 'Maya Saleh',
        departmentId: 14,
        createdById: 9012,
        createdByName: 'Hana Mansour',
        priority: WorkTaskPriority.medium,
        status: WorkTaskStatus.underReview,
        createdAt: _now.subtract(const Duration(days: 6)),
        dueDate: _now.subtract(const Duration(hours: 6)),
      ),
      WorkTask(
        id: 'wt-fin-1',
        title: 'Month-end cost summary',
        description: 'Compile department cost summary for GM briefing.',
        assigneeId: 9019,
        assigneeName: 'Rami Qasim',
        departmentId: 18,
        createdById: 9018,
        createdByName: 'Yousef Nader',
        priority: WorkTaskPriority.high,
        status: WorkTaskStatus.overdue,
        createdAt: _now.subtract(const Duration(days: 8)),
        dueDate: _now.subtract(const Duration(days: 1)),
      ),
      WorkTask(
        id: 'wt-fin-2',
        title: 'Vendor invoice audit',
        description: 'Spot-check last month vendor invoices.',
        assigneeId: 9019,
        assigneeName: 'Rami Qasim',
        departmentId: 18,
        createdById: 9018,
        createdByName: 'Yousef Nader',
        priority: WorkTaskPriority.medium,
        status: WorkTaskStatus.completed,
        createdAt: _now.subtract(const Duration(days: 12)),
        dueDate: _now.subtract(const Duration(days: 4)),
        updatedAt: _now.subtract(const Duration(days: 4)),
        completionNote: 'Audit closed with no blockers.',
      ),
    ];
  }

  static List<WorkTask> tasksForEmployee(int employeeId) {
    return seedTasks().where((t) => t.assigneeId == employeeId).toList();
  }

  static List<Announcement> announcementsForDepartment(int departmentId) {
    if (departmentId != 12) return const [];
    return [
      Announcement(
        id: 'an-1',
        departmentId: 12,
        title: 'Sprint review Thursday',
        content:
            'Please prepare demos for the employee workspace before 4:00 PM.',
        kind: AnnouncementKind.text,
        createdById: 9002,
        createdByName: 'Omar Faris',
        publishedAt: _now.subtract(const Duration(hours: 5)),
        priority: AnnouncementPriority.high,
      ),
      Announcement(
        id: 'an-2',
        departmentId: 12,
        title: 'Office Wi-Fi maintenance',
        content: 'Brief downtime expected Friday 7–8 AM.',
        kind: AnnouncementKind.text,
        createdById: 9002,
        createdByName: 'Omar Faris',
        publishedAt: _now.subtract(const Duration(days: 1)),
        priority: AnnouncementPriority.normal,
      ),
      Announcement(
        id: 'an-3',
        departmentId: 12,
        title: 'Design system refresh',
        content: 'New brand guidelines attached for the mobile kit.',
        kind: AnnouncementKind.image,
        imageUrl:
            'https://images.unsplash.com/photo-1558655146-d09347e92766?w=800',
        createdById: 9002,
        createdByName: 'Omar Faris',
        publishedAt: _now.subtract(const Duration(days: 2)),
        priority: AnnouncementPriority.urgent,
      ),
    ];
  }

  static List<DailyReport> seedReports() {
    return [
      DailyReport(
        id: 'dr-1',
        employeeId: 9003,
        employeeName: 'Sarah Jenkins',
        departmentId: 12,
        date: DateTime(_now.year, _now.month, _now.day)
            .subtract(const Duration(days: 1)),
        summary: 'Focused on employee home polish and status chips.',
        entries: const [
          DailyReportTaskEntry(
            taskId: 'wt-1',
            taskTitle: 'Polish employee home transition',
            workDone: 'Settled header scroll and compact layout.',
            issues: null,
          ),
        ],
        status: DailyReportStatus.submitted,
        submittedAt: _now.subtract(const Duration(hours: 18)),
      ),
    ];
  }

  static List<AppNotification> seedNotifications() {
    return [
      AppNotification(
        id: 'nt-1',
        recipientId: 9003,
        title: 'New task assigned',
        body: 'Review announcement cards awaits your acceptance.',
        kind: AppNotificationKind.taskAssigned,
        createdAt: _now.subtract(const Duration(hours: 3)),
        departmentId: 12,
        payloadId: 'wt-2',
      ),
      AppNotification(
        id: 'nt-2',
        recipientId: 9002,
        title: 'Task ready for review',
        body: 'Sarah Jenkins submitted weekly progress notes.',
        kind: AppNotificationKind.taskStatusChanged,
        createdAt: _now.subtract(const Duration(hours: 6)),
        departmentId: 12,
        payloadId: 'wt-3',
      ),
      AppNotification(
        id: 'nt-3',
        recipientId: 9002,
        title: 'Daily report submitted',
        body: 'Sarah Jenkins submitted yesterday\'s report.',
        kind: AppNotificationKind.dailyReport,
        createdAt: _now.subtract(const Duration(hours: 17)),
        departmentId: 12,
        payloadId: 'dr-1',
      ),
      AppNotification(
        id: 'nt-4',
        recipientId: 9001,
        title: 'Department report available',
        body: 'IT daily reports are ready for overview.',
        kind: AppNotificationKind.dailyReport,
        createdAt: _now.subtract(const Duration(hours: 16)),
        departmentId: 12,
        payloadId: 'dr-1',
      ),
    ];
  }
}
