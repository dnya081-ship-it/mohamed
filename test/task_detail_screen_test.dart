import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:intl/date_symbol_data_local.dart';
import 'package:provider/provider.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:usermanager/core/network/api_client.dart';
import 'package:usermanager/data/demo_accounts.dart';
import 'package:usermanager/l10n/app_localizations.dart';
import 'package:usermanager/providers/auth_provider.dart';
import 'package:usermanager/providers/settings_provider.dart';
import 'package:usermanager/providers/workspace_provider.dart';
import 'package:usermanager/repositories/demo_announcement_repository.dart';
import 'package:usermanager/repositories/demo_assistance_repository.dart';
import 'package:usermanager/repositories/demo_calendar_repository.dart';
import 'package:usermanager/repositories/demo_daily_report_repository.dart';
import 'package:usermanager/repositories/demo_directory_repository.dart';
import 'package:usermanager/repositories/demo_gm_note_repository.dart';
import 'package:usermanager/repositories/demo_notification_repository.dart';
import 'package:usermanager/repositories/demo_task_repository.dart';
import 'package:usermanager/screens/employee/task_detail_screen.dart';
import 'package:usermanager/services/api_service.dart';
import 'package:usermanager/services/auth_service.dart';
import 'package:usermanager/services/token_storage_service.dart';

WorkspaceProvider _demoWorkspace() {
  final tasks = DemoTaskRepository();
  final announcements = DemoAnnouncementRepository();
  final reports = DemoDailyReportRepository();
  final notifications = DemoNotificationRepository();
  final assistance = DemoAssistanceRepository();
  final directory = DemoDirectoryRepository();
  final gmNotes = DemoGmNoteRepository();
  final calendar = DemoCalendarRepository();
  return WorkspaceProvider(
    apiTasks: tasks,
    apiAnnouncements: announcements,
    apiReports: reports,
    apiNotifications: notifications,
    apiAssistance: assistance,
    apiDirectory: directory,
    apiGmNotes: gmNotes,
    apiCalendar: calendar,
    demoTasks: tasks,
    demoAnnouncements: announcements,
    demoReports: reports,
    demoNotifications: notifications,
    demoAssistance: assistance,
    demoDirectory: directory,
    demoGmNotes: gmNotes,
    demoCalendar: calendar,
  );
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  setUpAll(() async {
    await initializeDateFormatting('ar');
    await initializeDateFormatting('en');
  });

  testWidgets('TaskDetailScreen builds for seed task wt-1 (ar)', (tester) async {
    SharedPreferences.setMockInitialValues({'locale_code': 'ar'});
    final prefs = await SharedPreferences.getInstance();
    final storage = _MemoryTokenStorage();
    final workspace = _demoWorkspace();
    final auth = AuthProvider(
      AuthService(
        api: ApiService(ApiClient(readToken: storage.read)),
        tokenStorage: storage,
      ),
    );
    await auth.enterDemoSession(DemoAccounts.employee);
    await workspace.loadFor(auth.user!, demoSession: true);

    await tester.pumpWidget(
      MultiProvider(
        providers: [
          ChangeNotifierProvider(create: (_) => SettingsProvider(prefs)),
          ChangeNotifierProvider.value(value: auth),
          ChangeNotifierProvider.value(value: workspace),
        ],
        child: MaterialApp(
          locale: const Locale('ar'),
          supportedLocales: AppLocalizations.supportedLocales,
          localizationsDelegates: const [
            AppLocalizations.delegate,
            GlobalMaterialLocalizations.delegate,
            GlobalWidgetsLocalizations.delegate,
            GlobalCupertinoLocalizations.delegate,
          ],
          home: const TaskDetailScreen(taskId: 'wt-1'),
        ),
      ),
    );
    await tester.pump();

    expect(tester.takeException(), isNull);
    expect(find.text('تفاصيل المهمة'), findsOneWidget);
    expect(find.textContaining('الخط الزمني'), findsOneWidget);
  });

  testWidgets('TaskDetailScreen builds for pending task wt-2 (en)', (tester) async {
    SharedPreferences.setMockInitialValues({'locale_code': 'en'});
    final prefs = await SharedPreferences.getInstance();
    final storage = _MemoryTokenStorage();
    final workspace = _demoWorkspace();
    final auth = AuthProvider(
      AuthService(
        api: ApiService(ApiClient(readToken: storage.read)),
        tokenStorage: storage,
      ),
    );
    await auth.enterDemoSession(DemoAccounts.employee);
    await workspace.loadFor(auth.user!, demoSession: true);

    await tester.pumpWidget(
      MultiProvider(
        providers: [
          ChangeNotifierProvider(create: (_) => SettingsProvider(prefs)),
          ChangeNotifierProvider.value(value: auth),
          ChangeNotifierProvider.value(value: workspace),
        ],
        child: MaterialApp(
          locale: const Locale('en'),
          supportedLocales: AppLocalizations.supportedLocales,
          localizationsDelegates: const [
            AppLocalizations.delegate,
            GlobalMaterialLocalizations.delegate,
            GlobalWidgetsLocalizations.delegate,
            GlobalCupertinoLocalizations.delegate,
          ],
          home: const TaskDetailScreen(taskId: 'wt-2'),
        ),
      ),
    );
    await tester.pump();

    expect(tester.takeException(), isNull);
    expect(find.text('Task details'), findsOneWidget);
  });
}

class _MemoryTokenStorage implements TokenStorage {
  String? _token;

  @override
  Future<void> clear() async => _token = null;

  @override
  Future<String?> read() async => _token;

  @override
  Future<void> write(String token) async => _token = token;
}
