# توثيق مشروع Codex

> **اسم المنتج:** Codex  
> **اسم حزمة Dart:** `usermanager`  
> **معرّف التطبيق:** `com.codex.app`  
> **الإصدار الحالي:** `1.0.0+1`  
> **آخر تحديث للتوثيق:** نوفمبر 2026  

هذا الملف مرجع تقني ووظيفي شامل لما هو **منفَّذ فعلياً** في المستودع. يميّز بوضوح بين:

| التصنيف | المعنى |
|---------|--------|
| **منفَّذ** | يعمل في الواجهة والمنطق الحالي |
| **تجريبي / Demo** | يعتمد على بيانات وهمية أو وضع تطوير |
| **موجود وغير موصول** | كود موجود لكنه غير مسجّل في المسارات أو غير مستخدم في التدفق الرئيسي |
| **مخطط / غير منفَّذ** | مذكور في الواجهة أو التعليقات فقط (toast / coming soon) |

---

## فهرس المحتويات

1. [نظرة عامة على المشروع](#أولاً-نظرة-عامة-على-المشروع)
2. [توثيق كل واجهة](#ثانياً-توثيق-كل-واجهة-بشكل-مستقل)
3. [توثيق وظائف النظام](#ثالثاً-توثيق-وظائف-النظام)
4. [التصميم وتجربة المستخدم](#رابعاً-توثيق-التصميم-وتجربة-المستخدم)
5. [الجانب التقني](#خامساً-توثيق-الجانب-التقني)
6. [حالة المشروع الحالية](#سادساً-حالة-المشروع-الحالية)
7. [طريقة استخدام البرنامج حسب الدور](#سابعاً-طريقة-استخدام-البرنامج)

---

# أولاً: نظرة عامة على المشروع

## 1.1 فكرة تطبيق Codex والهدف منه

**Codex** تطبيق جوال وويب لإدارة العمل المؤسسي متعدد الأدوار. يهدف إلى تمكين:

- **الموظف** من استلام المهام، تنفيذها، ومتابعة حالتها، وتقديم تقرير يومي.
- **مدير القسم (Department Manager)** من تعيين المهام، مراجعة الإنجاز، نشر الإعلانات، وطلب المساعدة بين الأقسام.
- **المدير العام (General Manager)** من الإشراف على مستوى الشركة **بقراءة فقط**، مع إمكانية إرسال ملاحظات لرؤساء الأقسام.

الهدف التشغيلي: واجهة موحّدة بدل تشتت المهام والإشعارات والتقارير عبر قنوات متعددة.

## 1.2 المشكلة التي يحلها

- غياب لوحة دور واضحة لكل مستوى إداري.
- صعوبة تتبع دورة حياة المهمة من التعيين حتى الإكمال/المراجعة.
- ضعف رؤية المدير العام عبر الأقسام دون تدخّل تشغيلي.
- الحاجة لواجهة عربية/إنجليزية جاهزة للويب والهاتف قبل ربط الـ Backend النهائي.

## 1.3 المستخدمون والأدوار

| الدور | `UserRole` | قيمة Laravel المتوقعة | الصلاحية الأساسية |
|-------|------------|------------------------|-------------------|
| المدير العام | `generalManager` | `general_manager` | قراءة على مستوى الشركة + ملاحظات للأقسام |
| مدير القسم | `departmentManager` | `department_manager` | إدارة كاملة داخل قسمه فقط |
| الموظف | `employee` | `employee` | مهامه وإعلانات قسمه وتقاريره |

تعريف الأدوار: `lib/core/auth/user_role.dart`  
قواعد الصلاحيات: `lib/core/auth/authorization.dart`  
توجيه الصفحة الرئيسية بعد الدخول: `lib/core/navigation/role_home.dart`

## 1.4 التقنيات والأدوات

| التقنية | الاستخدام |
|---------|-----------|
| Flutter (SDK ^3.13.5) | إطار الواجهة (Android / iOS / Web) |
| Dart | لغة التطبيق |
| Provider | إدارة الحالة العامة (`AuthProvider`, `WorkspaceProvider`, `SettingsProvider`) |
| MVI (مخصص) | طبقة Intent/State/Effect — مطبّقة على تسجيل الدخول |
| Dio | عميل HTTP لـ Laravel API |
| flutter_secure_storage | تخزين رمز الجلسة (token) |
| shared_preferences | الثيم واللغة |
| intl + flutter_localizations | التواريخ والتعريب (ar/en) |
| image_picker / cross_file | اختيار صورة الملف الشخصي |
| Laravel API (مستهدف) | المصادقة والملف الشخصي وقبول/رفض المهام الواردة |

## 1.5 المعمارية وتطبيق MVI

### الطبقات

```
UI (Screens / Widgets)
        ↓
Providers / MVI Controllers
        ↓
Services (Auth, API, Task)  +  Repository interfaces
        ↓
Demo* implementations  |  (مستقبلاً) Api* implementations
        ↓
Laravel Backend
```

**Composition root:** `lib/bootstrap/app_bootstrap.dart` — المكان الوحيد لبناء المستودعات والخدمات. يُفترض ألا تُنشأ المستودعات داخل الـ Widgets.

### تطبيق MVI حالياً

القاعدة: `lib/core/mvi/mvi_controller.dart`

```
Intent → MviController.dispatch → emit(State) + emitEffect(Effect)
View تستمع للـ State وتتعامل مع Effects (تنقل / Toast)
```

**الطيار الحالي فقط:** تسجيل الدخول

- `lib/features/login/login_mvi.dart` → `LoginViewModel`
- View: `LoginScreen`
- مصدر الحقيقة للمصادقة يبقى `AuthProvider` (لا يُستبدل بـ MVI)

باقي الشاشات تستخدم `ChangeNotifier` عبر Provider مباشرة — **MVI غير مطبّق عليها بعد**.

## 1.6 إدارة الحالة والتنقل

### الحالة

| المزوّد | المسؤولية |
|---------|-----------|
| `SettingsProvider` | الثيم (فاتح/داكن) + اللغة (ar/en) مع حفظ محلي |
| `AuthProvider` | المستخدم، نوع الجلسة (`SessionKind.demo` / `authenticated`)، الدخول/الخروج/الملف |
| `WorkspaceProvider` | المهام، الإعلانات، التقارير، الإشعارات، المساعدة، الدليل، ملاحظات GM |
| `TaskService` (Provider غير مستمع) | قبول/رفض مهمة واردة عبر API أو demo |

### التنقل

- `MaterialApp` بمسارات مسماة في `lib/app.dart`
- `navigatorKey`: `SessionNavigator.rootKey`
- الشاشات المحمية تُلفّ بـ `AuthGate`
- بعد الدخول: `RoleHome.routeFor(user)` يختار المسار حسب الدور
- عند الخروج: `SessionNavigator.goToLogin` — **single-flight** يمنع تكرار Login (مشكلة كانت تظهر كواجهتين جنباً إلى جنب على Flutter Web / Safari)

## 1.7 تنظيم الملفات والمجلدات

```
lib/
  main.dart                 # تشغيل التطبيق + MultiProvider
  app.dart                  # MaterialApp والمسارات
  bootstrap/                # AppBootstrap — تركيب الاعتماديات
  core/
    auth/                   # UserRole, Authorization, DemoLoginGate, SessionKind
    config/                 # AppEnvironment
    constants/              # Routes, Assets, API endpoints, AppConstants
    mvi/                    # MviController
    navigation/             # AuthGate, SessionNavigator, RoleHome, NavDestinations
    network/                # ApiClient, ApiException
    theme/                  # AppColors, AppTheme, AppTextStyles
    utils/                  # تواريخ، timeline، نصوص DM/GM
  data/                     # DemoAccounts, DemoWorkspaceData, demo calendar, sample dashboard
  features/login/           # Login MVI
  models/                   # كيانات النطاق
  providers/                # Auth / Workspace / Settings
  repositories/             # واجهات + Demo*
  screens/                  # كل الواجهات حسب المجال
  services/                 # AuthService, ApiService, TaskService, TokenStorage
  widgets/                  # مكوّنات مشتركة (Liquid Glass, Shell, Drawers…)
  l10n/                     # AppLocalizations (ar/en)
images/                     # شعارات ورسوم
docs/                       # RELEASE.md + هذا الملف
test/                       # اختبارات وحدة وواجهات
web/ android/ ios/          # إعدادات المنصات
```

---

# ثانياً: توثيق كل واجهة بشكل مستقل

> **عدد ملفات الشاشات تحت `lib/screens/`:** 22  
> منها **20** موصولة بمسارات التطبيق، و**2** موجودة في الكود وغير مسجّلة في `MaterialApp.routes`.

---

## 2.1 SplashScreen

| البند | التفاصيل |
|-------|----------|
| **الاسم** | `SplashScreen` |
| **المسار** | `lib/screens/splash/splash_screen.dart` |
| **Route** | `/` (`AppRoutes.splash`) — `initialRoute` |

**الغرض:** شاشة افتتاحية تحمل هوية Codex وتقرر الوجهة التالية بعد استعادة الجلسة.

**المكونات:** خلفية فاتحة/داكنة، `CodexLogo` مع حركة/Hero، بدون أزرار تفاعلية.

**السلوك:**
1. `initState` → `_bootstrap()`
2. يستدعي `AuthProvider.restoreSession()` (جلسة API فقط عبر token)
3. ينتظر `AppEnvironment.splashDelay` (أطول في التطوير، أقصر في الإنتاج)
4. إن وُجدت جلسة `authenticated` → `pushNamedAndRemoveUntil(RoleHome.routeFor(user))`
5. وإلا → `pushReplacement` إلى `LoginScreen` بانتقال fade

**البيانات:** لا تعرض بيانات عمل؛ تعتمد على نتيجة الاستعادة فقط.

**الصلاحيات:** عامة قبل المصادقة.

**حالات:** لا مؤشر تحميل صريح؛ الانتظار هو الشاشة نفسها.

**ملاحظات:** الجلسات التجريبية (`SessionKind.demo`) **لا تُستعاد** بعد إغلاق التطبيق — فقط جلسات API.

---

## 2.2 LoginScreen

| البند | التفاصيل |
|-------|----------|
| **الاسم** | `LoginScreen` |
| **المسار** | `lib/screens/login/login_screen.dart` |
| **Route** | `/login` |

**الغرض:** نقطة الدخول الرسمية للتطبيق (بريد/هاتف/اسم مستخدم + كلمة مرور)، مع دعم حسابات تجريبية عند تفعيلها.

**المكونات الرئيسية:**
- شريط علوي: كلمة Codex / wordmark + `LanguageSwitcherButton`
- شعار دائري (`markO` / logo)
- حقل المعرّف + حقل كلمة المرور (إظهار/إخفاء)
- خانة «تذكر هذا الجهاز»
- زر Login / تسجيل الدخول
- أزرار اجتماعية (Apple / Google) وخيار بصمة
- لوحة سفلية Navy مع شرائح الحسابات التجريبية (عند التفعيل)
- غطاء انتقال Navy عند النجاح قبل فتح الرئيسية

**الإجراءات والسلوك:**

| عنصر | ماذا يحدث |
|------|-----------|
| زر الدخول | `LoginSubmitIntent` → `AuthProvider.login` (أو مطابقة Demo) |
| شريحة Demo | `LoginDemoIntent` → `enterDemoSession` |
| تبديل كلمة المرور / تذكر الجهاز | Intents على `LoginViewModel` |
| نسيت كلمة المرور | SnackBar فقط — **غير منفَّذ** |
| Google / Apple / بصمة | Toast `socialAuthComingSoon` — **غير منفَّذ** |
| نجاح الدخول | `LoginNavigateHomeEffect` → غطاء بصري → `pushNamedAndRemoveUntil(RoleHome…)` + `SessionNavigator.reset()` |

**مصدر البيانات:** `LoginViewModel` + `AuthProvider` + `DemoAccounts` عند `DemoLoginGate.isAvailable`.

**الصلاحيات:** عامة.

**حالات:** تحميل على الزر، بانر خطأ، حالة `isCovering` أثناء الانتقال.

**تنقل:** من Splash؛ إلى مسار الدور بعد النجاح. الخروج يعود إليها عبر `SessionNavigator`.

---

## 2.3 SignInScreen *(موجود وغير موصول)*

| البند | التفاصيل |
|-------|----------|
| **الاسم** | `SignInScreen` |
| **المسار** | `lib/screens/auth/sign_in_screen.dart` |
| **Route** | الثابت `/sign-in` معرّف في `AppRoutes` لكن **غير مسجّل** في `app.dart` |

**الغرض:** تصميم بديل بتأثير موجة ولوحة «Let's connect».

**السلوك:** يستدعي `AuthProvider.login` مباشرة (بدون MVI)، وعند النجاح يفتح **`AppRoutes.home`** وليس `RoleHome` — سلوك قديم وغير متوافق مع التوجيه حسب الدور.

**الحالة:** شاشة مرجعية/قديمة — **ليست جزءاً من التدفق الحالي**.

---

## 2.4 HomeScreen

| البند | التفاصيل |
|-------|----------|
| **الاسم** | `HomeScreen` |
| **المسار** | `lib/screens/home/home_screen.dart` |
| **Route** | `/home` خلف `AuthGate` |

**الغرض:** لوحة احتياطية عندما يكون `user.role == null`. تصميم Stitch مع بيانات عينة.

**المكونات:** خلفية محيطة، بانر demo، إعلانات `AdBoard`، فلاتر حالة، قائمة `TaskListTile`، شريط `CodexCenterFabNav`، اختصارات إعدادات/تقويم/تقارير.

**البيانات:** المهام من **`SampleDashboardData`** (ليست `WorkspaceProvider.tasks`). الإشعارات غير المقروءة من Workspace.

**الإجراءات:** بحث/عرض الكل/فتح مهمة → SnackBar فقط (stub). تسجيل خروج → `logout` + `SessionNavigator.goToLogin`.

**حالات:** لا جلسة → رسالة + زر دخول. بعض تبويبات الـ nav → `comingSoonTab`.

---

## 2.5 RoleDashboardScreen *(موجود وغير موصول)*

| البند | التفاصيل |
|-------|----------|
| **الاسم** | `RoleDashboardScreen` |
| **المسار** | `lib/screens/home/role_dashboard_screen.dart` |
| **Route** | **غير مسجّل** في `app.dart` |

**الغرض:** تصميم موحّد للأدوار الثلاثة (hero + شبكة إجراءات + إحصائيات + مهام) كبديل محتمل للمنازل الثلاثة المنفصلة.

**ملاحظة تقنية:** زر موظفي DM في الشبكة `onTap: () {}` فارغ. الشاشة **غير مستخدمة** في التنقل الحالي.

---

## 2.6 EmployeeHomeScreen

| البند | التفاصيل |
|-------|----------|
| **الاسم** | `EmployeeHomeScreen` |
| **المسار** | `lib/screens/employee/employee_home_screen.dart` |
| **Route** | `/employee-home` |

**الغرض:** الصفحة الرئيسية للموظف بعد تسجيل الدخول.

**التبويبات (`NavDestinations`):** Home / Tasks / Calendar / Settings

**المكونات (تبويب Home):**
- `CodexShellAppBar` (قائمة/شعار/إشعارات)
- بانر بيئة تجريبية عند اللزوم
- رأس ترحيبي مع حركة بعد الدخول
- بطاقات إحصائيات المهام
- زر محاكاة مهمة واردة
- شريط إعلانات (PageView)
- قائمة مهام مع فلاتر وإجراءات سريعة

**الإجراءات:**

| عنصر | السلوك |
|------|--------|
| فتح مهمة | `Navigator.pushNamed(AppRoutes.taskDetail, arguments: taskId)` |
| قبول / رفض / إكمال سريع | `WorkspaceProvider.transitionTask` |
| Simulate incoming | يفتح `IncomingTaskBottomSheet` بمهمة `TaskModel` ثابتة — **تجريبي UI فقط** ولا يُضاف للـ workspace |
| تبويب Calendar | يعرض `CalendarScreen` مدمجاً |
| تبويب Settings | يعرض `SettingsScreen` مدمجاً |
| FAB المركزي | اختصارات: تقرير يومي، إشعارات، تقويم… |

**البيانات:** `WorkspaceProvider.loadFor(user)` — مهام وإعلانات وإحصائيات.

**الصلاحيات:** مخصص لدور الموظف (لا يمنع دور آخر صراحةً بنفس صرامة شاشات DM/GM، لكنه مسار `RoleHome` للموظف).

**حالات:** `isLoading` → مؤشر؛ مهام فارغة → نص فارغ؛ إعلانات فارغة.

---

## 2.7 TaskDetailScreen

| البند | التفاصيل |
|-------|----------|
| **الاسم** | `TaskDetailScreen` |
| **المسار** | `lib/screens/employee/task_detail_screen.dart` |
| **Route** | `/task-detail` عبر `onGenerateRoute` — `arguments: String taskId` — `fullscreenDialog: true` |

**الغرض:** تفاصيل مهمة واحدة، خط زمني للحالات، ملاحظات، وانتقالات الحالة حسب الدور.

**المكونات:** AppBar (مشاركة، مساعدة، لغة/ثيم)، شريط متابعة حية، بطاقة timeline متدرجة، بطاقة معلومات، لافتات أسباب (رفض/عائق/إكمال)، حقل ملاحظة سريعة (140 حرفاً)، أزرار primary/secondary ديناميكية.

**انتقالات الحالة (`TaskTransitions`):**

| من | إلى المسموح |
|----|-------------|
| `pendingAcceptance` | `accepted`, `rejected` |
| `accepted` / `returned` | `inProgress`, `blocked` |
| `inProgress` | `blocked`, `underReview`, `completed` |
| `blocked` | `inProgress`, `underReview` |
| `underReview` | `completed`, `returned` (مسار المدير) |
| `overdue` | عدة انتقالات تنفيذية |
| `rejected` / `completed` | لا انتقالات |

**الصلاحيات:** الموظف المعيَّن فقط ينقل مهامه؛ مدير القسم يراجع `underReview` داخل قسمه؛ GM لا يعدّل عبر `Authorization.canMutateWorkspace`.

**ملاحظات ناقصة:** مشاركة المهمة تنسخ رابطاً وهمياً (لا backend). طلب المساعدة يفتح شاشة المساعدة.

---

## 2.8 DepartmentManagerHomeScreen

| البند | التفاصيل |
|-------|----------|
| **الاسم** | `DepartmentManagerHomeScreen` |
| **المسار** | `lib/screens/manager/department_manager_home_screen.dart` |
| **Route** | `/department-manager-home` |

**الغرض:** لوحة تشغيل مدير القسم.

**التبويبات:** Home / Tasks / Reports / Employees

**المكونات:** `CodexDmDrawer`، `CodexShellAppBar`، إحصائيات القسم، قائمة يحتاج إجراء، أداء الموظفين، مهام مع `DmTaskFilterBar`، تقارير مدمجة في تبويب Reports.

**الإجراءات:** فتح تعيين مهمة، إعلان، مساعدة، تفاصيل مهمة/موظف، فلاتر سريعة ومتقدمة.

**الحماية:** إن لم يكن المستخدم DM → واجهة تطلب تسجيل الدخول فقط.

---

## 2.9 AssignTaskScreen

| البند | التفاصيل |
|-------|----------|
| **الاسم** | `AssignTaskScreen` |
| **المسار** | `lib/screens/manager/assign_task_screen.dart` |
| **Route** | `/assign-task` |

**الغرض:** إنشاء مهمة وتعيينها لموظف في قسم المدير.

**الحقول:** عنوان، وصف، موظف (dropdown)، أولوية، تاريخ استحقاق.

**عند الإرسال:** `WorkspaceProvider.assignTask` ثم `pop`. قائمة الموظفين من **`DemoWorkspaceData.departmentEmployees`** (تجريبي).

**ملاحظة:** تسمية الأولوية في الواجهة تظهر نصاً إنجليزياً خاماً في جزء من الـ decoration.

---

## 2.10 ReviewQueueScreen

| البند | التفاصيل |
|-------|----------|
| **الاسم** | `ReviewQueueScreen` |
| **المسار** | `lib/screens/manager/review_queue_screen.dart` |
| **Route** | `/review-queue` |

**الغرض:** طابور مهام بحالة `underReview` لقسم المدير.

**الإجراءات:** موافقة → `completed`؛ إرجاع مع سبب → `returned`؛ النقر → تفاصيل المهمة.

**الحماية:** غير DM أو بلا `departmentId` → يعرض `comingSoonTab` (رسالة عامة وليست «غير مصرح» صريحة).

---

## 2.11 CreateAnnouncementScreen

| البند | التفاصيل |
|-------|----------|
| **الاسم** | `CreateAnnouncementScreen` |
| **المسار** | `lib/screens/manager/create_announcement_screen.dart` |
| **Route** | `/create-announcement` |

**الغرض:** نشر إعلان للقسم (عنوان + نص + URL صورة اختياري كنص).

**عند النشر:** `WorkspaceProvider.createAnnouncement` ثم `pop`.

**ناقص:** لا يوجد رفع ملف صورة — حقل نصي لرابط فقط. لا حارس UI صريح لدور GM (الرفض يحدث في طبقة الصلاحيات عند الاستدعاء).

---

## 2.12 AssistanceRequestScreen

| البند | التفاصيل |
|-------|----------|
| **الاسم** | `AssistanceRequestScreen` |
| **المسار** | `lib/screens/manager/assistance_request_screen.dart` |
| **Route** | `/assistance-request` |

**الغرض:** طلب مساعدة عبر الأقسام ومتابعة الصادر/الوارد.

**حسب الدور:**
- **GM:** واجهة قراءة فقط (شارة)
- **Employee:** نموذج إنشاء + قائمة طلباته؛ يمكنه الرد كمساعد معيَّن
- **DM:** تبويبات صادر / وارد / إنشاء + قرارات موافقة ورفض وتعيين مساعد

**البيانات:** `WorkspaceProvider` + أقسام من `DemoWorkspaceData.departments`.

---

## 2.13 DmEmployeeDetailScreen

| البند | التفاصيل |
|-------|----------|
| **الاسم** | `DmEmployeeDetailScreen` |
| **المسار** | `lib/screens/manager/dm_employee_detail_screen.dart` |
| **Route** | `/dm-employee-detail` — `arguments: int employeeId` |

**الغرض:** ملف موظف داخل قسم المدير + مهامه المعيَّنة وإحصاءات أداء.

**الحماية:** غير DM → طلب دخول؛ موظف خارج القسم → رسالة فارغة للموظفين.

---

## 2.14 GeneralManagerHomeScreen

| البند | التفاصيل |
|-------|----------|
| **الاسم** | `GeneralManagerHomeScreen` |
| **المسار** | `lib/screens/gm/general_manager_home_screen.dart` |
| **Route** | `/general-manager-home` |

**الغرض:** إشراف على مستوى الشركة بدون تعديل المهام/الإعلانات.

**التبويبات:** Home / Departments / Reports / Calendar

**المكونات:** `CodexGmDrawer`، شارة read-only، مقارنة أقسام، قائمة مهام للعرض، ملاحظات GM، فلتر حسب القسم.

**إجراء مميز:** إرسال ملاحظة لرئيس قسم عبر `showGmSendNoteSheet` → `WorkspaceProvider` (مسموح لـ GM فقط حسب `Authorization.canSendNoteToDepartmentHead`).

**الحماية:** غير GM → واجهة دخول.

---

## 2.15 DepartmentsOverviewScreen

| البند | التفاصيل |
|-------|----------|
| **الاسم** | `DepartmentsOverviewScreen` |
| **المسار** | `lib/screens/gm/departments_overview_screen.dart` |
| **Route** | `/departments-overview` |

**الغرض:** دليل أقسام الشركة مع نسب إنجاز ورئيس قسم وإرسال ملاحظة.

**الحماية:** بدون صلاحية company-wide → `comingSoonTab`.

**البيانات:** أقسام من `DemoWorkspaceData` + مهام Workspace للإحصاء.

---

## 2.16 CalendarScreen

| البند | التفاصيل |
|-------|----------|
| **الاسم** | `CalendarScreen` |
| **المسار** | `lib/screens/calendar/calendar_screen.dart` |
| **Route** | `/calendar` (أو مدمجة داخل منازل الأدوار) |

**الغرض:** عرض جدول زمني شهري/أسبوعي/يومي.

**البيانات:** **`demoCalendarEvents(now)` فقط** — غير مربوطة بـ `WorkTask` أو API.

**الفلاتر حسب الدور:** الموظف يرى أحداثه؛ DM يرى قسمه؛ GM يرى أوسع نطاقاً.

**ناقص:** زر إضافة حدث → `calendarAddComingSoon`.

---

## 2.17 NotificationsScreen

| البند | التفاصيل |
|-------|----------|
| **الاسم** | `NotificationsScreen` |
| **المسار** | `lib/screens/notifications/notifications_screen.dart` |
| **Route** | `/notifications` |

**الغرض:** قائمة إشعارات Workspace.

**الإجراءات:** نقر عنصر → `markNotificationRead`؛ تعليم الكل مقروءاً من AppBar.

**ناقص:** لا يوجد deep-link لفتح المهمة/التقرير المرتبط من `payloadId`.

---

## 2.18 SettingsScreen

| البند | التفاصيل |
|-------|----------|
| **الاسم** | `SettingsScreen` |
| **المسار** | `lib/screens/settings/settings_screen.dart` |
| **Route** | `/settings` |

**الغرض:** إعدادات المظهر واللغة والملف وتسجيل الخروج.

**الإجراءات:**
- ثيم فاتح/داكن → `SettingsProvider` (يُحفظ)
- لغة ar/en → `SettingsProvider` (يُحفظ ويغيّر اتجاه الواجهة)
- فتح الملف الشخصي → `/profile`
- تسجيل الخروج → حوار تأكيد → `AuthProvider.logout` → `SessionNavigator.goToLogin`

---

## 2.19 EmployeeProfileScreen

| البند | التفاصيل |
|-------|----------|
| **الاسم** | `EmployeeProfileScreen` |
| **المسار** | `lib/screens/settings/employee_profile_screen.dart` |
| **Route** | `/profile` |

**الغرض:** تعديل **الاسم** و**الصورة** للمستخدم الحالي فقط.

**الحقول المقفلة:** البريد، الهاتف، الدور، القسم، المسمى… (عرض فقط).

**الحفظ:** `AuthProvider.updateProfile` — multipart عبر API في الجلسة الحقيقية، أو تحديث محلي في الجلسة التجريبية.

---

## 2.20 DailyReportFormScreen

| البند | التفاصيل |
|-------|----------|
| **الاسم** | `DailyReportFormScreen` |
| **المسار** | `lib/screens/reports/daily_report_form_screen.dart` |
| **Route** | `/daily-report-form` |

**الغرض:** تقديم تقرير يومي للموظف (ملخص + بنود لكل مهمة نشطة).

**عند الإرسال:** `WorkspaceProvider.submitDailyReport` ثم `pop`.

---

## 2.21 DailyReportsScreen

| البند | التفاصيل |
|-------|----------|
| **الاسم** | `DailyReportsScreen` |
| **المسار** | `lib/screens/reports/daily_reports_screen.dart` |
| **Route** | `/daily-reports` (أو مدمجة في تبويب Reports) |

**الغرض:** قائمة التقارير.

**سلوك GM:** القائمة للقراءة؛ الـ trailing قد يُخفى لكن النقر يفتح التفاصيل.

---

## 2.22 DailyReportDetailScreen

| البند | التفاصيل |
|-------|----------|
| **الاسم** | `DailyReportDetailScreen` |
| **المسار** | `lib/screens/reports/daily_report_detail_screen.dart` |
| **Route** | `/daily-report-detail` — `arguments: String reportId` |

**الغرض:** عرض تقرير؛ مدير القسم يراجع التقارير المقدَّمة في قسمه ويضيف تعليقاً عبر `WorkspaceProvider.reviewReport`.

---

## خريطة المسارات السريعة

| المسار | الشاشة | خلف AuthGate؟ |
|--------|--------|---------------|
| `/` | SplashScreen | لا |
| `/login` | LoginScreen | لا |
| `/home` | HomeScreen | نعم |
| `/employee-home` | EmployeeHomeScreen | نعم |
| `/department-manager-home` | DepartmentManagerHomeScreen | نعم |
| `/general-manager-home` | GeneralManagerHomeScreen | نعم |
| `/task-detail` | TaskDetailScreen | نعم |
| `/settings` | SettingsScreen | نعم |
| `/profile` | EmployeeProfileScreen | نعم |
| `/notifications` | NotificationsScreen | نعم |
| `/calendar` | CalendarScreen | نعم |
| `/daily-report-form` | DailyReportFormScreen | نعم |
| `/daily-reports` | DailyReportsScreen | نعم |
| `/daily-report-detail` | DailyReportDetailScreen | نعم |
| `/review-queue` | ReviewQueueScreen | نعم |
| `/assign-task` | AssignTaskScreen | نعم |
| `/create-announcement` | CreateAnnouncementScreen | نعم |
| `/assistance-request` | AssistanceRequestScreen | نعم |
| `/departments-overview` | DepartmentsOverviewScreen | نعم |
| `/dm-employee-detail` | DmEmployeeDetailScreen | نعم |
| `/sign-in` | *(غير مسجّل)* | — |

---

# ثالثاً: توثيق وظائف النظام

## 3.1 تسجيل الدخول

**منفَّذ.**

1. المستخدم يدخل المعرّف وكلمة المرور في `LoginScreen`.
2. `LoginViewModel` يرسل `LoginSubmitIntent`.
3. إن كان `DemoLoginGate` مفعّلاً وطابقت بيانات `DemoAccounts` + كلمة `12345678` → جلسة `demo` محلية (بدون token).
4. وإلا → `AuthService.login` → تخزين token → `SessionKind.authenticated`.
5. التوجيه إلى منزل الدور عبر `RoleHome`.

**استعادة الجلسة:** عند الإقلاع، Splash يستدعي `restoreSession` لجلسات API فقط.

**غير منفَّذ:** OAuth، البصمة، نسيت كلمة المرور، و«تذكر الجهاز» كمنطق تخزين فعلي (الواجهة فقط).

## 3.2 تسجيل الخروج

**منفَّذ.**

1. تأكيد من الإعدادات (أو مسارات أخرى).
2. `AuthProvider.logout`:
   - جلسة API → `AuthService.logout` + مسح token
   - جلسة demo → مسح محلي فقط
3. `SessionNavigator.goToLogin` يفرّغ المكدس ويفتح Login **مرة واحدة** (يمنع السباق بين AuthGate ومعالجات الخروج).

**النتيجة المطلوبة:** لا رجوع للشاشات المحمية بزر الرجوع؛ Login واحدة فقط.

## 3.3 إدارة الحساب والملف الشخصي

**منفَّذ جزئياً.**

- تعديل الاسم والصورة: نعم (`EmployeeProfileScreen`).
- بقية الحقول: عرض فقط.
- الجلسة التجريبية تحدّث المستخدم في الذاكرة؛ الجلسة الحقيقية تستدعي `/api/user/profile`.

## 3.4 إدارة المهام

**منفَّذ على طبقة Demo Repository.**

| القدرة | الموظف | DM | GM |
|--------|--------|----|----|
| عرض مهامه/قسمه/الكل حسب النطاق | نعم | نعم | نعم (قراءة) |
| قبول/رفض/تنفيذ/حظر/إرسال للمراجعة | نعم (مهامه) | مراجعة | لا |
| تعيين مهمة لموظف | لا | نعم | لا |
| طابور المراجعة | لا | نعم | لا |

الكيان الأساسي: `WorkTask` + `WorkTaskStatus` في `lib/models/work_task.dart`.  
التعديلات تمر عبر `WorkspaceProvider` مع فحوصات `Authorization`.

## 3.5 إنشاء المهام واستقبالها وتنفيذها

- **إنشاء/تعيين:** `AssignTaskScreen` → `assignTask` (Demo).
- **استقبال وارد (UI):** `IncomingTaskBottomSheet` + `TaskService.acceptTask/declineTask` — في Employee Home المحاكاة تستخدم مهمة ثابتة؛ في وضع غير demo يستدعي API إن وُجد.
- **تنفيذ:** الانتقالات من بطاقات القائمة أو `TaskDetailScreen`.

## 3.6 التقارير

**منفَّذ على Demo.**

- موظف: نموذج تقرير يومي.
- DM: عرض ومراجعة.
- GM: عرض فقط على مستوى أوسع.

## 3.7 التقويم

**تجريبي بالكامل.** بيانات من `demo_calendar_events.dart`. إضافة حدث غير منفَّذة. غير مربوط بمهام Workspace الحقيقية.

## 3.8 طلبات الاستعانة بين الأقسام

**منفَّذ على Demo** في `AssistanceRequestScreen` مع حالات متعددة في `AssistanceRequestStatus` وقرارات DM/المساعد.

## 3.9 إدارة الأقسام والموظفين

- **GM:** `DepartmentsOverviewScreen` + تبويب الأقسام في منزله — بيانات أقسام تجريبية.
- **DM:** قائمة موظفي القسم وتفاصيل الموظف — من بيانات demo/أداء محسوب من المهام.
- **لا توجد** شاشات CRUD لإنشاء أقسام أو موظفين جدد في الواجهة الحالية.

## 3.10 صلاحيات الأدوار (ملخص تنفيذي)

راجع `Authorization` بالكامل. أهم القواعد:

- GM **لا يعدّل** المهام/الإعلانات/المراجعات (`canMutateWorkspace == false`).
- DM يكتب داخل `departmentId` الخاص به فقط.
- الموظف يغيّر مهامه المعيَّنة ويقدّم تقاريره ويمكنه طلب مساعدة.

## 3.11 الإشعارات والتنبيهات

**منفَّذ محلياً (Demo repository):** قائمة، تعليم مقروء، عدّاد في AppBar.  
**غير منفَّذ:** Push notifications من نظام التشغيل، وربط النقر بالكيان الهدف.

## 3.12 وظائف إضافية موجودة

| الوظيفة | الحالة |
|---------|--------|
| تبديل اللغة RTL/LTR | منفَّذ |
| الوضع الفاتح/الداكن | منفَّذ |
| ملاحظات GM لرؤساء الأقسام | منفَّذ (ذاكرة Demo) |
| بانر بيئة تجريبية | منفَّذ عند demo |
| Liquid Glass bottom nav | منفَّذ |
| SessionNavigator single-flight | منفَّذ (إصلاح تكرار Login) |

---

# رابعاً: توثيق التصميم وتجربة المستخدم

## 4.1 نظام الألوان والخطوط

**الألوان** (`lib/core/theme/app_colors.dart`):

| الرمز | القيمة | الاستخدام |
|-------|--------|-----------|
| Brand | `#DF0B6E` | الأزرار، التمييز، الشعار |
| Brand dark | `#C70860` | ضغط/تدرج |
| Midnight / Navy | `#14172B` / `#0D1021` | لوحات Login والانتقالات |
| Light canvas | `#FFFFFF` | خلفية الوضع الفاتح |
| Dark background | `#121212` | خلفية الوضع الداكن |
| Success / Info / Warning / Error | أخضر/أزرق/برتقالي/أحمر دلالي | الحالات |

**الثيم:** Material 3 في `AppTheme.light` / `AppTheme.dark` مع `ColorScheme` صريح (بدون seed عشوائي).  
أزرار ممتلئة بشكل stadium، حقول بارتفاع مدمج، شريط تنقل شفاف ليعمل مع تأثير الزجاج.

**الخطوط:** تعتمد على خط النظام عبر Material / Cupertino مع أنماط في `app_text_styles.dart` — لا توجد عائلات خطوط مخصصة محمّلة في `pubspec` حالياً.

## 4.2 الوضع الفاتح والداكن

- الافتراضي: فاتح (مع ترحيل أي قيمة system قديمة إلى فاتح).
- يُحفظ في `SharedPreferences` عبر `SettingsProvider`.
- يُغيَّر من الإعدادات بواجهة segmented.

## 4.3 العربية RTL والإنجليزية LTR

- اللغات المدعومة: `ar`, `en` عبر `AppLocalizations` وملفات ARB المولَّدة.
- اللغة الافتراضية: العربية.
- تبديل اللغة يغيّر `locale` في `MaterialApp` وبالتالي اتجاه الواجهة تلقائياً.
- تهيئة `initializeDateFormatting('ar'|'en')` في `main.dart` مطلوبة خصوصاً على الويب.

## 4.4 شريط التنقل السفلي Liquid Glass

- المكوّن: `lib/widgets/liquid_glass_nav_bar.dart`
- التكامل: `CodexCenterFabNav` + `CodexShellBody` (مساحة سفلية مع `extendBody`)
- الوجهات تختلف حسب الدور عبر `NavDestinations.forRole`
- زر مركزي: إجراءات سريعة لـ DM/Employee؛ لـ GM أيقونة رؤية تفتح نظرة الأقسام (قراءة)

## 4.5 الحركات والانتقالات

- انتقال Splash → Login (fade)
- غطاء Navy بعد نجاح Login قبل فتح الرئيسية
- حركة استقرار (`animateFromLogin`) في منازل الأدوار
- Hero للشعار في أماكن محددة
- Morph بين تبويبات Liquid Glass

## 4.6 الهاتف والويب

- نفس قاعدة الكود لـ Android / iOS / Flutter Web.
- معاينة الويب شائعة عبر Netlify لـ Preview مع `--dart-define=ENABLE_DEMO_LOGIN=true`.
- تم التعامل مع مشاكل Viewport/Safari المتعلقة **بتكرار Login بعد Logout** عبر `SessionNavigator` (سبب جذري في التنقل وليس قص العرض).

## 4.7 الشعارات والأصول

| الأصل | المسار | الاستخدام |
|-------|--------|-----------|
| `logo.png` | `images/logo.png` | شعار عام / AppBar |
| `codex_splash_logo.webp` | splash | شاشة الافتتاح |
| `codex_mark_o.png` | Login | علامة O |
| `codex_wordmark_white.png` | Login header | كلمة Codex بيضاء |
| `login_illustration.png` | لوحة Login | رسم توضيحي |

**مرجعي وغير موجود على القرص:** `images/welcome_illustration.png` مذكور في `AppAssets` كعنصر نائب.

الثوابت: `lib/core/constants/app_assets.dart`.

---

# خامساً: توثيق الجانب التقني

## 5.1 بنية المشروع وتقسيم المسؤوليات

| طبقة | المسؤولية |
|------|-----------|
| Screens | عرض وتفاعل المستخدم |
| Widgets | مكونات قابلة لإعادة الاستخدام |
| Providers / MVI | حالة الشاشة/المجال |
| Services | شبكة وتخزين رموز |
| Repositories | عقود البيانات (واجهة + تنفيذ) |
| Models | كيانات خالية من UI |
| Bootstrap | حقن الاعتماديات حسب البيئة |

## 5.2 Models وRepositories وServices

### Models الأساسية

`UserModel`, `WorkTask`, `TaskModel` (وارد API/UI), `DashboardTaskModel`, `Announcement`, `DailyReport`, `AppNotification`, `AssistanceRequest`, `GmDepartmentNote`, `CalendarEvent`, `AdBannerModel`, `LoginResult`.

> يوجد نموذجان للمهام عن قصد: `WorkTask` لمجال Workspace، و`TaskModel` لشكل الاستقبال/API.

### Repository interfaces

`TaskRepository`, `AnnouncementRepository`, `DailyReportRepository`, `NotificationRepository`, `AssistanceRepository`, `DirectoryRepository`, `GmNoteRepository`.

### التنفيذ الحالي

كل التنفيذات هي `Demo*` في الذاكرة. في الإنتاج تُمرَّر بذور فارغة لبعض المستودعات لكن **ما زالت Demo** — لا توجد صفوف `Api*Repository` بعد.

### Services

| الخدمة | الحالة |
|--------|--------|
| `ApiClient` / `ApiService` | منفَّذة |
| `AuthService` | منفَّذة (login/logout/user/profile) |
| `TokenStorageService` | منفَّذة |
| `TaskService` | جزئية (accept/decline فقط؛ demoMode يتخطى الشبكة) |

نقاط API المعرّفة حالياً: login, logout, user, profile, tasks accept/decline.

## 5.3 إدارة الحالة وفق MVI

- الأساس جاهز للتوسع (`MviController`).
- الطيار: Login فقط.
- باقي الميزات: Provider + منطق داخل الشاشات/`WorkspaceProvider`.
- التوصية المعمارية للمستقبل: نقل الميزات تدريجياً إلى `features/<name>/` مع ViewModels دون كسر العقود الحالية.

## 5.4 معالجة الأخطاء

- أخطاء API عبر `ApiException` (رسالة + field errors).
- عرض في Login وProfile عبر بانرات/SnackBars.
- انتقالات المهام الفاشلة تظهر SnackBar في Task Detail.
- AuthGate عند انقطاع الجلسة يوجّه لـ Login.

## 5.5 الجلسات والمصادقة

| النوع | التخزين | الاستعادة بعد الإقلاع |
|-------|---------|----------------------|
| `authenticated` | Token في secure storage | نعم عبر `/api/user` |
| `demo` | ذاكرة فقط | لا |

`AuthGate` يتحقق من `hasSession` وليس من الدور؛ فحص الدور داخل الشاشات/المزوّد.

## 5.6 البيانات التجريبية والحقيقية

**تجريبي:**
- حسابات: `demo.emp@codex.local` / `demo.dm@codex.local` / `demo.gm@codex.local` — كلمة المرور `12345678`
- أقسام وموظفون ومهام وإشعارات وتقارير ومساعدة وملاحظات GM
- أحداث التقويم ولوحة `SampleDashboardData`

**حقيقي (عند توفر Backend):**
- تسجيل الدخول والخروج
- جلب المستخدم
- تحديث الملف
- قبول/رفض مهمة واردة عبر `TaskService` عندما `demoMode: false`

## 5.7 التجهيز لربط Backend مستقبلاً

1. تنفيذ `Api*Repository` لكل واجهة في `repositories/`.
2. استبدال التركيب داخل `AppBootstrap.create()` فقط.
3. توسيع `ApiEndpoints` ونماذج JSON بما يطابق Laravel.
4. عدم حقن Dio داخل الـ Widgets.
5. الإبقاء على فحوصات `Authorization` في المزود وليس الواجهة وحدها.
6. راجع أيضاً `docs/RELEASE.md`.

## 5.8 المكتبات الخارجية

| المكتبة | الوظيفة |
|---------|---------|
| `provider` | حقن ومراقبة الحالة |
| `dio` | HTTP |
| `flutter_secure_storage` | Token |
| `shared_preferences` | إعدادات |
| `intl` | تنسيق وتواريخ |
| `flutter_localizations` | تعريب Material |
| `image_picker` | اختيار صورة |
| `cross_file` | قراءة بايتات الملف عبر المنصات |
| `cupertino_icons` | أيقونات iOS |
| `flutter_lints` (dev) | جودة الكود |
| `image` (dev) | أدوات معالجة الشعارات |

## 5.9 إعدادات المنصات

| المنصة | ملاحظات |
|--------|---------|
| **Android** | `applicationId` / namespace = `com.codex.app`؛ الاسم المعروض Codex؛ توقيع الإصدار ما زال يحتاج keystore إنتاج |
| **iOS** | Bundle `com.codex.app`؛ Display Name Codex |
| **Web** | `web/index.html` + `manifest.json` بعنوان Codex ووصف إدارة مهام متعددة الأدوار؛ مناسب لـ PWA/Preview |

متغيرات البناء المهمة:

```bash
--dart-define=APP_ENV=development|staging|production
--dart-define=ENABLE_DEMO_LOGIN=true
--dart-define=API_BASE_URL=https://YOUR_API
```

---

# سادساً: حالة المشروع الحالية

## 6.1 ما تم تنفيذه فعلياً

- تدفق Splash → Login (MVI) → منازل الأدوار الثلاثة
- RBAC واضح في `Authorization`
- دورة حياة مهمة كاملة على بيانات Demo
- تعيين مهام، طابور مراجعة، إعلانات، مساعدة، تقارير يومية
- لوحة GM للقراءة + ملاحظات الأقسام
- إعدادات ثيم/لغة/ملف شخصي/خروج آمن
- Liquid Glass navigation وواجهة عربية/إنجليزية
- طبقة شبكة للمصادقة والملف وقبول/رفض وارد
- إصلاح تكرار Login بعد Logout عبر `SessionNavigator`
- اختبارات: بيئة، صلاحيات، Login MVI، SessionNavigator، تفاصيل مهمة، دورة حياة مهمة، وغيرها تحت `test/`

## 6.2 ما يعمل بشكل صحيح (ضمن نطاق Demo / Auth API)

- التنقل حسب الدور
- انتقالات المهام والصلاحيات الأساسية
- الخروج بدون تكديس Login (بعد الإصلاح)
- تبديل اللغة والثيم
- استعادة جلسة API عند توفر token وخادم

## 6.3 ما يزال تجريبياً أو وهمياً

- جميع مستودعات Workspace (`Demo*`)
- التقويم (`demoCalendarEvents`)
- `HomeScreen` ببيانات `SampleDashboardData`
- محاكاة المهمة الواردة في Employee Home
- شرائح Demo Login
- ملاحظات GM في الذاكرة فقط

## 6.4 ما لم يُنفَّذ بعد

- مستودعات API للـ Workspace
- تسجيل اجتماعي / بصمة / نسيت كلمة المرور
- إشعارات Push و deep links
- إضافة أحداث تقويم وربط التقويم بالمهام الحقيقية
- شاشات إدارة موارد بشرية (إنشاء موظفين/أقسام)
- أيقونات المتجر النهائية وkeystore الإنتاج وسياسة الخصوصية (راجع RELEASE)
- تعميم MVI على باقي الميزات
- وصل `SignInScreen` و`RoleDashboardScreen` أو إزالتها رسمياً كمسار معتمد

## 6.5 مشاكل تقنية معروفة / ملاحظات جودة

| الملاحظة | التفصيل |
|----------|---------|
| تكرار Login بعد Logout | **أُصلحت** عبر `SessionNavigator`؛ يلزم التحقق على Safari بعد نشر build جديد |
| `welcome_illustration.png` | مشار إليه وغير موجود على القرص |
| رسائل «قريباً» بدل forbidden | بعض الشاشات (مثل Review Queue لغير DM) |
| أولوية المهمة / حالات المساعدة | بعض النصوص الإنجليزية الخام في UI |
| مشاركة المهمة | رابط وهمي |
| جلسة Demo | لا تُستعاد بعد Cold start |

## 6.6 تحسينات منفَّذة مؤخراً (سياق المشروع)

- بوابة Demo حسب البيئة
- Composition root عبر `AppBootstrap`
- MVI لشاشة الدخول
- تنظيف أصول الشعار وتقليل الهالات البيضاء على `logo.png`
- Single-flight للتنقل إلى Login
- تهيئة تنسيق التاريخ العربي للويب

## 6.7 المهام المتبقية المقترحة

1. تنفيذ `Api*Repository` وربطها في Bootstrap.
2. توحيد منازل الأدوار أو اعتماد `RoleDashboardScreen` بقرار منتج واضح.
3. ربط التقويم والإشعارات بالكيانات الحقيقية.
4. إكمال تدفق المهمة الواردة من Push/Backend.
5. إعداد التوقيع والأيقونات للمتاجر.
6. توسيع الاختبارات على مسارات Logout×Login متعددة الأدوار على الويب.

---

# سابعاً: طريقة استخدام البرنامج

## 7.1 حسابات تجريبية (غير إنتاج)

| الدور | البريد | كلمة المرور |
|-------|--------|-------------|
| موظف | `demo.emp@codex.local` | `12345678` |
| مدير قسم | `demo.dm@codex.local` | `12345678` |
| مدير عام | `demo.gm@codex.local` | `12345678` |

تعمل فقط عندما `AppEnvironment.allowsDemo` أو `ENABLE_DEMO_LOGIN=true`.

## 7.2 سيناريو الموظف — خطوة بخطوة

1. فتح التطبيق → Splash → Login.
2. الدخول بحساب الموظف (أو شريحة Demo).
3. الوصول إلى `EmployeeHomeScreen`.
4. مراجعة الإعلانات والإحصائيات.
5. فتح مهمة من القائمة أو تبويب Tasks.
6. قبول المهمة إن كانت `pendingAcceptance`.
7. بدء التنفيذ، أو وضع عائق مع سبب، أو الإكمال، أو إرسال للمراجعة.
8. إضافة ملاحظات من تفاصيل المهمة.
9. تقديم تقرير يومي من FAB أو المسار `/daily-report-form`.
10. مراجعة الإشعارات والتقويم والإعدادات (ثيم/لغة/ملف).
11. تسجيل الخروج من الإعدادات → العودة لـ Login واحدة فقط.

## 7.3 سيناريو مدير القسم

1. الدخول بحساب DM → `DepartmentManagerHomeScreen`.
2. مراجعة قائمة «يحتاج إجراء» وإحصاءات القسم.
3. تعيين مهمة جديدة لموظف من القسم.
4. متابعة المهام بفلاتر تبويب Tasks.
5. فتح طابور المراجعة والموافقة أو الإرجاع مع سبب.
6. نشر إعلان للقسم.
7. إنشاء/إدارة طلبات المساعدة (صادر/وارد).
8. فتح ملف موظف لمتابعة مهامه.
9. مراجعة التقارير اليومية والتعليق عليها.
10. الخروج الآمن من الإعدادات أو الدرج.

**ما لا يستطيعه DM:** رؤية/إدارة أقسام أخرى؛ صلاحيات GM.

## 7.4 سيناريو المدير العام

1. الدخول بحساب GM → `GeneralManagerHomeScreen`.
2. الاطلاع على مقارنة الأقسام والمهام على مستوى الشركة.
3. فتح نظرة الأقسام وإرسال ملاحظات لرؤساء الأقسام.
4. استعراض التقارير والتقويم للقراءة.
5. **لا** يعين مهام ولا يراجع إنجازاً تشغيلياً ولا ينشر إعلانات (حسب التصميم والصلاحيات).

## 7.5 اختلافات الصلاحيات باختصار

```
GM  = رؤية واسعة + ملاحظات إدارية (بدون كتابة تشغيلية)
DM  = تشغيل كامل داخل قسم واحد
EMP = تنفيذ مهامه + تقريره + طلب مساعدة محدود
```

---

## ملحق أ — اختبارات ذات صلة

موجودة تحت `test/` ومنها:

- `session_navigator_test.dart` — يثبت أن `goToLogin` لا يبني Login أكثر من مرة تحت استدعاءات متزامنة
- `login_mvi_test.dart`
- `authorization_test.dart`
- `task_lifecycle_test.dart` / `task_detail_screen_test.dart`
- `app_environment_test.dart`
- `settings_provider_test.dart`

## ملحق ب — مراجع داخلية

- `docs/RELEASE.md` — بيئات البناء والمتاجر
- `lib/bootstrap/app_bootstrap.dart` — نقطة تبديل Demo → API
- `lib/core/auth/authorization.dart` — مصدر الحقيقة للصلاحيات
- `lib/core/navigation/session_navigator.dart` — تنقل الخروج الآمن

---

## سجل تحديث التوثيق

| التاريخ | التغيير |
|---------|---------|
| نوفمبر 2026 | إنشاء الوثيقة الأولى الشاملة بناءً على مراجعة الكود الفعلي في المستودع |

> عند إضافة ميزة جديدة: حدّث قسم الواجهة المعنية، وقسم الوظائف، وحالة المشروع، وسجّل التاريخ هنا.
)
