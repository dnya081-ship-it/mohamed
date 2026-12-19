import 'package:flutter/foundation.dart';
import 'package:usermanager/core/auth/authorization.dart';
import 'package:usermanager/core/auth/user_role.dart';
import 'package:usermanager/models/announcement.dart';
import 'package:usermanager/models/app_notification.dart';
import 'package:usermanager/models/assistance_request.dart';
import 'package:usermanager/models/calendar_event.dart';
import 'package:usermanager/models/daily_report.dart';
import 'package:usermanager/models/gm_department_note.dart';
import 'package:usermanager/models/user_model.dart';
import 'package:usermanager/models/work_task.dart';
import 'package:usermanager/repositories/announcement_repository.dart';
import 'package:usermanager/repositories/assistance_repository.dart';
import 'package:usermanager/repositories/calendar_repository.dart';
import 'package:usermanager/repositories/daily_report_repository.dart';
import 'package:usermanager/repositories/directory_repository.dart';
import 'package:usermanager/repositories/gm_note_repository.dart';
import 'package:usermanager/repositories/notification_repository.dart';
import 'package:usermanager/repositories/task_repository.dart';

/// Shared workspace state for employee / DM / GM.
///
/// Holds both API and Demo repository sets; [loadFor] selects the active set
/// from [demoSession] (true only for Sarah / demo.dm / demo.gm accounts).
class WorkspaceProvider extends ChangeNotifier {
  WorkspaceProvider({
    required TaskRepository apiTasks,
    required AnnouncementRepository apiAnnouncements,
    required DailyReportRepository apiReports,
    required NotificationRepository apiNotifications,
    required AssistanceRepository apiAssistance,
    required DirectoryRepository apiDirectory,
    required GmNoteRepository apiGmNotes,
    required CalendarRepository apiCalendar,
    required TaskRepository demoTasks,
    required AnnouncementRepository demoAnnouncements,
    required DailyReportRepository demoReports,
    required NotificationRepository demoNotifications,
    required AssistanceRepository demoAssistance,
    required DirectoryRepository demoDirectory,
    required GmNoteRepository demoGmNotes,
    required CalendarRepository demoCalendar,
  })  : _apiTasks = apiTasks,
        _apiAnnouncements = apiAnnouncements,
        _apiReports = apiReports,
        _apiNotifications = apiNotifications,
        _apiAssistance = apiAssistance,
        _apiDirectory = apiDirectory,
        _apiGmNotes = apiGmNotes,
        _apiCalendar = apiCalendar,
        _demoTasks = demoTasks,
        _demoAnnouncements = demoAnnouncements,
        _demoReports = demoReports,
        _demoNotifications = demoNotifications,
        _demoAssistance = demoAssistance,
        _demoDirectory = demoDirectory,
        _demoGmNotes = demoGmNotes,
        _demoCalendar = demoCalendar,
        _tasks = apiTasks,
        _announcements = apiAnnouncements,
        _reports = apiReports,
        _notifications = apiNotifications,
        _assistance = apiAssistance,
        _directory = apiDirectory,
        _gmNotesRepo = apiGmNotes,
        _calendar = apiCalendar;

  final TaskRepository _apiTasks;
  final AnnouncementRepository _apiAnnouncements;
  final DailyReportRepository _apiReports;
  final NotificationRepository _apiNotifications;
  final AssistanceRepository _apiAssistance;
  final DirectoryRepository _apiDirectory;
  final GmNoteRepository _apiGmNotes;
  final CalendarRepository _apiCalendar;

  final TaskRepository _demoTasks;
  final AnnouncementRepository _demoAnnouncements;
  final DailyReportRepository _demoReports;
  final NotificationRepository _demoNotifications;
  final AssistanceRepository _demoAssistance;
  final DirectoryRepository _demoDirectory;
  final GmNoteRepository _demoGmNotes;
  final CalendarRepository _demoCalendar;

  TaskRepository _tasks;
  AnnouncementRepository _announcements;
  DailyReportRepository _reports;
  NotificationRepository _notifications;
  AssistanceRepository _assistance;
  DirectoryRepository _directory;
  GmNoteRepository _gmNotesRepo;
  CalendarRepository _calendar;

  List<WorkTask> _taskList = const [];
  List<Announcement> _announcementList = const [];
  List<DailyReport> _reportList = const [];
  List<AppNotification> _notificationList = const [];
  List<AssistanceRequest> _assistanceList = const [];
  List<GmDepartmentNote> _gmNotes = const [];
  List<CalendarEvent> _calendarEvents = const [];
  List<UserModel> _cachedEmployees = const [];
  List<({int id, String name})> _departments = const [];
  List<UserModel> _departmentHeads = const [];
  bool _loading = false;
  String? _error;
  UserModel? _user;
  bool _demoSession = false;

  /// True while the active session is a local DemoAccounts profile.
  bool get isDemoSession => _demoSession;

  void _selectSources({required bool demoSession}) {
    _demoSession = demoSession;
    if (demoSession) {
      _tasks = _demoTasks;
      _announcements = _demoAnnouncements;
      _reports = _demoReports;
      _notifications = _demoNotifications;
      _assistance = _demoAssistance;
      _directory = _demoDirectory;
      _gmNotesRepo = _demoGmNotes;
      _calendar = _demoCalendar;
    } else {
      _tasks = _apiTasks;
      _announcements = _apiAnnouncements;
      _reports = _apiReports;
      _notifications = _apiNotifications;
      _assistance = _apiAssistance;
      _directory = _apiDirectory;
      _gmNotesRepo = _apiGmNotes;
      _calendar = _apiCalendar;
    }
  }

  List<WorkTask> get tasks => _taskList;
  List<Announcement> get announcements => _announcementList;
  List<DailyReport> get reports => _reportList;
  List<AppNotification> get notifications => _notificationList;
  List<AssistanceRequest> get assistanceRequests => _assistanceList;
  List<GmDepartmentNote> get gmNotes => _gmNotes;
  List<CalendarEvent> get calendarEvents => _calendarEvents;
  List<({int id, String name})> get departments => _departments;
  List<UserModel> get departmentHeads => _departmentHeads;
  bool get isLoading => _loading;
  String? get error => _error;

  /// Scoped stats for the signed-in role (personal / department / company).
  EmployeeTaskStats get stats => EmployeeTaskStats.fromTasks(_taskList);

  int get unreadNotifications =>
      _notificationList.where((n) => !n.read).length;

  List<UserModel> employeesForDepartment(int departmentId) {
    return _cachedEmployees
        .where((e) => e.departmentId == departmentId)
        .toList();
  }

  UserModel? headForDepartment(int departmentId) {
    for (final head in _departmentHeads) {
      if (head.departmentId == departmentId) return head;
    }
    return null;
  }

  String departmentName(int departmentId) {
    for (final d in _departments) {
      if (d.id == departmentId) return d.name;
    }
    return 'Department';
  }

  Future<void> _warmDirectory(UserModel user) async {
    _departments = await _directory.departments();
    try {
      _departmentHeads = await _directory.departmentHeads();
    } catch (_) {
      _departmentHeads = const [];
    }

    if (user.role == UserRole.generalManager) {
      final all = <UserModel>[];
      for (final d in _departments) {
        all.addAll(await _directory.employeesForDepartment(d.id));
      }
      _cachedEmployees = all;
    } else if (user.departmentId != null) {
      _cachedEmployees =
          await _directory.employeesForDepartment(user.departmentId!);
    } else {
      _cachedEmployees = const [];
    }
  }

  /// Loads workspace data for [user].
  ///
  /// Pass [demoSession]: `true` only for DemoAccounts (Sarah / Omar / Layla);
  /// backend-authenticated users must pass `false` so Api* repositories run.
  Future<void> loadFor(
    UserModel user, {
    required bool demoSession,
  }) async {
    _selectSources(demoSession: demoSession);
    _user = user;
    _loading = true;
    _error = null;
    notifyListeners();

    try {
      await _warmDirectory(user);
      if (user.role == UserRole.employee) {
        _taskList = await _tasks.tasksForEmployee(user.id);
        if (user.departmentId != null) {
          _announcementList =
              await _announcements.forDepartment(user.departmentId!);
          _reportList = await _reports.forEmployee(user.id);
          // Employee sees assistance they opened or were assigned as helper.
          final allDept = await _assistance.forDepartment(user.departmentId!);
          _assistanceList = allDept
              .where(
                (r) =>
                    r.fromUserId == user.id || r.helperUserId == user.id,
              )
              .toList();
        }
      } else if (user.role == UserRole.departmentManager) {
        final dept = user.departmentId;
        if (dept == null) throw StateError('Missing department');
        _taskList = await _tasks.tasksForDepartment(dept);
        _announcementList = await _announcements.forDepartment(dept);
        _reportList = await _reports.forDepartment(dept);
        _assistanceList = await _assistance.forDepartment(dept);
      } else if (user.role == UserRole.generalManager) {
        _taskList = await _tasks.allTasks();
        _reportList = await _reports.all();
        _gmNotes = await _gmNotesRepo.forSender(user.id);
        final ads = <Announcement>[];
        final assists = <AssistanceRequest>[];
        for (final dept in await _directory.departments()) {
          ads.addAll(await _announcements.forDepartment(dept.id));
          assists.addAll(await _assistance.forDepartment(dept.id));
        }
        ads.sort((a, b) => b.publishedAt.compareTo(a.publishedAt));
        final seen = <String>{};
        _assistanceList = [
          for (final r in assists)
            if (seen.add(r.id)) r,
        ];
        _announcementList = ads;
      } else {
        _taskList = const [];
      }
      _notificationList = await _notifications.forRecipient(user.id);
    } catch (_) {
      _error = 'Could not load workspace data.';
    } finally {
      _loading = false;
      notifyListeners();
    }
  }

  Future<void> refresh() async {
    final user = _user;
    if (user != null) {
      await loadFor(user, demoSession: _demoSession);
    }
  }

  WorkTask? taskById(String id) {
    for (final task in _taskList) {
      if (task.id == id) return task;
    }
    return null;
  }

  DailyReport? reportById(String id) {
    for (final report in _reportList) {
      if (report.id == id) return report;
    }
    return null;
  }

  Future<WorkTask> transitionTask({
    required UserModel actor,
    required String taskId,
    required WorkTaskStatus to,
    String? reason,
    String? completionNote,
  }) async {
    if (Authorization.isGeneralManager(actor)) {
      throw StateError('General manager is read-only');
    }
    final updated = await _tasks.transition(
      taskId: taskId,
      actor: actor,
      to: to,
      reason: reason,
      completionNote: completionNote,
    );
    _replaceTask(updated);

    // Notify counterpart.
    final recipientId = actor.id == updated.assigneeId
        ? updated.createdById
        : updated.assigneeId;
    await _notifications.push(
      AppNotification(
        id: '',
        recipientId: recipientId,
        title: 'Task status updated',
        body: '${updated.title} → ${to.name}',
        kind: AppNotificationKind.taskStatusChanged,
        createdAt: DateTime.now(),
        departmentId: updated.departmentId,
        payloadId: updated.id,
      ),
    );
    _notificationList = await _notifications.forRecipient(actor.id);
    notifyListeners();
    return updated;
  }

  Future<void> addTaskNote({
    required UserModel user,
    required String taskId,
    required String note,
  }) async {
    final updated = await _tasks.addNote(
      taskId: taskId,
      actorId: user.id,
      note: note,
    );
    _replaceTask(updated);
    notifyListeners();
  }

  Future<WorkTask> assignTask({
    required UserModel creator,
    required String title,
    required String description,
    required int assigneeId,
    required String assigneeName,
    required int departmentId,
    required DateTime dueDate,
    WorkTaskPriority priority = WorkTaskPriority.medium,
  }) async {
    if (!Authorization.canManageTasksForOthers(
      creator,
      departmentId: departmentId,
    )) {
      throw StateError('Not allowed to assign tasks');
    }
    final task = await _tasks.createTask(
      creator: creator,
      title: title,
      description: description,
      assigneeId: assigneeId,
      assigneeName: assigneeName,
      departmentId: departmentId,
      dueDate: dueDate,
      priority: priority,
    );
    _taskList = [task, ..._taskList];
    await _notifications.push(
      AppNotification(
        id: '',
        recipientId: assigneeId,
        title: 'New task assigned',
        body: title,
        kind: AppNotificationKind.taskAssigned,
        createdAt: DateTime.now(),
        departmentId: departmentId,
        payloadId: task.id,
      ),
    );
    notifyListeners();
    return task;
  }

  Future<Announcement> createAnnouncement({
    required UserModel creator,
    required String title,
    required String content,
    String? imageUrl,
  }) async {
    final dept = creator.departmentId;
    if (dept == null) throw StateError('Missing department');
    if (!Authorization.canCreateAnnouncement(creator, departmentId: dept)) {
      throw StateError('Not allowed to create announcements');
    }
    final draft = Announcement(
      id: 'an-${DateTime.now().millisecondsSinceEpoch}',
      departmentId: dept,
      title: title.trim(),
      content: content.trim(),
      kind: imageUrl == null || imageUrl.isEmpty
          ? AnnouncementKind.text
          : AnnouncementKind.image,
      imageUrl: imageUrl,
      createdById: creator.id,
      createdByName: creator.name,
      publishedAt: DateTime.now(),
      priority: AnnouncementPriority.normal,
    );
    final created = await _announcements.create(draft);
    _announcementList = [created, ..._announcementList];
    for (final emp in employeesForDepartment(dept)) {
      await _notifications.push(
        AppNotification(
          id: '',
          recipientId: emp.id,
          title: 'New announcement',
          body: title,
          kind: AppNotificationKind.announcement,
          createdAt: DateTime.now(),
          departmentId: dept,
          payloadId: created.id,
        ),
      );
    }
    notifyListeners();
    return created;
  }

  Future<AssistanceRequest> requestAssistance({
    required UserModel fromUser,
    required int toDepartmentId,
    required String details,
    String? taskId,
    String? taskTitle,
  }) async {
    if (!Authorization.canRequestAssistance(fromUser)) {
      throw StateError('Not allowed to request assistance');
    }
    if (!Authorization.canMutateWorkspace(fromUser)) {
      throw StateError('Read-only role cannot request assistance');
    }
    final request = await _assistance.create(
      fromUser: fromUser,
      toDepartmentId: toDepartmentId,
      details: details,
    );
    // Attach originating task metadata when provided (employee from task detail).
    final withTask = (taskId == null && taskTitle == null)
        ? request
        : request.copyWith();
    // copyWith doesn't support taskId — update via repository merge:
    final linked = await _assistance.update(
      AssistanceRequest(
        id: withTask.id,
        fromDepartmentId: withTask.fromDepartmentId,
        toDepartmentId: withTask.toDepartmentId,
        fromUserId: withTask.fromUserId,
        fromUserName: withTask.fromUserName,
        details: withTask.details,
        createdAt: withTask.createdAt,
        status: withTask.status,
        fromDepartmentName: withTask.fromDepartmentName,
        toDepartmentName: withTask.toDepartmentName,
        taskId: taskId ?? withTask.taskId,
        taskTitle: taskTitle ?? withTask.taskTitle,
      ),
    );
    _assistanceList = [linked, ..._assistanceList.where((r) => r.id != linked.id)];

    // Notify requesting department head (outgoing review), not GM.
    final head = await _directory.departmentHead(fromUser.departmentId!);
    if (head != null) {
      await _notifications.push(
        AppNotification(
          id: '',
          recipientId: head.id,
          title: 'Assistance requested',
          body: details,
          kind: AppNotificationKind.assistance,
          createdAt: DateTime.now(),
          departmentId: fromUser.departmentId,
          payloadId: linked.id,
        ),
      );
    }
    notifyListeners();
    return linked;
  }

  Future<AssistanceRequest> decideAssistance({
    required UserModel actor,
    required String requestId,
    required AssistanceRequestStatus status,
    String? note,
    int? helperUserId,
    String? helperUserName,
    bool incoming = false,
  }) async {
    AssistanceRequest? current;
    for (final r in _assistanceList) {
      if (r.id == requestId) {
        current = r;
        break;
      }
    }
    if (current == null) throw StateError('Assistance request not found');

    if (incoming) {
      if (!Authorization.canDecideIncomingAssistance(
        actor,
        toDepartmentId: current.toDepartmentId,
      )) {
        throw StateError('Only receiving department manager can decide');
      }
    } else {
      if (!Authorization.canDecideOutgoingAssistance(
        actor,
        fromDepartmentId: current.fromDepartmentId,
      )) {
        throw StateError('Only requesting department manager can decide');
      }
    }

    // Outgoing approve advances to receiving manager — never skips helper gate.
    var next = status;
    if (!incoming && status == AssistanceRequestStatus.approved) {
      next = AssistanceRequestStatus.pendingReceivingManager;
    }

    final updated = await _assistance.update(
      current.copyWith(
        status: next,
        managerNote: note,
        helperUserId: helperUserId,
        helperUserName: helperUserName,
        decisionAt: DateTime.now(),
      ),
    );
    _assistanceList = [
      for (final r in _assistanceList)
        if (r.id == requestId) updated else r,
    ];

    if (next == AssistanceRequestStatus.pendingHelper && helperUserId != null) {
      await _notifications.push(
        AppNotification(
          id: '',
          recipientId: helperUserId,
          title: 'Assistance help requested',
          body: updated.details,
          kind: AppNotificationKind.assistance,
          createdAt: DateTime.now(),
          departmentId: updated.toDepartmentId,
          payloadId: updated.id,
        ),
      );
    } else if (next == AssistanceRequestStatus.pendingReceivingManager) {
      final head = await _directory.departmentHead(updated.toDepartmentId);
      if (head != null) {
        await _notifications.push(
          AppNotification(
            id: '',
            recipientId: head.id,
            title: 'Incoming assistance request',
            body: updated.details,
            kind: AppNotificationKind.assistance,
            createdAt: DateTime.now(),
            departmentId: updated.toDepartmentId,
            payloadId: updated.id,
          ),
        );
      }
    } else if (next == AssistanceRequestStatus.rejected) {
      await _notifications.push(
        AppNotification(
          id: '',
          recipientId: updated.fromUserId,
          title: 'Assistance request rejected',
          body: note ?? updated.details,
          kind: AppNotificationKind.assistance,
          createdAt: DateTime.now(),
          departmentId: updated.fromDepartmentId,
          payloadId: updated.id,
        ),
      );
    }

    notifyListeners();
    return updated;
  }

  Future<DailyReport> submitDailyReport({
    required UserModel employee,
    required String summary,
    required List<DailyReportTaskEntry> entries,
  }) async {
    if (!Authorization.canSubmitDailyReport(employee)) {
      throw StateError('Not allowed to submit daily report');
    }
    final report = await _reports.submit(
      employee: employee,
      summary: summary,
      entries: entries,
    );
    _reportList = [report, ..._reportList];
    final head = employee.departmentId == null
        ? null
        : await _directory.departmentHead(employee.departmentId!);
    if (head != null) {
      await _notifications.push(
        AppNotification(
          id: '',
          recipientId: head.id,
          title: 'Daily report submitted',
          body: '${employee.name} submitted a daily report.',
          kind: AppNotificationKind.dailyReport,
          createdAt: DateTime.now(),
          departmentId: employee.departmentId,
          payloadId: report.id,
        ),
      );
    }
    notifyListeners();
    return report;
  }

  Future<AssistanceRequest> respondAsAssistanceHelper({
    required UserModel helper,
    required String requestId,
    required bool accept,
    String? reason,
  }) async {
    AssistanceRequest? current;
    for (final r in _assistanceList) {
      if (r.id == requestId) {
        current = r;
        break;
      }
    }
    if (current == null) throw StateError('Assistance request not found');
    if (!Authorization.canRespondAsAssistanceHelper(
      helper,
      helperUserId: current.helperUserId,
    )) {
      throw StateError('Only assigned helper can respond');
    }
    if (!accept && (reason == null || reason.trim().isEmpty)) {
      throw StateError('Reason required');
    }
    final updated = await _assistance.update(
      current.copyWith(
        status: accept
            ? AssistanceRequestStatus.helperAccepted
            : AssistanceRequestStatus.helperRejected,
        managerNote: reason ?? current.managerNote,
        decisionAt: DateTime.now(),
      ),
    );
    _assistanceList = [
      for (final r in _assistanceList)
        if (r.id == requestId) updated else r,
    ];
    final head =
        await _directory.departmentHead(updated.fromDepartmentId);
    if (head != null) {
      await _notifications.push(
        AppNotification(
          id: '',
          recipientId: head.id,
          title: accept ? 'Helper accepted' : 'Helper rejected',
          body: reason ?? updated.details,
          kind: AppNotificationKind.assistance,
          createdAt: DateTime.now(),
          departmentId: updated.fromDepartmentId,
          payloadId: updated.id,
        ),
      );
    }
    notifyListeners();
    return updated;
  }

  Future<DailyReport> reviewReport({
    required UserModel manager,
    required String reportId,
    String? comment,
  }) async {
    if (!Authorization.canManageDepartment(manager)) {
      throw StateError('Not allowed');
    }
    final updated = await _reports.markReviewed(
      reportId: reportId,
      manager: manager,
      comment: comment,
    );
    _reportList = [
      for (final r in _reportList)
        if (r.id == updated.id) updated else r,
    ];
    await _notifications.push(
      AppNotification(
        id: '',
        recipientId: updated.employeeId,
        title: 'Report reviewed',
        body: 'Your daily report was reviewed.',
        kind: AppNotificationKind.dailyReport,
        createdAt: DateTime.now(),
        departmentId: updated.departmentId,
        payloadId: updated.id,
      ),
    );
    notifyListeners();
    return updated;
  }

  Future<void> markNotificationRead(String id) async {
    await _notifications.markRead(id);
    _notificationList = [
      for (final n in _notificationList)
        if (n.id == id) n.copyWith(read: true) else n,
    ];
    notifyListeners();
  }

  Future<void> markAllNotificationsRead(UserModel user) async {
    await _notifications.markAllRead(user.id);
    _notificationList = [
      for (final n in _notificationList) n.copyWith(read: true),
    ];
    notifyListeners();
  }

  List<WorkTask> underReview({int? departmentId}) {
    return _taskList.where((t) {
      if (t.status != WorkTaskStatus.underReview) return false;
      if (departmentId == null) return true;
      return t.departmentId == departmentId;
    }).toList();
  }

  /// Tasks that need DM attention (review, stuck, rejected, returned).
  List<WorkTask> needsManagerAction({int? departmentId}) {
    const actionable = {
      WorkTaskStatus.underReview,
      WorkTaskStatus.blocked,
      WorkTaskStatus.rejected,
      WorkTaskStatus.returned,
      WorkTaskStatus.overdue,
    };
    return _taskList.where((t) {
      if (!actionable.contains(t.status)) return false;
      if (departmentId == null) return true;
      return t.departmentId == departmentId;
    }).toList()
      ..sort((a, b) => (b.updatedAt ?? b.createdAt)
          .compareTo(a.updatedAt ?? a.createdAt));
  }

  List<StaffPerformance> staffPerformance({required int departmentId}) {
    final staff = employeesForDepartment(departmentId);
    return [
      for (final e in staff)
        StaffPerformance(
          employee: e,
          stats: EmployeeTaskStats.fromTasks(
            _taskList.where(
              (t) => t.departmentId == departmentId && t.assigneeId == e.id,
            ),
          ),
        ),
    ];
  }

  List<AssistanceRequest> outgoingAssistance({required int departmentId}) {
    return _assistanceList
        .where((r) => r.fromDepartmentId == departmentId)
        .toList();
  }

  List<AssistanceRequest> incomingAssistance({required int departmentId}) {
    return _assistanceList
        .where((r) => r.toDepartmentId == departmentId)
        .toList();
  }

  /// Per-department rollups for GM comparison (company-wide task list).
  List<({int id, String name, EmployeeTaskStats stats})> departmentStats() {
    return [
      for (final dept in _departments)
        (
          id: dept.id,
          name: dept.name,
          stats: EmployeeTaskStats.fromTasks(
            _taskList.where((t) => t.departmentId == dept.id),
          ),
        ),
    ];
  }

  /// Loads calendar events for the signed-in scope (API or demo repo).
  Future<void> loadCalendar({DateTime? from, DateTime? to}) async {
    try {
      _calendarEvents = await _calendar.events(from: from, to: to);
      notifyListeners();
    } catch (error) {
      _error = error.toString();
      notifyListeners();
    }
  }

  /// GM → department head advisory note (does not mutate tasks).
  Future<GmDepartmentNote> sendGmNoteToDepartmentHead({
    required UserModel from,
    required int departmentId,
    required String body,
  }) async {
    if (!Authorization.canSendNoteToDepartmentHead(from)) {
      throw StateError('Only general manager can send department notes');
    }
    final trimmed = body.trim();
    if (trimmed.isEmpty) throw StateError('Note required');

    final head = await _directory.departmentHead(departmentId);
    if (head == null) throw StateError('No department head');

    final depts = await _directory.departments();
    final deptName = depts
        .firstWhere(
          (d) => d.id == departmentId,
          orElse: () => (id: departmentId, name: 'Department'),
        )
        .name;

    final note = await _gmNotesRepo.send(
      from: from,
      toHead: head,
      departmentId: departmentId,
      departmentName: deptName,
      body: trimmed,
    );
    _gmNotes = [note, ..._gmNotes.where((n) => n.id != note.id)];

    await _notifications.push(
      AppNotification(
        id: '',
        recipientId: head.id,
        title: 'Note from General Manager',
        body: trimmed,
        kind: AppNotificationKind.general,
        createdAt: DateTime.now(),
        departmentId: departmentId,
        payloadId: note.id,
      ),
    );
    notifyListeners();
    return note;
  }

  void _replaceTask(WorkTask updated) {
    final exists = _taskList.any((t) => t.id == updated.id);
    if (exists) {
      _taskList = [
        for (final task in _taskList)
          if (task.id == updated.id) updated else task,
      ];
    } else {
      _taskList = [updated, ..._taskList];
    }
  }
}

/// Back-compat alias used by existing employee screens.
typedef EmployeeWorkspaceProvider = WorkspaceProvider;
