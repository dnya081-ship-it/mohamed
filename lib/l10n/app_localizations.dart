import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:intl/intl.dart' as intl;

import 'app_localizations_ar.dart';
import 'app_localizations_en.dart';

// ignore_for_file: type=lint

/// Callers can lookup localized strings with an instance of AppLocalizations
/// returned by `AppLocalizations.of(context)`.
///
/// Applications need to include `AppLocalizations.delegate()` in their app's
/// `localizationDelegates` list, and the locales they support in the app's
/// `supportedLocales` list. For example:
///
/// ```dart
/// import 'l10n/app_localizations.dart';
///
/// return MaterialApp(
///   localizationsDelegates: AppLocalizations.localizationsDelegates,
///   supportedLocales: AppLocalizations.supportedLocales,
///   home: MyApplicationHome(),
/// );
/// ```
///
/// ## Update pubspec.yaml
///
/// Please make sure to update your pubspec.yaml to include the following
/// packages:
///
/// ```yaml
/// dependencies:
///   # Internationalization support.
///   flutter_localizations:
///     sdk: flutter
///   intl: any # Use the pinned version from flutter_localizations
///
///   # Rest of dependencies
/// ```
///
/// ## iOS Applications
///
/// iOS applications define key application metadata, including supported
/// locales, in an Info.plist file that is built into the application bundle.
/// To configure the locales supported by your app, you’ll need to edit this
/// file.
///
/// First, open your project’s ios/Runner.xcworkspace Xcode workspace file.
/// Then, in the Project Navigator, open the Info.plist file under the Runner
/// project’s Runner folder.
///
/// Next, select the Information Property List item, select Add Item from the
/// Editor menu, then select Localizations from the pop-up menu.
///
/// Select and expand the newly-created Localizations item then, for each
/// locale your application supports, add a new item and select the locale
/// you wish to add from the pop-up menu in the Value field. This list should
/// be consistent with the languages listed in the AppLocalizations.supportedLocales
/// property.
abstract class AppLocalizations {
  AppLocalizations(String locale)
    : localeName = intl.Intl.canonicalizedLocale(locale.toString());

  final String localeName;

  static AppLocalizations of(BuildContext context) {
    return Localizations.of<AppLocalizations>(context, AppLocalizations)!;
  }

  static const LocalizationsDelegate<AppLocalizations> delegate =
      _AppLocalizationsDelegate();

  /// A list of this localizations delegate along with the default localizations
  /// delegates.
  ///
  /// Returns a list of localizations delegates containing this delegate along with
  /// GlobalMaterialLocalizations.delegate, GlobalCupertinoLocalizations.delegate,
  /// and GlobalWidgetsLocalizations.delegate.
  ///
  /// Additional delegates can be added by appending to this list in
  /// MaterialApp. This list does not have to be used at all if a custom list
  /// of delegates is preferred or required.
  static const List<LocalizationsDelegate<dynamic>> localizationsDelegates =
      <LocalizationsDelegate<dynamic>>[
        delegate,
        GlobalMaterialLocalizations.delegate,
        GlobalCupertinoLocalizations.delegate,
        GlobalWidgetsLocalizations.delegate,
      ];

  /// A list of this localizations delegate's supported locales.
  static const List<Locale> supportedLocales = <Locale>[
    Locale('ar'),
    Locale('en'),
  ];

  /// No description provided for @appName.
  ///
  /// In en, this message translates to:
  /// **'Codex'**
  String get appName;

  /// No description provided for @languageEnglish.
  ///
  /// In en, this message translates to:
  /// **'English'**
  String get languageEnglish;

  /// No description provided for @languageArabic.
  ///
  /// In en, this message translates to:
  /// **'Arabic'**
  String get languageArabic;

  /// No description provided for @welcomeTitle.
  ///
  /// In en, this message translates to:
  /// **'Welcome to Codex!'**
  String get welcomeTitle;

  /// No description provided for @welcomeSubtitle.
  ///
  /// In en, this message translates to:
  /// **'The smart workspace for streamlining tasks, team collaboration, and employee management.'**
  String get welcomeSubtitle;

  /// No description provided for @accessYourAccount.
  ///
  /// In en, this message translates to:
  /// **'Access Your Account'**
  String get accessYourAccount;

  /// No description provided for @dontHaveAccount.
  ///
  /// In en, this message translates to:
  /// **'Don\'t have an account?'**
  String get dontHaveAccount;

  /// No description provided for @signup.
  ///
  /// In en, this message translates to:
  /// **'Signup'**
  String get signup;

  /// No description provided for @streamlineWorkflow.
  ///
  /// In en, this message translates to:
  /// **'STREAMLINE YOUR WORKFLOW'**
  String get streamlineWorkflow;

  /// No description provided for @collaborateCaption.
  ///
  /// In en, this message translates to:
  /// **'Collaborate, Manage, and Grow Together.'**
  String get collaborateCaption;

  /// No description provided for @signInTitle.
  ///
  /// In en, this message translates to:
  /// **'Sign in'**
  String get signInTitle;

  /// No description provided for @welcomeBack.
  ///
  /// In en, this message translates to:
  /// **'Welcome back'**
  String get welcomeBack;

  /// No description provided for @enterCredentials.
  ///
  /// In en, this message translates to:
  /// **'Enter your credentials to access your workspace'**
  String get enterCredentials;

  /// No description provided for @emailLabel.
  ///
  /// In en, this message translates to:
  /// **'Email'**
  String get emailLabel;

  /// No description provided for @emailOrPhoneLabel.
  ///
  /// In en, this message translates to:
  /// **'Email, phone, or username'**
  String get emailOrPhoneLabel;

  /// No description provided for @emailOrPhoneHint.
  ///
  /// In en, this message translates to:
  /// **'name@company.com, phone, or username'**
  String get emailOrPhoneHint;

  /// No description provided for @phoneLabel.
  ///
  /// In en, this message translates to:
  /// **'Phone number'**
  String get phoneLabel;

  /// No description provided for @passwordLabel.
  ///
  /// In en, this message translates to:
  /// **'Password'**
  String get passwordLabel;

  /// No description provided for @passwordHint.
  ///
  /// In en, this message translates to:
  /// **'Enter password'**
  String get passwordHint;

  /// No description provided for @forgotPassword.
  ///
  /// In en, this message translates to:
  /// **'Forgot?'**
  String get forgotPassword;

  /// No description provided for @rememberDevice.
  ///
  /// In en, this message translates to:
  /// **'Remember this device'**
  String get rememberDevice;

  /// No description provided for @signInAction.
  ///
  /// In en, this message translates to:
  /// **'Sign in'**
  String get signInAction;

  /// No description provided for @loginAction.
  ///
  /// In en, this message translates to:
  /// **'Login'**
  String get loginAction;

  /// No description provided for @loginActionAr.
  ///
  /// In en, this message translates to:
  /// **'تسجيل الدخول'**
  String get loginActionAr;

  /// No description provided for @letsStart.
  ///
  /// In en, this message translates to:
  /// **'Let\'s Start'**
  String get letsStart;

  /// No description provided for @letsConnectTitle.
  ///
  /// In en, this message translates to:
  /// **'Let\'s connect with each other'**
  String get letsConnectTitle;

  /// No description provided for @letsConnectSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Sign in to manage your workspace, collaborate with your team, and keep every task moving.'**
  String get letsConnectSubtitle;

  /// No description provided for @continueWith.
  ///
  /// In en, this message translates to:
  /// **'Or continue with'**
  String get continueWith;

  /// No description provided for @googleSignIn.
  ///
  /// In en, this message translates to:
  /// **'Google'**
  String get googleSignIn;

  /// No description provided for @appleSignIn.
  ///
  /// In en, this message translates to:
  /// **'Apple'**
  String get appleSignIn;

  /// No description provided for @biometricSignIn.
  ///
  /// In en, this message translates to:
  /// **'Biometric'**
  String get biometricSignIn;

  /// No description provided for @newToCodex.
  ///
  /// In en, this message translates to:
  /// **'New to Codex?'**
  String get newToCodex;

  /// No description provided for @createAccount.
  ///
  /// In en, this message translates to:
  /// **'Create account'**
  String get createAccount;

  /// No description provided for @noCredentialsContactAdmin.
  ///
  /// In en, this message translates to:
  /// **'Don\'t have login details? Contact your company admin.'**
  String get noCredentialsContactAdmin;

  /// No description provided for @demoLoginTitle.
  ///
  /// In en, this message translates to:
  /// **'Demo accounts (development only)'**
  String get demoLoginTitle;

  /// No description provided for @demoLoginSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Local session — not real authentication.'**
  String get demoLoginSubtitle;

  /// No description provided for @demoSessionBanner.
  ///
  /// In en, this message translates to:
  /// **'Demo session — development only'**
  String get demoSessionBanner;

  /// No description provided for @roleGeneralManager.
  ///
  /// In en, this message translates to:
  /// **'General Manager'**
  String get roleGeneralManager;

  /// No description provided for @roleDepartmentManager.
  ///
  /// In en, this message translates to:
  /// **'Department Manager'**
  String get roleDepartmentManager;

  /// No description provided for @roleEmployee.
  ///
  /// In en, this message translates to:
  /// **'Employee'**
  String get roleEmployee;

  /// No description provided for @navDepartments.
  ///
  /// In en, this message translates to:
  /// **'Departments'**
  String get navDepartments;

  /// No description provided for @navReports.
  ///
  /// In en, this message translates to:
  /// **'Reports'**
  String get navReports;

  /// No description provided for @loginSuccessTitle.
  ///
  /// In en, this message translates to:
  /// **'Welcome back!'**
  String get loginSuccessTitle;

  /// No description provided for @loginSuccessSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Signed in successfully. Opening your dashboard...'**
  String get loginSuccessSubtitle;

  /// No description provided for @authenticating.
  ///
  /// In en, this message translates to:
  /// **'Authenticating...'**
  String get authenticating;

  /// No description provided for @socialAuthComingSoon.
  ///
  /// In en, this message translates to:
  /// **'{provider} sign-in will be available soon.'**
  String socialAuthComingSoon(String provider);

  /// No description provided for @emailRequired.
  ///
  /// In en, this message translates to:
  /// **'Email is required.'**
  String get emailRequired;

  /// No description provided for @emailInvalid.
  ///
  /// In en, this message translates to:
  /// **'Enter a valid email address.'**
  String get emailInvalid;

  /// No description provided for @phoneRequired.
  ///
  /// In en, this message translates to:
  /// **'Phone number is required.'**
  String get phoneRequired;

  /// No description provided for @phoneInvalid.
  ///
  /// In en, this message translates to:
  /// **'Enter a valid phone number.'**
  String get phoneInvalid;

  /// No description provided for @identifierRequired.
  ///
  /// In en, this message translates to:
  /// **'Login ID is required.'**
  String get identifierRequired;

  /// No description provided for @identifierInvalid.
  ///
  /// In en, this message translates to:
  /// **'Enter a valid email, phone, or username.'**
  String get identifierInvalid;

  /// No description provided for @passwordRequired.
  ///
  /// In en, this message translates to:
  /// **'Password is required.'**
  String get passwordRequired;

  /// No description provided for @passwordTooShort.
  ///
  /// In en, this message translates to:
  /// **'Password must be at least 8 characters.'**
  String get passwordTooShort;

  /// No description provided for @homeTitle.
  ///
  /// In en, this message translates to:
  /// **'Home'**
  String get homeTitle;

  /// No description provided for @dashboardGreeting.
  ///
  /// In en, this message translates to:
  /// **'Hello, {name}'**
  String dashboardGreeting(String name);

  /// No description provided for @dashboardRoleFallback.
  ///
  /// In en, this message translates to:
  /// **'Team member'**
  String get dashboardRoleFallback;

  /// No description provided for @enterpriseRoleLabel.
  ///
  /// In en, this message translates to:
  /// **'Codex Enterprise • Lead UI/UX'**
  String get enterpriseRoleLabel;

  /// No description provided for @weeklyAchievement.
  ///
  /// In en, this message translates to:
  /// **'Weekly progress'**
  String get weeklyAchievement;

  /// No description provided for @myTasksTab.
  ///
  /// In en, this message translates to:
  /// **'My tasks'**
  String get myTasksTab;

  /// No description provided for @teamTab.
  ///
  /// In en, this message translates to:
  /// **'Team'**
  String get teamTab;

  /// No description provided for @projectsTab.
  ///
  /// In en, this message translates to:
  /// **'Projects'**
  String get projectsTab;

  /// No description provided for @companyAnnouncement.
  ///
  /// In en, this message translates to:
  /// **'Company announcement'**
  String get companyAnnouncement;

  /// No description provided for @urgentThursday.
  ///
  /// In en, this message translates to:
  /// **'Urgent • Thursday'**
  String get urgentThursday;

  /// No description provided for @thisWeek.
  ///
  /// In en, this message translates to:
  /// **'This week'**
  String get thisWeek;

  /// No description provided for @reminder.
  ///
  /// In en, this message translates to:
  /// **'Reminder'**
  String get reminder;

  /// No description provided for @codexUpdateTitle.
  ///
  /// In en, this message translates to:
  /// **'Codex 2.4 release — quarterly performance reviews'**
  String get codexUpdateTitle;

  /// No description provided for @codexUpdateBody.
  ///
  /// In en, this message translates to:
  /// **'Team leads should approve progress reports before end of day on Thursday.'**
  String get codexUpdateBody;

  /// No description provided for @handbookTitle.
  ///
  /// In en, this message translates to:
  /// **'Updated employee handbook'**
  String get handbookTitle;

  /// No description provided for @handbookBody.
  ///
  /// In en, this message translates to:
  /// **'Review the latest workplace policies and onboarding checklist.'**
  String get handbookBody;

  /// No description provided for @standupTitle.
  ///
  /// In en, this message translates to:
  /// **'Weekly standup reminder'**
  String get standupTitle;

  /// No description provided for @standupBody.
  ///
  /// In en, this message translates to:
  /// **'Share blockers and priorities with your squad before 10:00 AM.'**
  String get standupBody;

  /// No description provided for @currentTasksTitle.
  ///
  /// In en, this message translates to:
  /// **'Current tasks'**
  String get currentTasksTitle;

  /// No description provided for @currentTasksSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Today\'s priority overview'**
  String get currentTasksSubtitle;

  /// No description provided for @viewAll.
  ///
  /// In en, this message translates to:
  /// **'View all'**
  String get viewAll;

  /// No description provided for @filterAll.
  ///
  /// In en, this message translates to:
  /// **'All'**
  String get filterAll;

  /// No description provided for @filterInProgress.
  ///
  /// In en, this message translates to:
  /// **'In progress'**
  String get filterInProgress;

  /// No description provided for @filterReview.
  ///
  /// In en, this message translates to:
  /// **'For review'**
  String get filterReview;

  /// No description provided for @filterDone.
  ///
  /// In en, this message translates to:
  /// **'Completed'**
  String get filterDone;

  /// No description provided for @priorityHigh.
  ///
  /// In en, this message translates to:
  /// **'High priority'**
  String get priorityHigh;

  /// No description provided for @priorityMedium.
  ///
  /// In en, this message translates to:
  /// **'Medium'**
  String get priorityMedium;

  /// No description provided for @priorityLow.
  ///
  /// In en, this message translates to:
  /// **'Low'**
  String get priorityLow;

  /// No description provided for @statusInProgress.
  ///
  /// In en, this message translates to:
  /// **'In progress'**
  String get statusInProgress;

  /// No description provided for @statusReview.
  ///
  /// In en, this message translates to:
  /// **'QA review'**
  String get statusReview;

  /// No description provided for @statusDone.
  ///
  /// In en, this message translates to:
  /// **'Completed'**
  String get statusDone;

  /// No description provided for @progressLabel.
  ///
  /// In en, this message translates to:
  /// **'Progress'**
  String get progressLabel;

  /// No description provided for @detailsAction.
  ///
  /// In en, this message translates to:
  /// **'Details'**
  String get detailsAction;

  /// No description provided for @taskDesignScreensTitle.
  ///
  /// In en, this message translates to:
  /// **'Design task & employee management screens'**
  String get taskDesignScreensTitle;

  /// No description provided for @taskDesignScreensSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Design & development • Codex Core'**
  String get taskDesignScreensSubtitle;

  /// No description provided for @taskAttendanceTitle.
  ///
  /// In en, this message translates to:
  /// **'Review October attendance reports'**
  String get taskAttendanceTitle;

  /// No description provided for @taskAttendanceSubtitle.
  ///
  /// In en, this message translates to:
  /// **'HR & operations'**
  String get taskAttendanceSubtitle;

  /// No description provided for @taskAuthFlowTitle.
  ///
  /// In en, this message translates to:
  /// **'Update login flow and two-factor auth'**
  String get taskAuthFlowTitle;

  /// No description provided for @taskAuthFlowSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Cloud security & backend'**
  String get taskAuthFlowSubtitle;

  /// No description provided for @taskOnboardingTitle.
  ///
  /// In en, this message translates to:
  /// **'Finish new-hire onboarding checklist'**
  String get taskOnboardingTitle;

  /// No description provided for @taskOnboardingSubtitle.
  ///
  /// In en, this message translates to:
  /// **'People operations'**
  String get taskOnboardingSubtitle;

  /// No description provided for @taskDueToday.
  ///
  /// In en, this message translates to:
  /// **'Today, 4:30 PM'**
  String get taskDueToday;

  /// No description provided for @taskDueTomorrow.
  ///
  /// In en, this message translates to:
  /// **'Tomorrow, 11:00 AM'**
  String get taskDueTomorrow;

  /// No description provided for @taskDueNov15.
  ///
  /// In en, this message translates to:
  /// **'Nov 15'**
  String get taskDueNov15;

  /// No description provided for @taskDueFriday.
  ///
  /// In en, this message translates to:
  /// **'Friday'**
  String get taskDueFriday;

  /// No description provided for @navHome.
  ///
  /// In en, this message translates to:
  /// **'Home'**
  String get navHome;

  /// No description provided for @navTasks.
  ///
  /// In en, this message translates to:
  /// **'My Tasks'**
  String get navTasks;

  /// No description provided for @navAnnouncements.
  ///
  /// In en, this message translates to:
  /// **'Announcements'**
  String get navAnnouncements;

  /// No description provided for @navProfile.
  ///
  /// In en, this message translates to:
  /// **'Profile'**
  String get navProfile;

  /// No description provided for @navEmployees.
  ///
  /// In en, this message translates to:
  /// **'Employees'**
  String get navEmployees;

  /// No description provided for @navSettings.
  ///
  /// In en, this message translates to:
  /// **'Settings'**
  String get navSettings;

  /// No description provided for @greetingMorning.
  ///
  /// In en, this message translates to:
  /// **'Good morning'**
  String get greetingMorning;

  /// No description provided for @greetingAfternoon.
  ///
  /// In en, this message translates to:
  /// **'Good afternoon'**
  String get greetingAfternoon;

  /// No description provided for @greetingEvening.
  ///
  /// In en, this message translates to:
  /// **'Good evening'**
  String get greetingEvening;

  /// No description provided for @jobTitleFallback.
  ///
  /// In en, this message translates to:
  /// **'Team member'**
  String get jobTitleFallback;

  /// No description provided for @statTotalTasks.
  ///
  /// In en, this message translates to:
  /// **'Total'**
  String get statTotalTasks;

  /// No description provided for @statCompleted.
  ///
  /// In en, this message translates to:
  /// **'Done'**
  String get statCompleted;

  /// No description provided for @statInProgress.
  ///
  /// In en, this message translates to:
  /// **'Active'**
  String get statInProgress;

  /// No description provided for @statOverdue.
  ///
  /// In en, this message translates to:
  /// **'Overdue'**
  String get statOverdue;

  /// No description provided for @announcementsTitle.
  ///
  /// In en, this message translates to:
  /// **'Announcements'**
  String get announcementsTitle;

  /// No description provided for @myTasksTitle.
  ///
  /// In en, this message translates to:
  /// **'My Tasks'**
  String get myTasksTitle;

  /// No description provided for @assignedBy.
  ///
  /// In en, this message translates to:
  /// **'Assigned by {name}'**
  String assignedBy(String name);

  /// No description provided for @dueLabel.
  ///
  /// In en, this message translates to:
  /// **'Due {date}'**
  String dueLabel(String date);

  /// No description provided for @taskStatusNew.
  ///
  /// In en, this message translates to:
  /// **'New'**
  String get taskStatusNew;

  /// No description provided for @taskStatusPending.
  ///
  /// In en, this message translates to:
  /// **'Pending'**
  String get taskStatusPending;

  /// No description provided for @taskStatusInProgress.
  ///
  /// In en, this message translates to:
  /// **'In Progress'**
  String get taskStatusInProgress;

  /// No description provided for @taskStatusUnderReview.
  ///
  /// In en, this message translates to:
  /// **'Under Review'**
  String get taskStatusUnderReview;

  /// No description provided for @taskStatusCompleted.
  ///
  /// In en, this message translates to:
  /// **'Completed'**
  String get taskStatusCompleted;

  /// No description provided for @taskStatusOverdue.
  ///
  /// In en, this message translates to:
  /// **'Overdue'**
  String get taskStatusOverdue;

  /// No description provided for @filterNew.
  ///
  /// In en, this message translates to:
  /// **'New'**
  String get filterNew;

  /// No description provided for @sendForReview.
  ///
  /// In en, this message translates to:
  /// **'Send for review'**
  String get sendForReview;

  /// No description provided for @addNote.
  ///
  /// In en, this message translates to:
  /// **'Add note'**
  String get addNote;

  /// No description provided for @noteHint.
  ///
  /// In en, this message translates to:
  /// **'Write a progress note'**
  String get noteHint;

  /// No description provided for @saveNote.
  ///
  /// In en, this message translates to:
  /// **'Save note'**
  String get saveNote;

  /// No description provided for @taskDetailsTitle.
  ///
  /// In en, this message translates to:
  /// **'Task details'**
  String get taskDetailsTitle;

  /// No description provided for @updateStatus.
  ///
  /// In en, this message translates to:
  /// **'Update status'**
  String get updateStatus;

  /// No description provided for @emptyTasks.
  ///
  /// In en, this message translates to:
  /// **'No tasks in this filter yet.'**
  String get emptyTasks;

  /// No description provided for @emptyAnnouncements.
  ///
  /// In en, this message translates to:
  /// **'No announcements for your department.'**
  String get emptyAnnouncements;

  /// No description provided for @profileTitle.
  ///
  /// In en, this message translates to:
  /// **'Profile'**
  String get profileTitle;

  /// No description provided for @announcementPriorityNormal.
  ///
  /// In en, this message translates to:
  /// **'Normal'**
  String get announcementPriorityNormal;

  /// No description provided for @announcementPriorityHigh.
  ///
  /// In en, this message translates to:
  /// **'High'**
  String get announcementPriorityHigh;

  /// No description provided for @announcementPriorityUrgent.
  ///
  /// In en, this message translates to:
  /// **'Urgent'**
  String get announcementPriorityUrgent;

  /// No description provided for @demoDataNotice.
  ///
  /// In en, this message translates to:
  /// **'Showing demo workspace data.'**
  String get demoDataNotice;

  /// No description provided for @searchTooltip.
  ///
  /// In en, this message translates to:
  /// **'Search'**
  String get searchTooltip;

  /// No description provided for @notificationsTooltip.
  ///
  /// In en, this message translates to:
  /// **'Notifications'**
  String get notificationsTooltip;

  /// No description provided for @comingSoonTab.
  ///
  /// In en, this message translates to:
  /// **'This section will be available soon.'**
  String get comingSoonTab;

  /// No description provided for @openTasksLabel.
  ///
  /// In en, this message translates to:
  /// **'Open tasks'**
  String get openTasksLabel;

  /// No description provided for @completedLabel.
  ///
  /// In en, this message translates to:
  /// **'Done'**
  String get completedLabel;

  /// No description provided for @adsSectionTitle.
  ///
  /// In en, this message translates to:
  /// **'Announcements'**
  String get adsSectionTitle;

  /// No description provided for @tasksSectionTitle.
  ///
  /// In en, this message translates to:
  /// **'Tasks'**
  String get tasksSectionTitle;

  /// No description provided for @seeMore.
  ///
  /// In en, this message translates to:
  /// **'See more'**
  String get seeMore;

  /// No description provided for @addTaskTooltip.
  ///
  /// In en, this message translates to:
  /// **'Add task'**
  String get addTaskTooltip;

  /// No description provided for @signedIn.
  ///
  /// In en, this message translates to:
  /// **'Signed in'**
  String get signedIn;

  /// No description provided for @signOut.
  ///
  /// In en, this message translates to:
  /// **'Sign out'**
  String get signOut;

  /// No description provided for @noActiveSession.
  ///
  /// In en, this message translates to:
  /// **'No active session'**
  String get noActiveSession;

  /// No description provided for @signInToLoadAccount.
  ///
  /// In en, this message translates to:
  /// **'Sign in to load your Laravel account.'**
  String get signInToLoadAccount;

  /// No description provided for @emailNotVerified.
  ///
  /// In en, this message translates to:
  /// **'Email not verified'**
  String get emailNotVerified;

  /// No description provided for @emailVerifiedOn.
  ///
  /// In en, this message translates to:
  /// **'Verified {date}'**
  String emailVerifiedOn(String date);

  /// No description provided for @signupComingSoon.
  ///
  /// In en, this message translates to:
  /// **'Signup will be available soon.'**
  String get signupComingSoon;

  /// No description provided for @toggleThemeTooltip.
  ///
  /// In en, this message translates to:
  /// **'Toggle theme'**
  String get toggleThemeTooltip;

  /// No description provided for @toggleLanguageTooltip.
  ///
  /// In en, this message translates to:
  /// **'Change language'**
  String get toggleLanguageTooltip;

  /// No description provided for @settingsTitle.
  ///
  /// In en, this message translates to:
  /// **'Settings'**
  String get settingsTitle;

  /// No description provided for @settingsAppearance.
  ///
  /// In en, this message translates to:
  /// **'Appearance'**
  String get settingsAppearance;

  /// No description provided for @settingsLanguage.
  ///
  /// In en, this message translates to:
  /// **'Language'**
  String get settingsLanguage;

  /// No description provided for @darkModeLabel.
  ///
  /// In en, this message translates to:
  /// **'Dark mode'**
  String get darkModeLabel;

  /// No description provided for @themeLight.
  ///
  /// In en, this message translates to:
  /// **'Light'**
  String get themeLight;

  /// No description provided for @themeDark.
  ///
  /// In en, this message translates to:
  /// **'Dark'**
  String get themeDark;

  /// No description provided for @themeSystem.
  ///
  /// In en, this message translates to:
  /// **'System'**
  String get themeSystem;

  /// No description provided for @languageEnglishLabel.
  ///
  /// In en, this message translates to:
  /// **'English'**
  String get languageEnglishLabel;

  /// No description provided for @quickActionsTitle.
  ///
  /// In en, this message translates to:
  /// **'Quick actions'**
  String get quickActionsTitle;

  /// No description provided for @actionAssignTask.
  ///
  /// In en, this message translates to:
  /// **'Assign task'**
  String get actionAssignTask;

  /// No description provided for @actionCreateAnnouncement.
  ///
  /// In en, this message translates to:
  /// **'Create announcement'**
  String get actionCreateAnnouncement;

  /// No description provided for @actionRequestAssistance.
  ///
  /// In en, this message translates to:
  /// **'Request assistance'**
  String get actionRequestAssistance;

  /// No description provided for @actionReviewTasks.
  ///
  /// In en, this message translates to:
  /// **'Review tasks'**
  String get actionReviewTasks;

  /// No description provided for @actionDailyReports.
  ///
  /// In en, this message translates to:
  /// **'Daily reports'**
  String get actionDailyReports;

  /// No description provided for @taskStatusAccepted.
  ///
  /// In en, this message translates to:
  /// **'Accepted'**
  String get taskStatusAccepted;

  /// No description provided for @taskStatusBlocked.
  ///
  /// In en, this message translates to:
  /// **'Blocked'**
  String get taskStatusBlocked;

  /// No description provided for @taskStatusRejected.
  ///
  /// In en, this message translates to:
  /// **'Rejected'**
  String get taskStatusRejected;

  /// No description provided for @taskStatusReturned.
  ///
  /// In en, this message translates to:
  /// **'Returned'**
  String get taskStatusReturned;

  /// No description provided for @taskStatusPendingAcceptance.
  ///
  /// In en, this message translates to:
  /// **'Pending acceptance'**
  String get taskStatusPendingAcceptance;

  /// No description provided for @acceptTask.
  ///
  /// In en, this message translates to:
  /// **'Accept'**
  String get acceptTask;

  /// No description provided for @rejectTask.
  ///
  /// In en, this message translates to:
  /// **'Reject'**
  String get rejectTask;

  /// No description provided for @blockTask.
  ///
  /// In en, this message translates to:
  /// **'Mark blocked'**
  String get blockTask;

  /// No description provided for @completeTask.
  ///
  /// In en, this message translates to:
  /// **'Complete'**
  String get completeTask;

  /// No description provided for @returnTask.
  ///
  /// In en, this message translates to:
  /// **'Return to employee'**
  String get returnTask;

  /// No description provided for @approveTask.
  ///
  /// In en, this message translates to:
  /// **'Approve'**
  String get approveTask;

  /// No description provided for @rejectReasonLabel.
  ///
  /// In en, this message translates to:
  /// **'Rejection reason'**
  String get rejectReasonLabel;

  /// No description provided for @blockReasonLabel.
  ///
  /// In en, this message translates to:
  /// **'Block reason'**
  String get blockReasonLabel;

  /// No description provided for @completionNoteLabel.
  ///
  /// In en, this message translates to:
  /// **'What was completed?'**
  String get completionNoteLabel;

  /// No description provided for @reasonRequired.
  ///
  /// In en, this message translates to:
  /// **'Please provide a reason.'**
  String get reasonRequired;

  /// No description provided for @assignTaskTitle.
  ///
  /// In en, this message translates to:
  /// **'Assign task'**
  String get assignTaskTitle;

  /// No description provided for @taskTitleLabel.
  ///
  /// In en, this message translates to:
  /// **'Task title'**
  String get taskTitleLabel;

  /// No description provided for @taskDescriptionLabel.
  ///
  /// In en, this message translates to:
  /// **'Description'**
  String get taskDescriptionLabel;

  /// No description provided for @selectEmployee.
  ///
  /// In en, this message translates to:
  /// **'Select employee'**
  String get selectEmployee;

  /// No description provided for @dueDateLabel.
  ///
  /// In en, this message translates to:
  /// **'Due date'**
  String get dueDateLabel;

  /// No description provided for @submitAction.
  ///
  /// In en, this message translates to:
  /// **'Submit'**
  String get submitAction;

  /// No description provided for @createAnnouncementTitle.
  ///
  /// In en, this message translates to:
  /// **'New announcement'**
  String get createAnnouncementTitle;

  /// No description provided for @announcementTitleLabel.
  ///
  /// In en, this message translates to:
  /// **'Title'**
  String get announcementTitleLabel;

  /// No description provided for @announcementBodyLabel.
  ///
  /// In en, this message translates to:
  /// **'Content'**
  String get announcementBodyLabel;

  /// No description provided for @attachImageOptional.
  ///
  /// In en, this message translates to:
  /// **'Attach image (optional)'**
  String get attachImageOptional;

  /// No description provided for @publishAnnouncement.
  ///
  /// In en, this message translates to:
  /// **'Publish'**
  String get publishAnnouncement;

  /// No description provided for @assistanceTitle.
  ///
  /// In en, this message translates to:
  /// **'Request assistance'**
  String get assistanceTitle;

  /// No description provided for @targetDepartment.
  ///
  /// In en, this message translates to:
  /// **'Target department'**
  String get targetDepartment;

  /// No description provided for @assistanceDetails.
  ///
  /// In en, this message translates to:
  /// **'Request details'**
  String get assistanceDetails;

  /// No description provided for @sendRequest.
  ///
  /// In en, this message translates to:
  /// **'Send request'**
  String get sendRequest;

  /// No description provided for @reviewQueueTitle.
  ///
  /// In en, this message translates to:
  /// **'Review queue'**
  String get reviewQueueTitle;

  /// No description provided for @dailyReportAction.
  ///
  /// In en, this message translates to:
  /// **'Daily report'**
  String get dailyReportAction;

  /// No description provided for @dailyReportTitle.
  ///
  /// In en, this message translates to:
  /// **'Daily work report'**
  String get dailyReportTitle;

  /// No description provided for @dailySummaryLabel.
  ///
  /// In en, this message translates to:
  /// **'Daily summary'**
  String get dailySummaryLabel;

  /// No description provided for @reportTaskWork.
  ///
  /// In en, this message translates to:
  /// **'What did you do?'**
  String get reportTaskWork;

  /// No description provided for @reportTaskIssues.
  ///
  /// In en, this message translates to:
  /// **'Any blockers?'**
  String get reportTaskIssues;

  /// No description provided for @submitReport.
  ///
  /// In en, this message translates to:
  /// **'Submit report'**
  String get submitReport;

  /// No description provided for @dailyReportsTitle.
  ///
  /// In en, this message translates to:
  /// **'Daily reports'**
  String get dailyReportsTitle;

  /// No description provided for @reportReviewed.
  ///
  /// In en, this message translates to:
  /// **'Reviewed'**
  String get reportReviewed;

  /// No description provided for @markReviewed.
  ///
  /// In en, this message translates to:
  /// **'Mark as reviewed'**
  String get markReviewed;

  /// No description provided for @managerComment.
  ///
  /// In en, this message translates to:
  /// **'Manager comment'**
  String get managerComment;

  /// No description provided for @emptyReports.
  ///
  /// In en, this message translates to:
  /// **'No reports yet.'**
  String get emptyReports;

  /// No description provided for @notificationsTitle.
  ///
  /// In en, this message translates to:
  /// **'Notifications'**
  String get notificationsTitle;

  /// No description provided for @emptyNotifications.
  ///
  /// In en, this message translates to:
  /// **'No notifications.'**
  String get emptyNotifications;

  /// No description provided for @saveAction.
  ///
  /// In en, this message translates to:
  /// **'Save'**
  String get saveAction;

  /// No description provided for @cancelAction.
  ///
  /// In en, this message translates to:
  /// **'Cancel'**
  String get cancelAction;

  /// No description provided for @heroDeptTasksTitle.
  ///
  /// In en, this message translates to:
  /// **'Department task management'**
  String get heroDeptTasksTitle;

  /// No description provided for @heroDeptTasksSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Distribute and follow up on employee tasks.'**
  String get heroDeptTasksSubtitle;

  /// No description provided for @heroCompanyTitle.
  ///
  /// In en, this message translates to:
  /// **'Company-wide overview'**
  String get heroCompanyTitle;

  /// No description provided for @heroCompanySubtitle.
  ///
  /// In en, this message translates to:
  /// **'Monitor departments, tasks, and performance.'**
  String get heroCompanySubtitle;

  /// No description provided for @heroMyTasksTitle.
  ///
  /// In en, this message translates to:
  /// **'My tasks'**
  String get heroMyTasksTitle;

  /// No description provided for @heroMyTasksSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Accept, update, and complete your assigned work.'**
  String get heroMyTasksSubtitle;

  /// No description provided for @gridAssignTask.
  ///
  /// In en, this message translates to:
  /// **'Assign task'**
  String get gridAssignTask;

  /// No description provided for @gridDeptTasks.
  ///
  /// In en, this message translates to:
  /// **'Dept. tasks'**
  String get gridDeptTasks;

  /// No description provided for @gridEmployees.
  ///
  /// In en, this message translates to:
  /// **'Employees'**
  String get gridEmployees;

  /// No description provided for @gridAssistance.
  ///
  /// In en, this message translates to:
  /// **'Assistance'**
  String get gridAssistance;

  /// No description provided for @gridReports.
  ///
  /// In en, this message translates to:
  /// **'Reports'**
  String get gridReports;

  /// No description provided for @gridAnnouncements.
  ///
  /// In en, this message translates to:
  /// **'Announcements'**
  String get gridAnnouncements;

  /// No description provided for @gridDepartments.
  ///
  /// In en, this message translates to:
  /// **'Departments'**
  String get gridDepartments;

  /// No description provided for @gridAllTasks.
  ///
  /// In en, this message translates to:
  /// **'All tasks'**
  String get gridAllTasks;

  /// No description provided for @gridDailyReport.
  ///
  /// In en, this message translates to:
  /// **'Daily report'**
  String get gridDailyReport;

  /// No description provided for @gridMyTasks.
  ///
  /// In en, this message translates to:
  /// **'My tasks'**
  String get gridMyTasks;

  /// No description provided for @quickStatsTitle.
  ///
  /// In en, this message translates to:
  /// **'Quick statistics'**
  String get quickStatsTitle;

  /// No description provided for @completionRate.
  ///
  /// In en, this message translates to:
  /// **'Completion rate'**
  String get completionRate;

  /// No description provided for @statTotalTasksLabel.
  ///
  /// In en, this message translates to:
  /// **'Total tasks'**
  String get statTotalTasksLabel;

  /// No description provided for @statInProgressLabel.
  ///
  /// In en, this message translates to:
  /// **'In progress'**
  String get statInProgressLabel;

  /// No description provided for @statStalledLabel.
  ///
  /// In en, this message translates to:
  /// **'Stalled'**
  String get statStalledLabel;

  /// No description provided for @readOnlyBadge.
  ///
  /// In en, this message translates to:
  /// **'View only'**
  String get readOnlyBadge;

  /// No description provided for @departmentsOverviewTitle.
  ///
  /// In en, this message translates to:
  /// **'Departments'**
  String get departmentsOverviewTitle;

  /// No description provided for @codexTaskFlow.
  ///
  /// In en, this message translates to:
  /// **'CODEX Task Flow'**
  String get codexTaskFlow;

  /// No description provided for @taskTimelineTitle.
  ///
  /// In en, this message translates to:
  /// **'Task timeline'**
  String get taskTimelineTitle;

  /// No description provided for @liveFollowing.
  ///
  /// In en, this message translates to:
  /// **'Live • In follow-up'**
  String get liveFollowing;

  /// No description provided for @hoursRemaining.
  ///
  /// In en, this message translates to:
  /// **'{hours} hours left'**
  String hoursRemaining(int hours);

  /// No description provided for @timeRemainingSoon.
  ///
  /// In en, this message translates to:
  /// **'Due soon'**
  String get timeRemainingSoon;

  /// No description provided for @timeRemainingOverdue.
  ///
  /// In en, this message translates to:
  /// **'Overdue'**
  String get timeRemainingOverdue;

  /// No description provided for @progressDonePercent.
  ///
  /// In en, this message translates to:
  /// **'{percent}% done'**
  String progressDonePercent(int percent);

  /// No description provided for @currentStageBadge.
  ///
  /// In en, this message translates to:
  /// **'Current stage'**
  String get currentStageBadge;

  /// No description provided for @stageCompletedBadge.
  ///
  /// In en, this message translates to:
  /// **'Completed'**
  String get stageCompletedBadge;

  /// No description provided for @stageSoon.
  ///
  /// In en, this message translates to:
  /// **'Soon'**
  String get stageSoon;

  /// No description provided for @stageResume.
  ///
  /// In en, this message translates to:
  /// **'Resume'**
  String get stageResume;

  /// No description provided for @stageStumble.
  ///
  /// In en, this message translates to:
  /// **'Temporary block'**
  String get stageStumble;

  /// No description provided for @quickNoteLabel.
  ///
  /// In en, this message translates to:
  /// **'Quick note'**
  String get quickNoteLabel;

  /// No description provided for @quickNoteHint.
  ///
  /// In en, this message translates to:
  /// **'Add a comment or log an update...'**
  String get quickNoteHint;

  /// No description provided for @sendNoteAction.
  ///
  /// In en, this message translates to:
  /// **'Send'**
  String get sendNoteAction;

  /// No description provided for @acceptAndContinue.
  ///
  /// In en, this message translates to:
  /// **'Accept & continue'**
  String get acceptAndContinue;

  /// No description provided for @stumbleOrReject.
  ///
  /// In en, this message translates to:
  /// **'Block / Reject'**
  String get stumbleOrReject;

  /// No description provided for @assigneeLabel.
  ///
  /// In en, this message translates to:
  /// **'Assignee'**
  String get assigneeLabel;

  /// No description provided for @loggedInHistory.
  ///
  /// In en, this message translates to:
  /// **'Logged in history'**
  String get loggedInHistory;

  /// No description provided for @byActorName.
  ///
  /// In en, this message translates to:
  /// **'By: {name}'**
  String byActorName(String name);

  /// No description provided for @updatedNow.
  ///
  /// In en, this message translates to:
  /// **'Updated now'**
  String get updatedNow;

  /// No description provided for @priorityBadge.
  ///
  /// In en, this message translates to:
  /// **'{level} priority'**
  String priorityBadge(String level);

  /// No description provided for @taskUnavailable.
  ///
  /// In en, this message translates to:
  /// **'Task unavailable'**
  String get taskUnavailable;

  /// No description provided for @tapToPreview.
  ///
  /// In en, this message translates to:
  /// **'Tap to preview'**
  String get tapToPreview;

  /// No description provided for @newTaskIncoming.
  ///
  /// In en, this message translates to:
  /// **'New task incoming'**
  String get newTaskIncoming;

  /// No description provided for @swipeToAcceptTask.
  ///
  /// In en, this message translates to:
  /// **'Swipe to Accept Task'**
  String get swipeToAcceptTask;

  /// No description provided for @taskAcceptedFeedback.
  ///
  /// In en, this message translates to:
  /// **'Accepted!'**
  String get taskAcceptedFeedback;

  /// No description provided for @declineTaskAction.
  ///
  /// In en, this message translates to:
  /// **'Decline Task'**
  String get declineTaskAction;

  /// No description provided for @declineTaskReasonTitle.
  ///
  /// In en, this message translates to:
  /// **'Decline Task Reason'**
  String get declineTaskReasonTitle;

  /// No description provided for @declineTaskReasonSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Select why you cannot take this task'**
  String get declineTaskReasonSubtitle;

  /// No description provided for @declineReasonCapacity.
  ///
  /// In en, this message translates to:
  /// **'Capacity Full'**
  String get declineReasonCapacity;

  /// No description provided for @declineReasonCapacityDesc.
  ///
  /// In en, this message translates to:
  /// **'Currently handling maximum assigned tasks for this sprint'**
  String get declineReasonCapacityDesc;

  /// No description provided for @declineReasonMeeting.
  ///
  /// In en, this message translates to:
  /// **'In Another Meeting'**
  String get declineReasonMeeting;

  /// No description provided for @declineReasonMeetingDesc.
  ///
  /// In en, this message translates to:
  /// **'Currently in scheduled sprint ceremony or urgent client review'**
  String get declineReasonMeetingDesc;

  /// No description provided for @declineReasonMismatch.
  ///
  /// In en, this message translates to:
  /// **'Technical Mismatch'**
  String get declineReasonMismatch;

  /// No description provided for @declineReasonMismatchDesc.
  ///
  /// In en, this message translates to:
  /// **'Task requires specialized tech stack or architecture lead sign-off'**
  String get declineReasonMismatchDesc;

  /// No description provided for @declineReasonConflict.
  ///
  /// In en, this message translates to:
  /// **'Urgent Priority Conflict'**
  String get declineReasonConflict;

  /// No description provided for @declineReasonConflictDesc.
  ///
  /// In en, this message translates to:
  /// **'Resolving live production bug or high-severity blocker'**
  String get declineReasonConflictDesc;

  /// No description provided for @declineReasonOther.
  ///
  /// In en, this message translates to:
  /// **'Other'**
  String get declineReasonOther;

  /// No description provided for @declineReasonOtherHint.
  ///
  /// In en, this message translates to:
  /// **'Add optional note for dispatch lead'**
  String get declineReasonOtherHint;

  /// No description provided for @confirmDeclineTask.
  ///
  /// In en, this message translates to:
  /// **'Confirm & Decline Task'**
  String get confirmDeclineTask;

  /// No description provided for @keepTaskAction.
  ///
  /// In en, this message translates to:
  /// **'Keep Task'**
  String get keepTaskAction;

  /// No description provided for @assignedByLabel.
  ///
  /// In en, this message translates to:
  /// **'Assigned by {role}'**
  String assignedByLabel(String role);

  /// No description provided for @verifiedBadge.
  ///
  /// In en, this message translates to:
  /// **'Verified'**
  String get verifiedBadge;

  /// No description provided for @dueLabelWithValue.
  ///
  /// In en, this message translates to:
  /// **'Due: {value}'**
  String dueLabelWithValue(String value);

  /// No description provided for @dueTodayAt.
  ///
  /// In en, this message translates to:
  /// **'Today, {time}'**
  String dueTodayAt(String time);

  /// No description provided for @priorityHighBadge.
  ///
  /// In en, this message translates to:
  /// **'High Priority'**
  String get priorityHighBadge;

  /// No description provided for @priorityMediumBadge.
  ///
  /// In en, this message translates to:
  /// **'Medium Priority'**
  String get priorityMediumBadge;

  /// No description provided for @priorityLowBadge.
  ///
  /// In en, this message translates to:
  /// **'Low Priority'**
  String get priorityLowBadge;

  /// No description provided for @estimateHoursChip.
  ///
  /// In en, this message translates to:
  /// **'Est: {value}'**
  String estimateHoursChip(String value);

  /// No description provided for @kpiPointsChip.
  ///
  /// In en, this message translates to:
  /// **'+{points} KPI Pts'**
  String kpiPointsChip(int points);

  /// No description provided for @incomingTaskTimedOut.
  ///
  /// In en, this message translates to:
  /// **'Response window ended'**
  String get incomingTaskTimedOut;

  /// No description provided for @simulateIncomingTask.
  ///
  /// In en, this message translates to:
  /// **'Simulate Incoming Task'**
  String get simulateIncomingTask;

  /// No description provided for @incomingTaskAcceptedSnack.
  ///
  /// In en, this message translates to:
  /// **'Task accepted'**
  String get incomingTaskAcceptedSnack;

  /// No description provided for @incomingTaskDeclinedSnack.
  ///
  /// In en, this message translates to:
  /// **'Task declined'**
  String get incomingTaskDeclinedSnack;

  /// No description provided for @calendarTitle.
  ///
  /// In en, this message translates to:
  /// **'Calendar'**
  String get calendarTitle;

  /// No description provided for @calendarSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Track tasks and appointments by date'**
  String get calendarSubtitle;

  /// No description provided for @calendarToday.
  ///
  /// In en, this message translates to:
  /// **'Today'**
  String get calendarToday;

  /// No description provided for @calendarViewMonth.
  ///
  /// In en, this message translates to:
  /// **'Month'**
  String get calendarViewMonth;

  /// No description provided for @calendarViewWeek.
  ///
  /// In en, this message translates to:
  /// **'Week'**
  String get calendarViewWeek;

  /// No description provided for @calendarViewDay.
  ///
  /// In en, this message translates to:
  /// **'Day'**
  String get calendarViewDay;

  /// No description provided for @calendarDaySchedule.
  ///
  /// In en, this message translates to:
  /// **'Today\'s schedule'**
  String get calendarDaySchedule;

  /// No description provided for @calendarEmptyDay.
  ///
  /// In en, this message translates to:
  /// **'No tasks or appointments for this day'**
  String get calendarEmptyDay;

  /// No description provided for @calendarFilterDepartment.
  ///
  /// In en, this message translates to:
  /// **'Department'**
  String get calendarFilterDepartment;

  /// No description provided for @calendarFilterEmployee.
  ///
  /// In en, this message translates to:
  /// **'Employee'**
  String get calendarFilterEmployee;

  /// No description provided for @calendarFilterStatus.
  ///
  /// In en, this message translates to:
  /// **'Status'**
  String get calendarFilterStatus;

  /// No description provided for @calendarFilterType.
  ///
  /// In en, this message translates to:
  /// **'Event type'**
  String get calendarFilterType;

  /// No description provided for @calendarTypeTask.
  ///
  /// In en, this message translates to:
  /// **'Task'**
  String get calendarTypeTask;

  /// No description provided for @calendarTypeMeeting.
  ///
  /// In en, this message translates to:
  /// **'Meeting'**
  String get calendarTypeMeeting;

  /// No description provided for @calendarTypeAppointment.
  ///
  /// In en, this message translates to:
  /// **'Appointment'**
  String get calendarTypeAppointment;

  /// No description provided for @calendarStatusMeeting.
  ///
  /// In en, this message translates to:
  /// **'Meeting'**
  String get calendarStatusMeeting;

  /// No description provided for @calendarAddComingSoon.
  ///
  /// In en, this message translates to:
  /// **'Add event coming soon'**
  String get calendarAddComingSoon;

  /// No description provided for @calendarOpenAction.
  ///
  /// In en, this message translates to:
  /// **'Calendar'**
  String get calendarOpenAction;

  /// No description provided for @calendarItemsCount.
  ///
  /// In en, this message translates to:
  /// **'{count} scheduled'**
  String calendarItemsCount(int count);

  /// No description provided for @myProfileAction.
  ///
  /// In en, this message translates to:
  /// **'My Profile'**
  String get myProfileAction;

  /// No description provided for @myProfileSubtitle.
  ///
  /// In en, this message translates to:
  /// **'View and update your name and photo'**
  String get myProfileSubtitle;

  /// No description provided for @profileEditableSection.
  ///
  /// In en, this message translates to:
  /// **'Editable details'**
  String get profileEditableSection;

  /// No description provided for @profileReadonlySection.
  ///
  /// In en, this message translates to:
  /// **'Account details'**
  String get profileReadonlySection;

  /// No description provided for @profileFullName.
  ///
  /// In en, this message translates to:
  /// **'Full name'**
  String get profileFullName;

  /// No description provided for @profilePictureLabel.
  ///
  /// In en, this message translates to:
  /// **'Profile picture'**
  String get profilePictureLabel;

  /// No description provided for @profilePictureHint.
  ///
  /// In en, this message translates to:
  /// **'Tap the camera icon to change your photo'**
  String get profilePictureHint;

  /// No description provided for @profileEditAction.
  ///
  /// In en, this message translates to:
  /// **'Edit profile'**
  String get profileEditAction;

  /// No description provided for @profileSaveChanges.
  ///
  /// In en, this message translates to:
  /// **'Save changes'**
  String get profileSaveChanges;

  /// No description provided for @profileNameRequired.
  ///
  /// In en, this message translates to:
  /// **'Full name is required.'**
  String get profileNameRequired;

  /// No description provided for @profileSaveSuccess.
  ///
  /// In en, this message translates to:
  /// **'Profile updated successfully.'**
  String get profileSaveSuccess;

  /// No description provided for @profileSaveFailed.
  ///
  /// In en, this message translates to:
  /// **'Could not save profile changes.'**
  String get profileSaveFailed;

  /// No description provided for @profilePickGallery.
  ///
  /// In en, this message translates to:
  /// **'Choose from gallery'**
  String get profilePickGallery;

  /// No description provided for @profilePickCamera.
  ///
  /// In en, this message translates to:
  /// **'Take a photo'**
  String get profilePickCamera;

  /// No description provided for @profileImagePickFailed.
  ///
  /// In en, this message translates to:
  /// **'Could not open the image picker.'**
  String get profileImagePickFailed;

  /// No description provided for @profileUsername.
  ///
  /// In en, this message translates to:
  /// **'Username'**
  String get profileUsername;

  /// No description provided for @profileJobTitle.
  ///
  /// In en, this message translates to:
  /// **'Job title'**
  String get profileJobTitle;

  /// No description provided for @profileDepartment.
  ///
  /// In en, this message translates to:
  /// **'Department'**
  String get profileDepartment;

  /// No description provided for @profileRole.
  ///
  /// In en, this message translates to:
  /// **'Role'**
  String get profileRole;

  /// No description provided for @profileValueUnavailable.
  ///
  /// In en, this message translates to:
  /// **'Not available'**
  String get profileValueUnavailable;

  /// No description provided for @accountSectionTitle.
  ///
  /// In en, this message translates to:
  /// **'Account'**
  String get accountSectionTitle;

  /// No description provided for @logoutCardTitle.
  ///
  /// In en, this message translates to:
  /// **'Sign out'**
  String get logoutCardTitle;

  /// No description provided for @logoutCardSubtitle.
  ///
  /// In en, this message translates to:
  /// **'End the current work session and save your data'**
  String get logoutCardSubtitle;

  /// No description provided for @logoutSecureBadge.
  ///
  /// In en, this message translates to:
  /// **'Secure sign-out'**
  String get logoutSecureBadge;

  /// No description provided for @logoutDialogPrompt.
  ///
  /// In en, this message translates to:
  /// **'Close your CODEX session safely?'**
  String get logoutDialogPrompt;

  /// No description provided for @logoutScreenSyncing.
  ///
  /// In en, this message translates to:
  /// **'Saving and syncing tasks...'**
  String get logoutScreenSyncing;

  /// No description provided for @logoutSigningOutSafely.
  ///
  /// In en, this message translates to:
  /// **'Signing out securely...'**
  String get logoutSigningOutSafely;

  /// No description provided for @logoutFarewell.
  ///
  /// In en, this message translates to:
  /// **'Goodbye, {name}!'**
  String logoutFarewell(String name);

  /// No description provided for @logoutPleaseWait.
  ///
  /// In en, this message translates to:
  /// **'Please wait...'**
  String get logoutPleaseWait;
}

class _AppLocalizationsDelegate
    extends LocalizationsDelegate<AppLocalizations> {
  const _AppLocalizationsDelegate();

  @override
  Future<AppLocalizations> load(Locale locale) {
    return SynchronousFuture<AppLocalizations>(lookupAppLocalizations(locale));
  }

  @override
  bool isSupported(Locale locale) =>
      <String>['ar', 'en'].contains(locale.languageCode);

  @override
  bool shouldReload(_AppLocalizationsDelegate old) => false;
}

AppLocalizations lookupAppLocalizations(Locale locale) {
  // Lookup logic when only language code is specified.
  switch (locale.languageCode) {
    case 'ar':
      return AppLocalizationsAr();
    case 'en':
      return AppLocalizationsEn();
  }

  throw FlutterError(
    'AppLocalizations.delegate failed to load unsupported locale "$locale". This is likely '
    'an issue with the localizations generation tool. Please file an issue '
    'on GitHub with a reproducible sample app and the gen-l10n configuration '
    'that was used.',
  );
}
