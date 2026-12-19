import 'package:flutter/widgets.dart';
import 'package:intl/date_symbol_data_local.dart';
import 'package:provider/provider.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:usermanager/app.dart';
import 'package:usermanager/bootstrap/app_bootstrap.dart';
import 'package:usermanager/core/config/app_environment.dart';
import 'package:usermanager/providers/auth_provider.dart';
import 'package:usermanager/providers/settings_provider.dart';
import 'package:usermanager/providers/workspace_provider.dart';
import 'package:usermanager/services/task_service.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();

  // Required for DateFormat with Arabic (default app locale) on all platforms,
  // including Flutter Web — otherwise Task Details build throws LocaleDataException.
  await initializeDateFormatting('ar');
  await initializeDateFormatting('en');

  final prefs = await SharedPreferences.getInstance();
  final boot = AppBootstrap.create();

  assert(() {
    debugPrint(
      'Codex boot · env=${AppEnvironment.label} · '
      'demoLogin=${AppEnvironment.allowsDemo} · '
      'workspace=session-scoped (API default, Demo for demo accounts only)',
    );
    return true;
  }());

  runApp(
    MultiProvider(
      providers: [
        ChangeNotifierProvider(create: (_) => SettingsProvider(prefs)),
        ChangeNotifierProvider(create: (_) => AuthProvider(boot.authService)),
        Provider<TaskService>.value(value: boot.taskService),
        Provider.value(value: boot.apiCalendar),
        ChangeNotifierProvider(
          create: (_) => WorkspaceProvider(
            apiTasks: boot.apiTasks,
            apiAnnouncements: boot.apiAnnouncements,
            apiReports: boot.apiReports,
            apiNotifications: boot.apiNotifications,
            apiAssistance: boot.apiAssistance,
            apiDirectory: boot.apiDirectory,
            apiGmNotes: boot.apiGmNotes,
            apiCalendar: boot.apiCalendar,
            demoTasks: boot.demoTasks,
            demoAnnouncements: boot.demoAnnouncements,
            demoReports: boot.demoReports,
            demoNotifications: boot.demoNotifications,
            demoAssistance: boot.demoAssistance,
            demoDirectory: boot.demoDirectory,
            demoGmNotes: boot.demoGmNotes,
            demoCalendar: boot.demoCalendar,
          ),
        ),
      ],
      child: const AppWidget(),
    ),
  );
}
