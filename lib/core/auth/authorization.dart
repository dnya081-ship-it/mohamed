import 'package:usermanager/core/auth/user_role.dart';
import 'package:usermanager/models/user_model.dart';
import 'package:usermanager/models/work_task.dart';

/// Role-Based Access Control for CODEX.
///
/// - General Manager: global **read-only** across all departments.
/// - Department Manager: write/manage **within their department only**.
/// - Employee: access limited to **own tasks / department feeds**.
///
/// Enforce these checks in repositories/providers, not only in the UI.
class Authorization {
  const Authorization._();

  static bool isGeneralManager(UserModel? user) =>
      user?.role == UserRole.generalManager;

  static bool isDepartmentManager(UserModel? user) =>
      user?.role == UserRole.departmentManager;

  static bool isEmployee(UserModel? user) => user?.role == UserRole.employee;

  /// Company-wide visibility (GM only).
  static bool canAccessCompanyWide(UserModel? user) => isGeneralManager(user);

  /// View employees: GM (all) or DM (own department).
  static bool canViewEmployeesList(UserModel? user, {int? departmentId}) {
    if (user == null) return false;
    if (isGeneralManager(user)) return true;
    if (!isDepartmentManager(user)) return false;
    if (departmentId == null) return user.departmentId != null;
    return user.departmentId == departmentId;
  }

  /// View any department's data (GM all; DM/employee own dept).
  static bool canViewDepartment(UserModel? user, int departmentId) {
    if (user == null) return false;
    if (isGeneralManager(user)) return true;
    return user.departmentId == departmentId;
  }

  static bool belongsToDepartment(UserModel? user, int departmentId) =>
      canViewDepartment(user, departmentId);

  /// Administrative write inside a department — **DM only** (never GM).
  static bool canManageDepartment(UserModel? user, {int? departmentId}) {
    if (!isDepartmentManager(user)) return false;
    if (departmentId == null) return user!.departmentId != null;
    return user!.departmentId == departmentId;
  }

  /// Create / assign / edit tasks for others — **DM only**.
  static bool canManageTasksForOthers(UserModel? user, {int? departmentId}) =>
      canManageDepartment(user, departmentId: departmentId);

  static bool canCreateAnnouncement(UserModel? user, {int? departmentId}) =>
      canManageDepartment(user, departmentId: departmentId);

  static bool canReviewDailyReports(UserModel? user, {int? departmentId}) =>
      canManageDepartment(user, departmentId: departmentId);

  /// Employee (own task) or DM can open an assistance request for their dept.
  static bool canRequestAssistance(UserModel? user) =>
      user?.departmentId != null &&
      (isDepartmentManager(user) || isEmployee(user));

  /// Outgoing table decisions — DM of the requesting department only.
  static bool canDecideOutgoingAssistance(
    UserModel? user, {
    required int fromDepartmentId,
  }) =>
      canManageDepartment(user, departmentId: fromDepartmentId);

  /// Incoming table decisions — DM of the receiving department only.
  static bool canDecideIncomingAssistance(
    UserModel? user, {
    required int toDepartmentId,
  }) =>
      canManageDepartment(user, departmentId: toDepartmentId);

  /// Helper employee accept/reject — assigned helper only.
  static bool canRespondAsAssistanceHelper(
    UserModel? user, {
    required int? helperUserId,
  }) =>
      user != null &&
      isEmployee(user) &&
      helperUserId != null &&
      user.id == helperUserId;

  static bool canUseManagerQuickActions(UserModel? user) =>
      isDepartmentManager(user);

  /// Center FAB: DM quick actions or employee daily report — never GM write.
  static bool canUseCenterAction(UserModel? user) =>
      isDepartmentManager(user) || isEmployee(user);

  static bool canSubmitDailyReport(UserModel? user) =>
      isEmployee(user) && user?.departmentId != null;

  static bool canViewAllDepartmentReports(UserModel? user) =>
      isGeneralManager(user);

  static bool canTransitionTaskAsEmployee({
    required UserModel? user,
    required int assigneeId,
  }) {
    return user != null && isEmployee(user) && user.id == assigneeId;
  }

  /// Manager review transitions (approve/return) — DM of that department only.
  static bool canReviewTask(UserModel? user, {required int departmentId}) =>
      canManageDepartment(user, departmentId: departmentId);

  /// GM must never mutate workspace data (tasks, announcements, reviews…).
  static bool canMutateWorkspace(UserModel? user) {
    if (user == null || isGeneralManager(user)) return false;
    return isDepartmentManager(user) || isEmployee(user);
  }

  /// GM-only: send read-advisory notes to department heads (not task mutation).
  static bool canSendNoteToDepartmentHead(UserModel? user) =>
      isGeneralManager(user);

  /// Whether [user] may open [task] in the detail screen.
  static bool canViewTask(UserModel? user, WorkTask task) {
    if (user == null) return false;
    if (canAccessCompanyWide(user)) return true;
    if (isDepartmentManager(user)) {
      return belongsToDepartment(user, task.departmentId);
    }
    return task.assigneeId == user.id;
  }
}
