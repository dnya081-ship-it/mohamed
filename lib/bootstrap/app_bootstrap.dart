import 'package:usermanager/core/network/api_client.dart';
import 'package:usermanager/repositories/announcement_repository.dart';
import 'package:usermanager/repositories/api_announcement_repository.dart';
import 'package:usermanager/repositories/api_assistance_repository.dart';
import 'package:usermanager/repositories/api_calendar_repository.dart';
import 'package:usermanager/repositories/api_daily_report_repository.dart';
import 'package:usermanager/repositories/api_directory_repository.dart';
import 'package:usermanager/repositories/api_gm_note_repository.dart';
import 'package:usermanager/repositories/api_notification_repository.dart';
import 'package:usermanager/repositories/api_task_repository.dart';
import 'package:usermanager/repositories/assistance_repository.dart';
import 'package:usermanager/repositories/calendar_repository.dart';
import 'package:usermanager/repositories/daily_report_repository.dart';
import 'package:usermanager/repositories/demo_announcement_repository.dart';
import 'package:usermanager/repositories/demo_assistance_repository.dart';
import 'package:usermanager/repositories/demo_calendar_repository.dart';
import 'package:usermanager/repositories/demo_daily_report_repository.dart';
import 'package:usermanager/repositories/demo_directory_repository.dart';
import 'package:usermanager/repositories/demo_gm_note_repository.dart';
import 'package:usermanager/repositories/demo_notification_repository.dart';
import 'package:usermanager/repositories/demo_task_repository.dart';
import 'package:usermanager/repositories/directory_repository.dart';
import 'package:usermanager/repositories/gm_note_repository.dart';
import 'package:usermanager/repositories/notification_repository.dart';
import 'package:usermanager/repositories/task_repository.dart';
import 'package:usermanager/services/api_service.dart';
import 'package:usermanager/services/auth_service.dart';
import 'package:usermanager/services/task_service.dart';
import 'package:usermanager/services/token_storage_service.dart';

/// Composition root.
///
/// Always wires **both** API and Demo repository sets. [WorkspaceProvider]
/// picks the set from the session:
/// - Demo accounts (Sarah / DM / GM @codex.local) → Demo* data
/// - Real backend login → Api* over [API_BASE_URL]
class AppBootstrap {
  AppBootstrap._({
    required this.tokenStorage,
    required this.authService,
    required this.taskService,
    required this.apiService,
    required this.apiTasks,
    required this.apiAnnouncements,
    required this.apiReports,
    required this.apiNotifications,
    required this.apiAssistance,
    required this.apiDirectory,
    required this.apiGmNotes,
    required this.apiCalendar,
    required this.demoTasks,
    required this.demoAnnouncements,
    required this.demoReports,
    required this.demoNotifications,
    required this.demoAssistance,
    required this.demoDirectory,
    required this.demoGmNotes,
    required this.demoCalendar,
  });

  final TokenStorageService tokenStorage;
  final AuthService authService;
  final TaskService taskService;
  final ApiService apiService;

  final TaskRepository apiTasks;
  final AnnouncementRepository apiAnnouncements;
  final DailyReportRepository apiReports;
  final NotificationRepository apiNotifications;
  final AssistanceRepository apiAssistance;
  final DirectoryRepository apiDirectory;
  final GmNoteRepository apiGmNotes;
  final CalendarRepository apiCalendar;

  final TaskRepository demoTasks;
  final AnnouncementRepository demoAnnouncements;
  final DailyReportRepository demoReports;
  final NotificationRepository demoNotifications;
  final AssistanceRepository demoAssistance;
  final DirectoryRepository demoDirectory;
  final GmNoteRepository demoGmNotes;
  final CalendarRepository demoCalendar;

  factory AppBootstrap.create() {
    final tokenStorage = TokenStorageService();
    final apiClient = ApiClient(readToken: tokenStorage.read);
    final apiService = ApiService(apiClient);
    final authService = AuthService(
      api: apiService,
      tokenStorage: tokenStorage,
    );

    return AppBootstrap._(
      tokenStorage: tokenStorage,
      authService: authService,
      // Default false — flipped to true only while a Demo session is active.
      taskService: TaskService(api: apiService, demoMode: false),
      apiService: apiService,
      apiTasks: ApiTaskRepository(apiService),
      apiAnnouncements: ApiAnnouncementRepository(apiService),
      apiReports: ApiDailyReportRepository(apiService),
      apiNotifications: ApiNotificationRepository(apiService),
      apiAssistance: ApiAssistanceRepository(apiService),
      apiDirectory: ApiDirectoryRepository(apiService),
      apiGmNotes: ApiGmNoteRepository(apiService),
      apiCalendar: ApiCalendarRepository(apiService),
      demoTasks: DemoTaskRepository(),
      demoAnnouncements: DemoAnnouncementRepository(),
      demoReports: DemoDailyReportRepository(),
      demoNotifications: DemoNotificationRepository(),
      demoAssistance: DemoAssistanceRepository(seedDemo: true),
      demoDirectory: DemoDirectoryRepository(useDemoDirectory: true),
      demoGmNotes: DemoGmNoteRepository(),
      demoCalendar: DemoCalendarRepository(seedDemo: true),
    );
  }
}
