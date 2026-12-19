// ignore: unused_import
import 'package:intl/intl.dart' as intl;

import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for English (`en`).
class AppLocalizationsEn extends AppLocalizations {
  AppLocalizationsEn([String locale = 'en']) : super(locale);

  @override
  String get appName => 'Codex';

  @override
  String get languageEnglish => 'English';

  @override
  String get languageArabic => 'Arabic';

  @override
  String get welcomeTitle => 'Welcome to Codex!';

  @override
  String get welcomeSubtitle =>
      'The smart workspace for streamlining tasks, team collaboration, and employee management.';

  @override
  String get accessYourAccount => 'Access Your Account';

  @override
  String get dontHaveAccount => 'Don\'t have an account?';

  @override
  String get signup => 'Signup';

  @override
  String get streamlineWorkflow => 'STREAMLINE YOUR WORKFLOW';

  @override
  String get collaborateCaption => 'Collaborate, Manage, and Grow Together.';

  @override
  String get signInTitle => 'Sign in';

  @override
  String get welcomeBack => 'Welcome back';

  @override
  String get enterCredentials =>
      'Enter your credentials to access your workspace';

  @override
  String get emailLabel => 'Email';

  @override
  String get emailOrPhoneLabel => 'Email, phone, or username';

  @override
  String get emailOrPhoneHint => 'name@company.com, phone, or username';

  @override
  String get phoneLabel => 'Phone number';

  @override
  String get passwordLabel => 'Password';

  @override
  String get passwordHint => 'Enter password';

  @override
  String get forgotPassword => 'Forgot?';

  @override
  String get rememberDevice => 'Remember this device';

  @override
  String get signInAction => 'Sign in';

  @override
  String get loginAction => 'Login';

  @override
  String get loginActionAr => 'تسجيل الدخول';

  @override
  String get letsStart => 'Let\'s Start';

  @override
  String get letsConnectTitle => 'Let\'s connect with each other';

  @override
  String get letsConnectSubtitle =>
      'Sign in to manage your workspace, collaborate with your team, and keep every task moving.';

  @override
  String get continueWith => 'Or continue with';

  @override
  String get googleSignIn => 'Google';

  @override
  String get appleSignIn => 'Apple';

  @override
  String get biometricSignIn => 'Biometric';

  @override
  String get newToCodex => 'New to Codex?';

  @override
  String get createAccount => 'Create account';

  @override
  String get noCredentialsContactAdmin =>
      'Don\'t have login details? Contact your company admin.';

  @override
  String get demoLoginTitle => 'Demo accounts (development only)';

  @override
  String get demoLoginSubtitle => 'Local session — not real authentication.';

  @override
  String get demoSessionBanner => 'Demo session — development only';

  @override
  String get roleGeneralManager => 'General Manager';

  @override
  String get roleDepartmentManager => 'Department Manager';

  @override
  String get roleEmployee => 'Employee';

  @override
  String get navDepartments => 'Departments';

  @override
  String get navReports => 'Reports';

  @override
  String get loginSuccessTitle => 'Welcome back!';

  @override
  String get loginSuccessSubtitle =>
      'Signed in successfully. Opening your dashboard...';

  @override
  String get authenticating => 'Authenticating...';

  @override
  String socialAuthComingSoon(String provider) {
    return '$provider sign-in will be available soon.';
  }

  @override
  String get emailRequired => 'Email is required.';

  @override
  String get emailInvalid => 'Enter a valid email address.';

  @override
  String get phoneRequired => 'Phone number is required.';

  @override
  String get phoneInvalid => 'Enter a valid phone number.';

  @override
  String get identifierRequired => 'Login ID is required.';

  @override
  String get identifierInvalid => 'Enter a valid email, phone, or username.';

  @override
  String get passwordRequired => 'Password is required.';

  @override
  String get passwordTooShort => 'Password must be at least 8 characters.';

  @override
  String get homeTitle => 'Home';

  @override
  String dashboardGreeting(String name) {
    return 'Hello, $name';
  }

  @override
  String get dashboardRoleFallback => 'Team member';

  @override
  String get enterpriseRoleLabel => 'Codex Enterprise • Lead UI/UX';

  @override
  String get weeklyAchievement => 'Weekly progress';

  @override
  String get myTasksTab => 'My tasks';

  @override
  String get teamTab => 'Team';

  @override
  String get projectsTab => 'Projects';

  @override
  String get companyAnnouncement => 'Company announcement';

  @override
  String get urgentThursday => 'Urgent • Thursday';

  @override
  String get thisWeek => 'This week';

  @override
  String get reminder => 'Reminder';

  @override
  String get codexUpdateTitle =>
      'Codex 2.4 release — quarterly performance reviews';

  @override
  String get codexUpdateBody =>
      'Team leads should approve progress reports before end of day on Thursday.';

  @override
  String get handbookTitle => 'Updated employee handbook';

  @override
  String get handbookBody =>
      'Review the latest workplace policies and onboarding checklist.';

  @override
  String get standupTitle => 'Weekly standup reminder';

  @override
  String get standupBody =>
      'Share blockers and priorities with your squad before 10:00 AM.';

  @override
  String get currentTasksTitle => 'Current tasks';

  @override
  String get currentTasksSubtitle => 'Today\'s priority overview';

  @override
  String get viewAll => 'View all';

  @override
  String get filterAll => 'All';

  @override
  String get filterInProgress => 'In progress';

  @override
  String get filterReview => 'For review';

  @override
  String get filterDone => 'Completed';

  @override
  String get priorityHigh => 'High priority';

  @override
  String get priorityMedium => 'Medium';

  @override
  String get priorityLow => 'Low';

  @override
  String get statusInProgress => 'In progress';

  @override
  String get statusReview => 'QA review';

  @override
  String get statusDone => 'Completed';

  @override
  String get progressLabel => 'Progress';

  @override
  String get detailsAction => 'Details';

  @override
  String get taskDesignScreensTitle =>
      'Design task & employee management screens';

  @override
  String get taskDesignScreensSubtitle => 'Design & development • Codex Core';

  @override
  String get taskAttendanceTitle => 'Review October attendance reports';

  @override
  String get taskAttendanceSubtitle => 'HR & operations';

  @override
  String get taskAuthFlowTitle => 'Update login flow and two-factor auth';

  @override
  String get taskAuthFlowSubtitle => 'Cloud security & backend';

  @override
  String get taskOnboardingTitle => 'Finish new-hire onboarding checklist';

  @override
  String get taskOnboardingSubtitle => 'People operations';

  @override
  String get taskDueToday => 'Today, 4:30 PM';

  @override
  String get taskDueTomorrow => 'Tomorrow, 11:00 AM';

  @override
  String get taskDueNov15 => 'Nov 15';

  @override
  String get taskDueFriday => 'Friday';

  @override
  String get navHome => 'Home';

  @override
  String get navTasks => 'My Tasks';

  @override
  String get navAnnouncements => 'Announcements';

  @override
  String get navProfile => 'Profile';

  @override
  String get navEmployees => 'Employees';

  @override
  String get navSettings => 'Settings';

  @override
  String get greetingMorning => 'Good morning';

  @override
  String get greetingAfternoon => 'Good afternoon';

  @override
  String get greetingEvening => 'Good evening';

  @override
  String get jobTitleFallback => 'Team member';

  @override
  String get statTotalTasks => 'Total';

  @override
  String get statCompleted => 'Done';

  @override
  String get statInProgress => 'Active';

  @override
  String get statOverdue => 'Overdue';

  @override
  String get announcementsTitle => 'Announcements';

  @override
  String get myTasksTitle => 'My Tasks';

  @override
  String assignedBy(String name) {
    return 'Assigned by $name';
  }

  @override
  String dueLabel(String date) {
    return 'Due $date';
  }

  @override
  String get taskStatusNew => 'New';

  @override
  String get taskStatusPending => 'Pending';

  @override
  String get taskStatusInProgress => 'In Progress';

  @override
  String get taskStatusUnderReview => 'Under Review';

  @override
  String get taskStatusCompleted => 'Completed';

  @override
  String get taskStatusOverdue => 'Overdue';

  @override
  String get filterNew => 'New';

  @override
  String get sendForReview => 'Send for review';

  @override
  String get addNote => 'Add note';

  @override
  String get noteHint => 'Write a progress note';

  @override
  String get saveNote => 'Save note';

  @override
  String get taskDetailsTitle => 'Task details';

  @override
  String get updateStatus => 'Update status';

  @override
  String get emptyTasks => 'No tasks in this filter yet.';

  @override
  String get emptyAnnouncements => 'No announcements for your department.';

  @override
  String get profileTitle => 'Profile';

  @override
  String get announcementPriorityNormal => 'Normal';

  @override
  String get announcementPriorityHigh => 'High';

  @override
  String get announcementPriorityUrgent => 'Urgent';

  @override
  String get demoDataNotice => 'Showing demo workspace data.';

  @override
  String get searchTooltip => 'Search';

  @override
  String get notificationsTooltip => 'Notifications';

  @override
  String get comingSoonTab => 'This section will be available soon.';

  @override
  String get openTasksLabel => 'Open tasks';

  @override
  String get completedLabel => 'Done';

  @override
  String get adsSectionTitle => 'Announcements';

  @override
  String get tasksSectionTitle => 'Tasks';

  @override
  String get seeMore => 'See more';

  @override
  String get addTaskTooltip => 'Add task';

  @override
  String get signedIn => 'Signed in';

  @override
  String get signOut => 'Sign out';

  @override
  String get noActiveSession => 'No active session';

  @override
  String get signInToLoadAccount => 'Sign in to load your Laravel account.';

  @override
  String get emailNotVerified => 'Email not verified';

  @override
  String emailVerifiedOn(String date) {
    return 'Verified $date';
  }

  @override
  String get signupComingSoon => 'Signup will be available soon.';

  @override
  String get toggleThemeTooltip => 'Toggle theme';

  @override
  String get toggleLanguageTooltip => 'Change language';

  @override
  String get settingsTitle => 'Settings';

  @override
  String get settingsAppearance => 'Appearance';

  @override
  String get settingsLanguage => 'Language';

  @override
  String get darkModeLabel => 'Dark mode';

  @override
  String get themeLight => 'Light';

  @override
  String get themeDark => 'Dark';

  @override
  String get themeSystem => 'System';

  @override
  String get languageEnglishLabel => 'English';

  @override
  String get quickActionsTitle => 'Quick actions';

  @override
  String get actionAssignTask => 'Assign task';

  @override
  String get actionCreateAnnouncement => 'Create announcement';

  @override
  String get actionRequestAssistance => 'Request assistance';

  @override
  String get actionReviewTasks => 'Review tasks';

  @override
  String get actionDailyReports => 'Daily reports';

  @override
  String get taskStatusAccepted => 'Accepted';

  @override
  String get taskStatusBlocked => 'Blocked';

  @override
  String get taskStatusRejected => 'Rejected';

  @override
  String get taskStatusReturned => 'Returned';

  @override
  String get taskStatusPendingAcceptance => 'Pending acceptance';

  @override
  String get acceptTask => 'Accept';

  @override
  String get rejectTask => 'Reject';

  @override
  String get blockTask => 'Mark blocked';

  @override
  String get completeTask => 'Complete';

  @override
  String get returnTask => 'Return to employee';

  @override
  String get approveTask => 'Approve';

  @override
  String get rejectReasonLabel => 'Rejection reason';

  @override
  String get blockReasonLabel => 'Block reason';

  @override
  String get completionNoteLabel => 'What was completed?';

  @override
  String get reasonRequired => 'Please provide a reason.';

  @override
  String get assignTaskTitle => 'Assign task';

  @override
  String get taskTitleLabel => 'Task title';

  @override
  String get taskDescriptionLabel => 'Description';

  @override
  String get selectEmployee => 'Select employee';

  @override
  String get dueDateLabel => 'Due date';

  @override
  String get submitAction => 'Submit';

  @override
  String get createAnnouncementTitle => 'New announcement';

  @override
  String get announcementTitleLabel => 'Title';

  @override
  String get announcementBodyLabel => 'Content';

  @override
  String get attachImageOptional => 'Attach image (optional)';

  @override
  String get publishAnnouncement => 'Publish';

  @override
  String get assistanceTitle => 'Request assistance';

  @override
  String get targetDepartment => 'Target department';

  @override
  String get assistanceDetails => 'Request details';

  @override
  String get sendRequest => 'Send request';

  @override
  String get reviewQueueTitle => 'Review queue';

  @override
  String get dailyReportAction => 'Daily report';

  @override
  String get dailyReportTitle => 'Daily work report';

  @override
  String get dailySummaryLabel => 'Daily summary';

  @override
  String get reportTaskWork => 'What did you do?';

  @override
  String get reportTaskIssues => 'Any blockers?';

  @override
  String get submitReport => 'Submit report';

  @override
  String get dailyReportsTitle => 'Daily reports';

  @override
  String get reportReviewed => 'Reviewed';

  @override
  String get markReviewed => 'Mark as reviewed';

  @override
  String get managerComment => 'Manager comment';

  @override
  String get emptyReports => 'No reports yet.';

  @override
  String get notificationsTitle => 'Notifications';

  @override
  String get emptyNotifications => 'No notifications.';

  @override
  String get saveAction => 'Save';

  @override
  String get cancelAction => 'Cancel';

  @override
  String get heroDeptTasksTitle => 'Department task management';

  @override
  String get heroDeptTasksSubtitle =>
      'Distribute and follow up on employee tasks.';

  @override
  String get heroCompanyTitle => 'Company-wide overview';

  @override
  String get heroCompanySubtitle =>
      'Monitor departments, tasks, and performance.';

  @override
  String get heroMyTasksTitle => 'My tasks';

  @override
  String get heroMyTasksSubtitle =>
      'Accept, update, and complete your assigned work.';

  @override
  String get gridAssignTask => 'Assign task';

  @override
  String get gridDeptTasks => 'Dept. tasks';

  @override
  String get gridEmployees => 'Employees';

  @override
  String get gridAssistance => 'Assistance';

  @override
  String get gridReports => 'Reports';

  @override
  String get gridAnnouncements => 'Announcements';

  @override
  String get gridDepartments => 'Departments';

  @override
  String get gridAllTasks => 'All tasks';

  @override
  String get gridDailyReport => 'Daily report';

  @override
  String get gridMyTasks => 'My tasks';

  @override
  String get quickStatsTitle => 'Quick statistics';

  @override
  String get completionRate => 'Completion rate';

  @override
  String get statTotalTasksLabel => 'Total tasks';

  @override
  String get statInProgressLabel => 'In progress';

  @override
  String get statStalledLabel => 'Stalled';

  @override
  String get readOnlyBadge => 'View only';

  @override
  String get departmentsOverviewTitle => 'Departments';

  @override
  String get codexTaskFlow => 'CODEX Task Flow';

  @override
  String get taskTimelineTitle => 'Task timeline';

  @override
  String get liveFollowing => 'Live • In follow-up';

  @override
  String hoursRemaining(int hours) {
    return '$hours hours left';
  }

  @override
  String get timeRemainingSoon => 'Due soon';

  @override
  String get timeRemainingOverdue => 'Overdue';

  @override
  String progressDonePercent(int percent) {
    return '$percent% done';
  }

  @override
  String get currentStageBadge => 'Current stage';

  @override
  String get stageCompletedBadge => 'Completed';

  @override
  String get stageSoon => 'Soon';

  @override
  String get stageResume => 'Resume';

  @override
  String get stageStumble => 'Temporary block';

  @override
  String get quickNoteLabel => 'Quick note';

  @override
  String get quickNoteHint => 'Add a comment or log an update...';

  @override
  String get sendNoteAction => 'Send';

  @override
  String get acceptAndContinue => 'Accept & continue';

  @override
  String get stumbleOrReject => 'Block / Reject';

  @override
  String get assigneeLabel => 'Assignee';

  @override
  String get loggedInHistory => 'Logged in history';

  @override
  String byActorName(String name) {
    return 'By: $name';
  }

  @override
  String get updatedNow => 'Updated now';

  @override
  String priorityBadge(String level) {
    return '$level priority';
  }

  @override
  String get taskUnavailable => 'Task unavailable';

  @override
  String get tapToPreview => 'Tap to preview';

  @override
  String get newTaskIncoming => 'New task incoming';

  @override
  String get swipeToAcceptTask => 'Swipe to Accept Task';

  @override
  String get taskAcceptedFeedback => 'Accepted!';

  @override
  String get declineTaskAction => 'Decline Task';

  @override
  String get declineTaskReasonTitle => 'Decline Task Reason';

  @override
  String get declineTaskReasonSubtitle =>
      'Select why you cannot take this task';

  @override
  String get declineReasonCapacity => 'Capacity Full';

  @override
  String get declineReasonCapacityDesc =>
      'Currently handling maximum assigned tasks for this sprint';

  @override
  String get declineReasonMeeting => 'In Another Meeting';

  @override
  String get declineReasonMeetingDesc =>
      'Currently in scheduled sprint ceremony or urgent client review';

  @override
  String get declineReasonMismatch => 'Technical Mismatch';

  @override
  String get declineReasonMismatchDesc =>
      'Task requires specialized tech stack or architecture lead sign-off';

  @override
  String get declineReasonConflict => 'Urgent Priority Conflict';

  @override
  String get declineReasonConflictDesc =>
      'Resolving live production bug or high-severity blocker';

  @override
  String get declineReasonOther => 'Other';

  @override
  String get declineReasonOtherHint => 'Add optional note for dispatch lead';

  @override
  String get confirmDeclineTask => 'Confirm & Decline Task';

  @override
  String get keepTaskAction => 'Keep Task';

  @override
  String assignedByLabel(String role) {
    return 'Assigned by $role';
  }

  @override
  String get verifiedBadge => 'Verified';

  @override
  String dueLabelWithValue(String value) {
    return 'Due: $value';
  }

  @override
  String dueTodayAt(String time) {
    return 'Today, $time';
  }

  @override
  String get priorityHighBadge => 'High Priority';

  @override
  String get priorityMediumBadge => 'Medium Priority';

  @override
  String get priorityLowBadge => 'Low Priority';

  @override
  String estimateHoursChip(String value) {
    return 'Est: $value';
  }

  @override
  String kpiPointsChip(int points) {
    return '+$points KPI Pts';
  }

  @override
  String get incomingTaskTimedOut => 'Response window ended';

  @override
  String get simulateIncomingTask => 'Simulate Incoming Task';

  @override
  String get incomingTaskAcceptedSnack => 'Task accepted';

  @override
  String get incomingTaskDeclinedSnack => 'Task declined';

  @override
  String get calendarTitle => 'Calendar';

  @override
  String get calendarSubtitle => 'Track tasks and appointments by date';

  @override
  String get calendarToday => 'Today';

  @override
  String get calendarViewMonth => 'Month';

  @override
  String get calendarViewWeek => 'Week';

  @override
  String get calendarViewDay => 'Day';

  @override
  String get calendarDaySchedule => 'Today\'s schedule';

  @override
  String get calendarEmptyDay => 'No tasks or appointments for this day';

  @override
  String get calendarFilterDepartment => 'Department';

  @override
  String get calendarFilterEmployee => 'Employee';

  @override
  String get calendarFilterStatus => 'Status';

  @override
  String get calendarFilterType => 'Event type';

  @override
  String get calendarTypeTask => 'Task';

  @override
  String get calendarTypeMeeting => 'Meeting';

  @override
  String get calendarTypeAppointment => 'Appointment';

  @override
  String get calendarStatusMeeting => 'Meeting';

  @override
  String get calendarAddComingSoon => 'Add event coming soon';

  @override
  String get calendarOpenAction => 'Calendar';

  @override
  String calendarItemsCount(int count) {
    return '$count scheduled';
  }

  @override
  String get myProfileAction => 'My Profile';

  @override
  String get myProfileSubtitle => 'View and update your name and photo';

  @override
  String get profileEditableSection => 'Editable details';

  @override
  String get profileReadonlySection => 'Account details';

  @override
  String get profileFullName => 'Full name';

  @override
  String get profilePictureLabel => 'Profile picture';

  @override
  String get profilePictureHint => 'Tap the camera icon to change your photo';

  @override
  String get profileEditAction => 'Edit profile';

  @override
  String get profileSaveChanges => 'Save changes';

  @override
  String get profileNameRequired => 'Full name is required.';

  @override
  String get profileSaveSuccess => 'Profile updated successfully.';

  @override
  String get profileSaveFailed => 'Could not save profile changes.';

  @override
  String get profilePickGallery => 'Choose from gallery';

  @override
  String get profilePickCamera => 'Take a photo';

  @override
  String get profileImagePickFailed => 'Could not open the image picker.';

  @override
  String get profileUsername => 'Username';

  @override
  String get profileJobTitle => 'Job title';

  @override
  String get profileDepartment => 'Department';

  @override
  String get profileRole => 'Role';

  @override
  String get profileValueUnavailable => 'Not available';

  @override
  String get accountSectionTitle => 'Account';

  @override
  String get logoutCardTitle => 'Sign out';

  @override
  String get logoutCardSubtitle =>
      'End the current work session and save your data';

  @override
  String get logoutSecureBadge => 'Secure sign-out';

  @override
  String get logoutDialogPrompt => 'Close your CODEX session safely?';

  @override
  String get logoutScreenSyncing => 'Saving and syncing tasks...';

  @override
  String get logoutSigningOutSafely => 'Signing out securely...';

  @override
  String logoutFarewell(String name) {
    return 'Goodbye, $name!';
  }

  @override
  String get logoutPleaseWait => 'Please wait...';
}
