# Codex — Backend API Contract

عقد الواجهة بين تطبيق Flutter (**Frontend**) وـ Laravel API (**Backend**).

- **Repo:** `https://github.com/dnya081-ship-it/codex`
- **Frontend owner:** `dnya081-ship-it`
- **Backend collaborator:** `ixmnsr`
- **Base URL (default):** `http://127.0.0.1:8000`
- **Override:** `--dart-define=API_BASE_URL=https://your-api.example.com`

---

## 1. كيف يعمل الفرونت مع الـ API والديمو

الاختيار **حسب الجلسة**، ليس حسب build كامل:

| نوع الدخول | الحساب | مصدر البيانات |
|------------|--------|----------------|
| Demo | `demo.emp@codex.local` (Sarah) / `demo.dm@…` / `demo.gm@…` + كلمة `12345678` | `Demo*` in-memory |
| Backend | أي مستخدم من `/api/login` | `Api*` عبر Dio → `API_BASE_URL` |

```bash
# تشغيل مع الباكند المحلي
flutter run -d chrome --dart-define=API_BASE_URL=http://127.0.0.1:8000

# معاينة ويب
flutter build web --release --dart-define=API_BASE_URL=https://YOUR_API
```

شرائح/حسابات Demo تُعطَّل في `APP_ENV=production` ما لم يُمرَّر `ENABLE_DEMO_LOGIN=true`.  
حسابات الباكند **لا ترى** بانر الديمو ولا بيانات وهمية.

---

## 2. Envelope موحّد (Laravel)

كل الاستجابات الناجحة:

```json
{
  "status": true,
  "message": "OK",
  "data": { }
}
```

قوائم:

```json
{
  "status": true,
  "message": "OK",
  "data": [ { }, { } ]
}
```

أخطاء التحقق:

```json
{
  "status": false,
  "message": "Validation failed",
  "errors": {
    "email": ["The email field is required."]
  }
}
```

- التواريخ: ISO-8601 (`2026-12-06T14:30:00.000Z` أو `2026-12-06`)
- المفاتيح: **snake_case**
- المصادقة: `Authorization: Bearer <token>` + `Accept: application/json`

---

## 3. Auth / Profile *(موجودة جزئياً مسبقاً)*

| Method | Path | Body | Response `data` |
|--------|------|------|-----------------|
| POST | `/api/login` | `{ "email"\|"phone", "password" }` | `{ "token", "user" }` |
| POST | `/api/logout` | — | — |
| GET | `/api/user` | — | `User` |
| POST | `/api/user/profile` | multipart: `name`, optional `avatar` | `User` |

### User object

```json
{
  "id": 1,
  "name": "Sarah Jenkins",
  "email": "sarah@example.com",
  "username": null,
  "phone": "+9665…",
  "avatar_url": null,
  "role": "employee",
  "department_id": 12,
  "department_name": "Information Technology",
  "job_title": "Flutter Developer",
  "email_verified_at": null,
  "created_at": "2026-01-01T00:00:00.000000Z"
}
```

**Roles (مطلوب):** `general_manager` | `department_manager` | `employee`

---

## 4. Directory

| Method | Path | Response |
|--------|------|----------|
| GET | `/api/departments` | `[{ "id", "name" }]` |
| GET | `/api/departments/{id}/employees` | `[User]` |
| GET | `/api/departments/{id}/head` | `User` أو `null` |
| GET | `/api/department-heads` | `[User]` |

---

## 5. Tasks

| Method | Path | Notes |
|--------|------|-------|
| GET | `/api/me/tasks` | مهام المستخدم الحالي |
| GET | `/api/departments/{deptId}/tasks` | مهام القسم (DM) |
| GET | `/api/tasks` | كل المهام (GM) |
| GET | `/api/tasks?status=under_review&department_id=` | طابور المراجعة |
| GET | `/api/tasks/{id}` | تفاصيل |
| POST | `/api/tasks` | إنشاء/تعيين |
| POST | `/api/tasks/{id}/transition` | تغيير الحالة |
| POST | `/api/tasks/{id}/notes` | إضافة ملاحظة |
| POST | `/api/tasks/{id}/accept` | قبول وارد (push sheet) |
| POST | `/api/tasks/{id}/decline` | رفض وارد `{ "reason" }` |

### Create body

```json
{
  "title": "…",
  "description": "…",
  "assignee_id": 3,
  "department_id": 12,
  "due_date": "2026-12-10T17:00:00.000Z",
  "priority": "medium"
}
```

### Transition body

```json
{
  "to": "in_progress",
  "reason": "optional",
  "completion_note": "optional"
}
```

### Status values

`pending_acceptance` · `accepted` · `rejected` · `in_progress` · `blocked` · `under_review` · `returned` · `completed` · `overdue`

### Priority

`high` · `medium` · `low`

### WorkTask object

```json
{
  "id": "wt-1",
  "title": "…",
  "description": "…",
  "assignee_id": 3,
  "assignee_name": "Sarah",
  "department_id": 12,
  "created_by_id": 2,
  "created_by_name": "Omar",
  "priority": "high",
  "status": "in_progress",
  "created_at": "…",
  "due_date": "…",
  "updated_at": "…",
  "notes": ["…"],
  "reject_reason": null,
  "block_reason": null,
  "completion_note": null,
  "history": [
    {
      "at": "…",
      "from": "pending_acceptance",
      "to": "accepted",
      "actor_id": 3,
      "note": null
    }
  ]
}
```

> ملاحظة: `id` في الفرونت من نوع **string**. إن كان عندك numeric IDs، أرجِعها كنص (`"42"`) أو تأكد أن JSON number يُحوَّل بسلاسة عبر `toString`.

---

## 6. Announcements

| Method | Path |
|--------|------|
| GET | `/api/departments/{deptId}/announcements` |
| POST | `/api/departments/{deptId}/announcements` |
| PUT | `/api/announcements/{id}` |
| DELETE | `/api/announcements/{id}` |

Create: `{ "title", "content", "kind": "text"|"image", "priority": "normal"|"high"|"urgent", "image_url?", "expires_at?" }`

---

## 7. Daily reports

| Method | Path |
|--------|------|
| GET | `/api/me/daily-reports` |
| GET | `/api/departments/{deptId}/daily-reports` |
| GET | `/api/daily-reports` |
| GET | `/api/daily-reports/{id}` |
| POST | `/api/daily-reports` |
| POST | `/api/daily-reports/{id}/review` |

Submit:

```json
{
  "summary": "…",
  "date": "2026-12-06",
  "entries": [
    {
      "task_id": "wt-1",
      "task_title": "…",
      "work_done": "…",
      "issues": null
    }
  ]
}
```

Review: `{ "comment": "optional" }`  
Status: `submitted` | `reviewed`

---

## 8. Notifications

| Method | Path |
|--------|------|
| GET | `/api/me/notifications` |
| GET | `/api/me/notifications/unread-count` → `{ "count": N }` |
| POST | `/api/me/notifications/read-all` |
| PATCH | `/api/notifications/{id}/read` |
| POST | `/api/notifications` | إنشاء (يفضّل أن يولّدها السيرفر بعد الأحداث) |

Kinds: `task_assigned` · `task_status_changed` · `announcement` · `assistance` · `daily_report` · `general`

---

## 9. Assistance requests

| Method | Path |
|--------|------|
| GET | `/api/departments/{deptId}/assistance-requests` |
| POST | `/api/assistance-requests` | `{ "to_department_id", "details" }` |
| PATCH | `/api/assistance-requests/{id}` | تحديث الحالة / المساعد |

Status: `pending_manager` · `pending_receiving_manager` · `approved` · `rejected` · `pending_helper` · `helper_accepted` · `helper_rejected` · `closed`

---

## 10. GM notes

| Method | Path |
|--------|------|
| GET | `/api/me/gm-notes/sent` |
| POST | `/api/gm-notes` | `{ "department_id", "body" }` (السيرفر يحلّ رئيس القسم) |

---

## 11. Calendar

| Method | Path |
|--------|------|
| GET | `/api/me/calendar?from=&to=` | قائمة أحداث |

```json
{
  "id": "…",
  "title": "…",
  "start": "…",
  "end": "…",
  "employee_name": "…",
  "department": "IT",
  "status": "in_progress",
  "kind": "task"
}
```

Kinds: `task` · `meeting` · `appointment`  
Status: `neu` · `accepted` · `in_progress` · `completed` · `delayed` · `blocked` · `meeting`

---

## 12. صلاحيات الأدوار (يلزم احترامها في الباكند)

| القدرة | GM | DM | Employee |
|--------|----|----|----------|
| رؤية كل الأقسام | نعم | لا | لا |
| تعيين مهام / إعلانات / مراجعة تقارير | لا | قسمه فقط | لا |
| انتقال حالات مهامه | لا | مراجعة under_review | مهامه فقط |
| تقرير يومي | لا | لا | نعم |
| طلب مساعدة | لا | نعم | نعم |
| ملاحظات لرؤساء الأقسام | نعم | لا | لا |

**GM = قراءة تشغيلية فقط** (ما عدا إرسال ملاحظات إدارية).

---

## 13. طبقة الفرونت الجاهزة

| ملف | الدور |
|-----|--------|
| `lib/bootstrap/app_bootstrap.dart` | يختار Demo* أو Api* |
| `lib/repositories/api_*.dart` | تنفيذ HTTP لكل مستودع |
| `lib/core/constants/api_endpoints.dart` | كل المسارات |
| `lib/core/network/api_enums.dart` | تحويل الحالات snake_case |
| `lib/providers/workspace_provider.dart` | كل بيانات العمل عبر المستودعات فقط |

الشاشات **لا** تستورد `DemoWorkspaceData` مباشرة بعد هذا التحديث.

---

## 14. ترتيب تنفيذ مقترح للباكند

1. Auth + User.role + department_id  
2. Directory (departments / employees / heads)  
3. Tasks CRUD + transition  
4. Notifications fan-out بعد أحداث المهام  
5. Announcements + Daily reports  
6. Assistance workflow  
7. GM notes + Calendar  

بعد كل مجموعة، شغّل الفرونت بـ `USE_DEMO_DATA=false` وتحقق من الدور المعني.

---

## 15. تواصل سريع

أي اختلاف في أسماء الحقول أو الـ envelope — فضّل تعديل الـ API ليطابق هذا العقد (الفرونت مبني عليه)، أو نسّق تغييراً مشتركاً قبل الدمج على `main`.
