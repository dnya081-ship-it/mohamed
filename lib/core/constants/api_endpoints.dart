/// Paths relative to the API base URL in `AppConstants`.
///
/// Login is expected to return a Laravel envelope:
/// `{ "status": true, "message": "...", "data": { "token": "...", "user": {} } }`
///
/// Full contract for backend: `docs/BACKEND_API_CONTRACT.md`.
class ApiEndpoints {
  const ApiEndpoints._();

  // ── Auth / profile ──────────────────────────────────────────────
  static const login = '/api/login';
  static const logout = '/api/logout';
  static const currentUser = '/api/user';
  static const updateProfile = '/api/user/profile';

  // ── Directory ───────────────────────────────────────────────────
  static const departments = '/api/departments';
  static const departmentHeads = '/api/department-heads';
  static String departmentEmployees(int departmentId) =>
      '/api/departments/$departmentId/employees';
  static String departmentHead(int departmentId) =>
      '/api/departments/$departmentId/head';

  // ── Tasks ───────────────────────────────────────────────────────
  static const myTasks = '/api/me/tasks';
  static const tasks = '/api/tasks';
  static String departmentTasks(int departmentId) =>
      '/api/departments/$departmentId/tasks';
  static String task(String taskId) => '/api/tasks/$taskId';
  static String taskTransition(String taskId) =>
      '/api/tasks/$taskId/transition';
  static String taskNotes(String taskId) => '/api/tasks/$taskId/notes';
  static String acceptTask(Object taskId) => '/api/tasks/$taskId/accept';
  static String declineTask(Object taskId) => '/api/tasks/$taskId/decline';

  // ── Announcements ───────────────────────────────────────────────
  static String departmentAnnouncements(int departmentId) =>
      '/api/departments/$departmentId/announcements';
  static String announcement(String id) => '/api/announcements/$id';

  // ── Daily reports ───────────────────────────────────────────────
  static const myDailyReports = '/api/me/daily-reports';
  static const dailyReports = '/api/daily-reports';
  static String departmentDailyReports(int departmentId) =>
      '/api/departments/$departmentId/daily-reports';
  static String dailyReport(String id) => '/api/daily-reports/$id';
  static String reviewDailyReport(String id) =>
      '/api/daily-reports/$id/review';

  // ── Notifications ───────────────────────────────────────────────
  static const myNotifications = '/api/me/notifications';
  static const myNotificationsUnreadCount =
      '/api/me/notifications/unread-count';
  static const myNotificationsReadAll = '/api/me/notifications/read-all';
  static const notifications = '/api/notifications';
  static String notificationRead(String id) =>
      '/api/notifications/$id/read';

  // ── Assistance ──────────────────────────────────────────────────
  static const assistanceRequests = '/api/assistance-requests';
  static String departmentAssistance(int departmentId) =>
      '/api/departments/$departmentId/assistance-requests';
  static String assistanceRequest(String id) =>
      '/api/assistance-requests/$id';

  // ── GM notes ────────────────────────────────────────────────────
  static const myGmNotesSent = '/api/me/gm-notes/sent';
  static const gmNotes = '/api/gm-notes';

  // ── Calendar ────────────────────────────────────────────────────
  static const myCalendar = '/api/me/calendar';
}
