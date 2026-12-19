import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:provider/provider.dart';
import 'package:usermanager/core/constants/app_constants.dart';
import 'package:usermanager/core/constants/app_routes.dart';
import 'package:usermanager/core/navigation/auth_gate.dart';
import 'package:usermanager/core/navigation/session_navigator.dart';
import 'package:usermanager/core/theme/app_theme.dart';
import 'package:usermanager/l10n/app_localizations.dart';
import 'package:usermanager/providers/settings_provider.dart';
import 'package:usermanager/screens/calendar/calendar_screen.dart';
import 'package:usermanager/screens/employee/employee_home_screen.dart';
import 'package:usermanager/screens/employee/task_detail_screen.dart';
import 'package:usermanager/screens/gm/departments_overview_screen.dart';
import 'package:usermanager/screens/gm/general_manager_home_screen.dart';
import 'package:usermanager/screens/home/home_screen.dart';
import 'package:usermanager/screens/login/login_screen.dart';
import 'package:usermanager/screens/manager/assign_task_screen.dart';
import 'package:usermanager/screens/manager/assistance_request_screen.dart';
import 'package:usermanager/screens/manager/create_announcement_screen.dart';
import 'package:usermanager/screens/manager/department_manager_home_screen.dart';
import 'package:usermanager/screens/manager/dm_employee_detail_screen.dart';
import 'package:usermanager/screens/manager/review_queue_screen.dart';
import 'package:usermanager/screens/notifications/notifications_screen.dart';
import 'package:usermanager/screens/reports/daily_report_detail_screen.dart';
import 'package:usermanager/screens/reports/daily_report_form_screen.dart';
import 'package:usermanager/screens/reports/daily_reports_screen.dart';
import 'package:usermanager/screens/settings/employee_profile_screen.dart';
import 'package:usermanager/screens/settings/settings_screen.dart';
import 'package:usermanager/screens/splash/splash_screen.dart';

class AppWidget extends StatelessWidget {
  const AppWidget({super.key});

  @override
  Widget build(BuildContext context) {
    final settings = context.watch<SettingsProvider>();

    return MaterialApp(
      title: AppConstants.appName,
      navigatorKey: SessionNavigator.rootKey,
      debugShowCheckedModeBanner: false,
      theme: AppTheme.light,
      darkTheme: AppTheme.dark,
      themeMode: settings.themeMode,
      locale: settings.locale,
      supportedLocales: AppLocalizations.supportedLocales,
      localizationsDelegates: const [
        AppLocalizations.delegate,
        GlobalMaterialLocalizations.delegate,
        GlobalWidgetsLocalizations.delegate,
        GlobalCupertinoLocalizations.delegate,
      ],
      initialRoute: AppRoutes.splash,
      routes: {
        AppRoutes.splash: (_) => const SplashScreen(),
        AppRoutes.login: (_) => const LoginScreen(),
        AppRoutes.home: (context) {
          final args = ModalRoute.of(context)?.settings.arguments;
          final fromLogin = args is Map && args['fromLogin'] == true;
          return AuthGate(
            child: HomeScreen(animateFromLogin: fromLogin),
          );
        },
        AppRoutes.employeeHome: (context) {
          final args = ModalRoute.of(context)?.settings.arguments;
          final fromLogin = args is Map && args['fromLogin'] == true;
          return AuthGate(
            child: EmployeeHomeScreen(animateFromLogin: fromLogin),
          );
        },
        AppRoutes.departmentManagerHome: (context) {
          final args = ModalRoute.of(context)?.settings.arguments;
          final fromLogin = args is Map && args['fromLogin'] == true;
          return AuthGate(
            child: DepartmentManagerHomeScreen(animateFromLogin: fromLogin),
          );
        },
        AppRoutes.generalManagerHome: (context) {
          final args = ModalRoute.of(context)?.settings.arguments;
          final fromLogin = args is Map && args['fromLogin'] == true;
          return AuthGate(
            child: GeneralManagerHomeScreen(animateFromLogin: fromLogin),
          );
        },
        AppRoutes.departmentsOverview: (_) =>
            const AuthGate(child: DepartmentsOverviewScreen()),
        AppRoutes.settings: (_) =>
            const AuthGate(child: SettingsScreen()),
        AppRoutes.profile: (_) =>
            const AuthGate(child: EmployeeProfileScreen()),
        AppRoutes.notifications: (_) =>
            const AuthGate(child: NotificationsScreen()),
        AppRoutes.dailyReportForm: (_) =>
            const AuthGate(child: DailyReportFormScreen()),
        AppRoutes.dailyReports: (_) =>
            const AuthGate(child: DailyReportsScreen()),
        AppRoutes.reviewQueue: (_) =>
            const AuthGate(child: ReviewQueueScreen()),
        AppRoutes.assignTask: (_) =>
            const AuthGate(child: AssignTaskScreen()),
        AppRoutes.createAnnouncement: (_) =>
            const AuthGate(child: CreateAnnouncementScreen()),
        AppRoutes.assistanceRequest: (_) =>
            const AuthGate(child: AssistanceRequestScreen()),
        AppRoutes.calendar: (_) =>
            const AuthGate(child: CalendarScreen()),
      },
      onGenerateRoute: (settings) {
        if (settings.name == AppRoutes.taskDetail) {
          final taskId = settings.arguments;
          if (taskId is! String) {
            return MaterialPageRoute(
              builder: (_) => const Scaffold(
                body: Center(child: Text('Missing task')),
              ),
            );
          }
          return MaterialPageRoute(
            builder: (_) => AuthGate(child: TaskDetailScreen(taskId: taskId)),
            settings: settings,
            fullscreenDialog: true,
          );
        }
        if (settings.name == AppRoutes.dailyReportDetail) {
          final reportId = settings.arguments;
          if (reportId is! String) {
            return MaterialPageRoute(
              builder: (_) => const Scaffold(
                body: Center(child: Text('Missing report')),
              ),
            );
          }
          return MaterialPageRoute(
            builder: (_) => AuthGate(
              child: DailyReportDetailScreen(reportId: reportId),
            ),
            settings: settings,
          );
        }
        if (settings.name == AppRoutes.dmEmployeeDetail) {
          final employeeId = settings.arguments;
          if (employeeId is! int) {
            return MaterialPageRoute(
              builder: (_) => const Scaffold(
                body: Center(child: Text('Missing employee')),
              ),
            );
          }
          return MaterialPageRoute(
            builder: (_) => AuthGate(
              child: DmEmployeeDetailScreen(employeeId: employeeId),
            ),
            settings: settings,
          );
        }
        return null;
      },
      onUnknownRoute: (settings) {
        return MaterialPageRoute(
          builder: (_) => const SplashScreen(),
          settings: settings,
        );
      },
    );
  }
}
