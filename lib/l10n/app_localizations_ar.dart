// ignore: unused_import
import 'package:intl/intl.dart' as intl;

import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for Arabic (`ar`).
class AppLocalizationsAr extends AppLocalizations {
  AppLocalizationsAr([String locale = 'ar']) : super(locale);

  @override
  String get appName => 'Codex';

  @override
  String get languageEnglish => 'English';

  @override
  String get languageArabic => 'العربية';

  @override
  String get welcomeTitle => 'مرحبًا بك في Codex!';

  @override
  String get welcomeSubtitle =>
      'مساحة العمل الذكية لتبسيط المهام والتعاون بين الفرق وإدارة الموظفين.';

  @override
  String get accessYourAccount => 'الوصول إلى حسابك';

  @override
  String get dontHaveAccount => 'ليس لديك حساب؟';

  @override
  String get signup => 'إنشاء حساب';

  @override
  String get streamlineWorkflow => 'بسّط سير عملك';

  @override
  String get collaborateCaption => 'تعاون، أدِر، وانمُ معًا.';

  @override
  String get signInTitle => 'تسجيل الدخول';

  @override
  String get welcomeBack => 'مرحبًا بعودتك';

  @override
  String get enterCredentials => 'أدخل بياناتك للوصول إلى مساحة عملك';

  @override
  String get emailLabel => 'البريد الإلكتروني';

  @override
  String get emailOrPhoneLabel => 'البريد أو الهاتف أو اسم المستخدم';

  @override
  String get emailOrPhoneHint => 'البريد أو الهاتف أو اسم المستخدم';

  @override
  String get phoneLabel => 'رقم الهاتف';

  @override
  String get passwordLabel => 'كلمة المرور';

  @override
  String get passwordHint => 'أدخل كلمة المرور';

  @override
  String get forgotPassword => 'نسيت؟';

  @override
  String get rememberDevice => 'تذكّر هذا الجهاز';

  @override
  String get signInAction => 'تسجيل الدخول';

  @override
  String get loginAction => 'Login';

  @override
  String get loginActionAr => 'تسجيل الدخول';

  @override
  String get letsStart => 'لنبدأ';

  @override
  String get letsConnectTitle => 'لنبقَ على تواصل';

  @override
  String get letsConnectSubtitle =>
      'سجّل الدخول لإدارة مساحة عملك والتعاون مع فريقك ومتابعة كل المهام.';

  @override
  String get continueWith => 'أو المتابعة عبر';

  @override
  String get googleSignIn => 'Google';

  @override
  String get appleSignIn => 'Apple';

  @override
  String get biometricSignIn => 'البصمة';

  @override
  String get newToCodex => 'جديد على Codex؟';

  @override
  String get createAccount => 'إنشاء حساب';

  @override
  String get noCredentialsContactAdmin =>
      'ليس لديك بيانات الدخول؟ تواصل مع إدارة الشركة.';

  @override
  String get demoLoginTitle => 'حسابات تجريبية (للتطوير فقط)';

  @override
  String get demoLoginSubtitle => 'جلسة محلية — ليست مصادقة حقيقية.';

  @override
  String get demoSessionBanner => 'جلسة تجريبية — للتطوير فقط';

  @override
  String get roleGeneralManager => 'المدير العام';

  @override
  String get roleDepartmentManager => 'مدير القسم';

  @override
  String get roleEmployee => 'موظف';

  @override
  String get navDepartments => 'الأقسام';

  @override
  String get navReports => 'التقارير';

  @override
  String get loginSuccessTitle => 'مرحبًا بعودتك!';

  @override
  String get loginSuccessSubtitle => 'تم تسجيل الدخول بنجاح! جاري تحويلك...';

  @override
  String get authenticating => 'جاري التحقق...';

  @override
  String socialAuthComingSoon(String provider) {
    return 'تسجيل الدخول عبر $provider سيتوفر قريبًا.';
  }

  @override
  String get emailRequired => 'البريد الإلكتروني مطلوب.';

  @override
  String get emailInvalid => 'أدخل بريدًا إلكترونيًا صالحًا.';

  @override
  String get phoneRequired => 'رقم الهاتف مطلوب.';

  @override
  String get phoneInvalid => 'أدخل رقم هاتف صالحًا.';

  @override
  String get identifierRequired => 'بيانات الدخول مطلوبة.';

  @override
  String get identifierInvalid => 'أدخل بريداً أو هاتفاً أو اسم مستخدم صالحاً.';

  @override
  String get passwordRequired => 'كلمة المرور مطلوبة.';

  @override
  String get passwordTooShort =>
      'يجب أن تتكون كلمة المرور من 8 أحرف على الأقل.';

  @override
  String get homeTitle => 'الرئيسية';

  @override
  String dashboardGreeting(String name) {
    return 'مرحباً، $name';
  }

  @override
  String get dashboardRoleFallback => 'عضو في الفريق';

  @override
  String get enterpriseRoleLabel => 'Codex Enterprise • Lead UI/UX';

  @override
  String get weeklyAchievement => 'الإنجاز الأسبوعي';

  @override
  String get myTasksTab => 'مهامي';

  @override
  String get teamTab => 'الفريق';

  @override
  String get projectsTab => 'المشاريع';

  @override
  String get companyAnnouncement => 'إعلان الشركة';

  @override
  String get urgentThursday => 'عاجل • موعد الخميس';

  @override
  String get thisWeek => 'هذا الأسبوع';

  @override
  String get reminder => 'تذكير';

  @override
  String get codexUpdateTitle =>
      'إطلاق تحديث نظام Codex 2.4 - مواعيد تقييم الأداء الربعي';

  @override
  String get codexUpdateBody =>
      'يرجى من جميع رؤساء الفرق اعتماد تقارير الإنجاز قبل نهاية الدوام الرسمي ليوم الخميس.';

  @override
  String get handbookTitle => 'تحديث دليل الموظف';

  @override
  String get handbookBody =>
      'راجع أحدث سياسات العمل وقائمة التهيئة للموظفين الجدد.';

  @override
  String get standupTitle => 'تذكير الاجتماع الأسبوعي';

  @override
  String get standupBody =>
      'شارك العوائق والأولويات مع فريقك قبل الساعة 10:00 صباحًا.';

  @override
  String get currentTasksTitle => 'المهام الحالية';

  @override
  String get currentTasksSubtitle => 'نظرة عامة على أولويات اليوم';

  @override
  String get viewAll => 'عرض الكل';

  @override
  String get filterAll => 'الكل';

  @override
  String get filterInProgress => 'قيد التنفيذ';

  @override
  String get filterReview => 'للمراجعة';

  @override
  String get filterDone => 'مكتملة';

  @override
  String get priorityHigh => 'أولوية عالية';

  @override
  String get priorityMedium => 'متوسطة';

  @override
  String get priorityLow => 'منخفضة';

  @override
  String get statusInProgress => 'قيد التنفيذ';

  @override
  String get statusReview => 'للمراجعة';

  @override
  String get statusDone => 'مكتملة';

  @override
  String get progressLabel => 'نسبة التقدم';

  @override
  String get detailsAction => 'التفاصيل';

  @override
  String get taskDesignScreensTitle =>
      'تصميم شاشات نظام إدارة المهام والموظفين';

  @override
  String get taskDesignScreensSubtitle => 'فريق التصميم والتطوير • Codex Core';

  @override
  String get taskAttendanceTitle => 'مراجعة تقارير حضور الموظفين لشهر أكتوبر';

  @override
  String get taskAttendanceSubtitle => 'الموارد البشرية والعمليات';

  @override
  String get taskAuthFlowTitle =>
      'تحديث تدفق تسجيل الدخول والتوثيق الثنائي (2FA)';

  @override
  String get taskAuthFlowSubtitle => 'فريق الأمن السحابي والـ Backend';

  @override
  String get taskOnboardingTitle => 'إنهاء قائمة تهيئة الموظف الجديد';

  @override
  String get taskOnboardingSubtitle => 'عمليات الأفراد';

  @override
  String get taskDueToday => 'اليوم، 4:30 م';

  @override
  String get taskDueTomorrow => 'غداً، 11:00 ص';

  @override
  String get taskDueNov15 => '15 نوفمبر';

  @override
  String get taskDueFriday => 'الجمعة';

  @override
  String get navHome => 'الرئيسية';

  @override
  String get navTasks => 'مهامي';

  @override
  String get navAnnouncements => 'الإعلانات';

  @override
  String get navProfile => 'الملف';

  @override
  String get navEmployees => 'الموظفين';

  @override
  String get navSettings => 'الإعدادات';

  @override
  String get greetingMorning => 'صباح الخير';

  @override
  String get greetingAfternoon => 'مساء الخير';

  @override
  String get greetingEvening => 'مساء الخير';

  @override
  String get jobTitleFallback => 'عضو في الفريق';

  @override
  String get statTotalTasks => 'الإجمالي';

  @override
  String get statCompleted => 'مكتملة';

  @override
  String get statInProgress => 'نشطة';

  @override
  String get statOverdue => 'متأخرة';

  @override
  String get announcementsTitle => 'الإعلانات';

  @override
  String get myTasksTitle => 'مهامي';

  @override
  String assignedBy(String name) {
    return 'أسندها $name';
  }

  @override
  String dueLabel(String date) {
    return 'الاستحقاق $date';
  }

  @override
  String get taskStatusNew => 'جديدة';

  @override
  String get taskStatusPending => 'بانتظار';

  @override
  String get taskStatusInProgress => 'قيد التنفيذ';

  @override
  String get taskStatusUnderReview => 'بانتظار المراجعة';

  @override
  String get taskStatusCompleted => 'مكتملة';

  @override
  String get taskStatusOverdue => 'متأخرة';

  @override
  String get filterNew => 'جديدة';

  @override
  String get sendForReview => 'إرسال للمراجعة';

  @override
  String get addNote => 'إضافة ملاحظة';

  @override
  String get noteHint => 'اكتب ملاحظة عن التقدم';

  @override
  String get saveNote => 'حفظ الملاحظة';

  @override
  String get taskDetailsTitle => 'تفاصيل المهمة';

  @override
  String get updateStatus => 'تحديث الحالة';

  @override
  String get emptyTasks => 'لا توجد مهام في هذا التصفية.';

  @override
  String get emptyAnnouncements => 'لا توجد إعلانات لقسمك.';

  @override
  String get profileTitle => 'الملف الشخصي';

  @override
  String get announcementPriorityNormal => 'عادي';

  @override
  String get announcementPriorityHigh => 'مهم';

  @override
  String get announcementPriorityUrgent => 'عاجل';

  @override
  String get demoDataNotice => 'يتم عرض بيانات تجريبية لمساحة العمل.';

  @override
  String get searchTooltip => 'بحث';

  @override
  String get notificationsTooltip => 'الإشعارات';

  @override
  String get comingSoonTab => 'هذا القسم سيتوفر قريبًا.';

  @override
  String get openTasksLabel => 'مهام مفتوحة';

  @override
  String get completedLabel => 'منجزة';

  @override
  String get adsSectionTitle => 'الإعلانات';

  @override
  String get tasksSectionTitle => 'المهام';

  @override
  String get seeMore => 'عرض المزيد';

  @override
  String get addTaskTooltip => 'إضافة مهمة';

  @override
  String get signedIn => 'تم تسجيل الدخول';

  @override
  String get signOut => 'تسجيل الخروج';

  @override
  String get noActiveSession => 'لا توجد جلسة نشطة';

  @override
  String get signInToLoadAccount => 'سجّل الدخول لتحميل حساب Laravel الخاص بك.';

  @override
  String get emailNotVerified => 'البريد غير مُوثَّق';

  @override
  String emailVerifiedOn(String date) {
    return 'تم التوثيق في $date';
  }

  @override
  String get signupComingSoon => 'إنشاء الحساب سيتوفر قريبًا.';

  @override
  String get toggleThemeTooltip => 'تبديل المظهر';

  @override
  String get toggleLanguageTooltip => 'تغيير اللغة';

  @override
  String get settingsTitle => 'الإعدادات';

  @override
  String get settingsAppearance => 'المظهر';

  @override
  String get settingsLanguage => 'اللغة';

  @override
  String get darkModeLabel => 'الوضع الداكن';

  @override
  String get themeLight => 'فاتح';

  @override
  String get themeDark => 'داكن';

  @override
  String get themeSystem => 'حسب النظام';

  @override
  String get languageEnglishLabel => 'English';

  @override
  String get quickActionsTitle => 'أوامر سريعة';

  @override
  String get actionAssignTask => 'إسناد مهمة';

  @override
  String get actionCreateAnnouncement => 'إنشاء إعلان';

  @override
  String get actionRequestAssistance => 'طلب استعانة';

  @override
  String get actionReviewTasks => 'مراجعة المهام';

  @override
  String get actionDailyReports => 'التقارير اليومية';

  @override
  String get taskStatusAccepted => 'مقبولة';

  @override
  String get taskStatusBlocked => 'متعثرة';

  @override
  String get taskStatusRejected => 'مرفوضة';

  @override
  String get taskStatusReturned => 'معادة';

  @override
  String get taskStatusPendingAcceptance => 'بانتظار القبول';

  @override
  String get acceptTask => 'قبول';

  @override
  String get rejectTask => 'رفض';

  @override
  String get blockTask => 'تعثر';

  @override
  String get completeTask => 'إنجاز';

  @override
  String get returnTask => 'إعادة للموظف';

  @override
  String get approveTask => 'اعتماد';

  @override
  String get rejectReasonLabel => 'سبب الرفض';

  @override
  String get blockReasonLabel => 'سبب التعثر';

  @override
  String get completionNoteLabel => 'ماذا أُنجز؟';

  @override
  String get reasonRequired => 'يرجى كتابة السبب.';

  @override
  String get assignTaskTitle => 'إسناد مهمة';

  @override
  String get taskTitleLabel => 'عنوان المهمة';

  @override
  String get taskDescriptionLabel => 'الوصف';

  @override
  String get selectEmployee => 'اختر الموظف';

  @override
  String get dueDateLabel => 'موعد التسليم';

  @override
  String get submitAction => 'إرسال';

  @override
  String get createAnnouncementTitle => 'إعلان جديد';

  @override
  String get announcementTitleLabel => 'العنوان';

  @override
  String get announcementBodyLabel => 'المحتوى';

  @override
  String get attachImageOptional => 'إرفاق صورة (اختياري)';

  @override
  String get publishAnnouncement => 'نشر';

  @override
  String get assistanceTitle => 'طلب استعانة';

  @override
  String get targetDepartment => 'القسم المستهدف';

  @override
  String get assistanceDetails => 'تفاصيل الطلب';

  @override
  String get sendRequest => 'إرسال الطلب';

  @override
  String get reviewQueueTitle => 'قائمة المراجعة';

  @override
  String get dailyReportAction => 'التقرير اليومي';

  @override
  String get dailyReportTitle => 'تقرير العمل اليومي';

  @override
  String get dailySummaryLabel => 'ملخص اليوم';

  @override
  String get reportTaskWork => 'ماذا أنجزت؟';

  @override
  String get reportTaskIssues => 'هل واجهت صعوبات؟';

  @override
  String get submitReport => 'إرسال التقرير';

  @override
  String get dailyReportsTitle => 'التقارير اليومية';

  @override
  String get reportReviewed => 'تمت المراجعة';

  @override
  String get markReviewed => 'تعليم كمراجَع';

  @override
  String get managerComment => 'تعليق المدير';

  @override
  String get emptyReports => 'لا توجد تقارير بعد.';

  @override
  String get notificationsTitle => 'الإشعارات';

  @override
  String get emptyNotifications => 'لا توجد إشعارات.';

  @override
  String get saveAction => 'حفظ';

  @override
  String get cancelAction => 'إلغاء';

  @override
  String get heroDeptTasksTitle => 'إدارة مهام القسم';

  @override
  String get heroDeptTasksSubtitle => 'توزيع ومتابعة مهام الموظفين.';

  @override
  String get heroCompanyTitle => 'نظرة عامة على الشركة';

  @override
  String get heroCompanySubtitle => 'متابعة الأقسام والمهام والأداء.';

  @override
  String get heroMyTasksTitle => 'مهامي';

  @override
  String get heroMyTasksSubtitle => 'قبول المهام وتحديث حالتها وإنجازها.';

  @override
  String get gridAssignTask => 'إسناد مهمة';

  @override
  String get gridDeptTasks => 'مهام القسم';

  @override
  String get gridEmployees => 'الموظفون';

  @override
  String get gridAssistance => 'طلبات الاستعانة';

  @override
  String get gridReports => 'التقارير';

  @override
  String get gridAnnouncements => 'الإعلانات';

  @override
  String get gridDepartments => 'الأقسام';

  @override
  String get gridAllTasks => 'كل المهام';

  @override
  String get gridDailyReport => 'تقرير يومي';

  @override
  String get gridMyTasks => 'مهامي';

  @override
  String get quickStatsTitle => 'إحصائيات سريعة';

  @override
  String get completionRate => 'معدل الإنجاز';

  @override
  String get statTotalTasksLabel => 'إجمالي المهام';

  @override
  String get statInProgressLabel => 'قيد العمل';

  @override
  String get statStalledLabel => 'متعثرة';

  @override
  String get readOnlyBadge => 'عرض فقط';

  @override
  String get departmentsOverviewTitle => 'الأقسام';

  @override
  String get codexTaskFlow => 'CODEX Task Flow';

  @override
  String get taskTimelineTitle => 'الخط الزمني للمهمة';

  @override
  String get liveFollowing => 'مباشر • قيد المتابعة';

  @override
  String hoursRemaining(int hours) {
    return 'متبقي $hours ساعات';
  }

  @override
  String get timeRemainingSoon => 'قريبًا';

  @override
  String get timeRemainingOverdue => 'متأخرة';

  @override
  String progressDonePercent(int percent) {
    return '$percent% منجز';
  }

  @override
  String get currentStageBadge => 'المرحلة الحالية';

  @override
  String get stageCompletedBadge => 'مكتمل';

  @override
  String get stageSoon => 'قريبًا';

  @override
  String get stageResume => 'استئناف';

  @override
  String get stageStumble => 'تعثر مؤقت';

  @override
  String get quickNoteLabel => 'ملاحظة سريعة';

  @override
  String get quickNoteHint => 'أضف تعليقًا أو وثّق التحديث هنا...';

  @override
  String get sendNoteAction => 'إرسال';

  @override
  String get acceptAndContinue => 'قبول واستكمال';

  @override
  String get stumbleOrReject => 'تعثر / رفض';

  @override
  String get assigneeLabel => 'المسؤول';

  @override
  String get loggedInHistory => 'موثق في السجل';

  @override
  String byActorName(String name) {
    return 'بواسطة: $name';
  }

  @override
  String get updatedNow => 'محدث الآن';

  @override
  String priorityBadge(String level) {
    return 'أولوية $level';
  }

  @override
  String get taskUnavailable => 'المهمة غير متاحة';

  @override
  String get tapToPreview => 'اضغط للمعاينة';

  @override
  String get newTaskIncoming => 'مهمة جديدة واردة';

  @override
  String get swipeToAcceptTask => 'اسحب لقبول المهمة';

  @override
  String get taskAcceptedFeedback => 'تم القبول!';

  @override
  String get declineTaskAction => 'رفض المهمة';

  @override
  String get declineTaskReasonTitle => 'سبب رفض المهمة';

  @override
  String get declineTaskReasonSubtitle => 'اختر سبب الاعتذار عن استلام المهمة';

  @override
  String get declineReasonCapacity => 'سعة العمل مكتملة';

  @override
  String get declineReasonCapacityDesc =>
      'أعمل حالياً على الحد الأقصى من المهام لهذا السبرنت';

  @override
  String get declineReasonMeeting => 'في اجتماع عمل';

  @override
  String get declineReasonMeetingDesc =>
      'في اجتماع مجدول أو مراجعة عاجلة مع العميل';

  @override
  String get declineReasonMismatch => 'خارج نطاق التخصص';

  @override
  String get declineReasonMismatchDesc =>
      'المهمة تتطلب تخصصاً تقنياً أو موافقة قائد البنية';

  @override
  String get declineReasonConflict => 'تعارض مع مهمة طارئة';

  @override
  String get declineReasonConflictDesc =>
      'أعالج خللاً حياً في الإنتاج أو عائقاً عالي الخطورة';

  @override
  String get declineReasonOther => 'سبب آخر';

  @override
  String get declineReasonOtherHint => 'أضف ملاحظة اختيارية لمسؤول التوزيع';

  @override
  String get confirmDeclineTask => 'تأكيد الاعتذار';

  @override
  String get keepTaskAction => 'التراجع عن الرفض';

  @override
  String assignedByLabel(String role) {
    return 'مُسندة بواسطة $role';
  }

  @override
  String get verifiedBadge => 'موثّق';

  @override
  String dueLabelWithValue(String value) {
    return 'الاستحقاق: $value';
  }

  @override
  String dueTodayAt(String time) {
    return 'اليوم، $time';
  }

  @override
  String get priorityHighBadge => 'أولوية عالية';

  @override
  String get priorityMediumBadge => 'أولوية متوسطة';

  @override
  String get priorityLowBadge => 'أولوية منخفضة';

  @override
  String estimateHoursChip(String value) {
    return 'تقدير: $value';
  }

  @override
  String kpiPointsChip(int points) {
    return '+$points نقطة أداء';
  }

  @override
  String get incomingTaskTimedOut => 'انتهت مهلة الرد';

  @override
  String get simulateIncomingTask => 'محاكاة مهمة واردة';

  @override
  String get incomingTaskAcceptedSnack => 'تم قبول المهمة';

  @override
  String get incomingTaskDeclinedSnack => 'تم رفض المهمة';

  @override
  String get calendarTitle => 'التقويم';

  @override
  String get calendarSubtitle => 'تابع المهام والمواعيد حسب التاريخ';

  @override
  String get calendarToday => 'اليوم';

  @override
  String get calendarViewMonth => 'شهر';

  @override
  String get calendarViewWeek => 'أسبوع';

  @override
  String get calendarViewDay => 'يوم';

  @override
  String get calendarDaySchedule => 'جدول اليوم';

  @override
  String get calendarEmptyDay => 'لا توجد مهام أو مواعيد في هذا اليوم';

  @override
  String get calendarFilterDepartment => 'القسم';

  @override
  String get calendarFilterEmployee => 'الموظف';

  @override
  String get calendarFilterStatus => 'الحالة';

  @override
  String get calendarFilterType => 'نوع الحدث';

  @override
  String get calendarTypeTask => 'مهمة';

  @override
  String get calendarTypeMeeting => 'اجتماع';

  @override
  String get calendarTypeAppointment => 'موعد';

  @override
  String get calendarStatusMeeting => 'اجتماع';

  @override
  String get calendarAddComingSoon => 'إضافة حدث قريباً';

  @override
  String get calendarOpenAction => 'التقويم';

  @override
  String calendarItemsCount(int count) {
    return '$count مجدولة';
  }

  @override
  String get myProfileAction => 'الملف الشخصي';

  @override
  String get myProfileSubtitle => 'عرض وتحديث الاسم والصورة الشخصية';

  @override
  String get profileEditableSection => 'بيانات قابلة للتعديل';

  @override
  String get profileReadonlySection => 'بيانات الحساب';

  @override
  String get profileFullName => 'الاسم الكامل';

  @override
  String get profilePictureLabel => 'الصورة الشخصية';

  @override
  String get profilePictureHint => 'اضغط أيقونة الكاميرا لتغيير الصورة';

  @override
  String get profileEditAction => 'تعديل الملف الشخصي';

  @override
  String get profileSaveChanges => 'حفظ التغييرات';

  @override
  String get profileNameRequired => 'الاسم الكامل مطلوب.';

  @override
  String get profileSaveSuccess => 'تم تحديث الملف الشخصي بنجاح.';

  @override
  String get profileSaveFailed => 'تعذر حفظ تغييرات الملف الشخصي.';

  @override
  String get profilePickGallery => 'اختيار من المعرض';

  @override
  String get profilePickCamera => 'التقاط صورة';

  @override
  String get profileImagePickFailed => 'تعذر فتح أداة اختيار الصورة.';

  @override
  String get profileUsername => 'اسم المستخدم';

  @override
  String get profileJobTitle => 'المسمى الوظيفي';

  @override
  String get profileDepartment => 'القسم';

  @override
  String get profileRole => 'الدور';

  @override
  String get profileValueUnavailable => 'غير متوفر';

  @override
  String get accountSectionTitle => 'الحساب';

  @override
  String get logoutCardTitle => 'تسجيل الخروج';

  @override
  String get logoutCardSubtitle => 'إنهاء جلسة العمل الحالية وحفظ البيانات';

  @override
  String get logoutSecureBadge => 'تسجيل خروج آمن';

  @override
  String get logoutDialogPrompt => 'هل تريد إنهاء جلسة CODEX بأمان؟';

  @override
  String get logoutScreenSyncing => 'حفظ ومزامنة المهام...';

  @override
  String get logoutSigningOutSafely => 'جارٍ تسجيل الخروج بأمان...';

  @override
  String logoutFarewell(String name) {
    return 'إلى اللقاء، $name!';
  }

  @override
  String get logoutPleaseWait => 'يرجى الانتظار...';
}
