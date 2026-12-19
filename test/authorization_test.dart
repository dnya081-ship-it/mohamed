import 'package:flutter_test/flutter_test.dart';
import 'package:usermanager/core/auth/authorization.dart';
import 'package:usermanager/core/auth/user_role.dart';
import 'package:usermanager/core/navigation/nav_destinations.dart';
import 'package:usermanager/data/demo_accounts.dart';
import 'package:usermanager/data/demo_workspace_data.dart';
import 'package:usermanager/l10n/app_localizations_en.dart';
import 'package:usermanager/models/user_model.dart';
import 'package:usermanager/models/work_task.dart';
import 'package:usermanager/repositories/demo_task_repository.dart';

void main() {
  test('parses official role api values', () {
    expect(UserRole.tryParse('general_manager'), UserRole.generalManager);
    expect(UserRole.tryParse('department_manager'), UserRole.departmentManager);
    expect(UserRole.tryParse('employee'), UserRole.employee);
    expect(UserRole.tryParse('unknown'), isNull);
  });

  test('user model reads department_id and role', () {
    final user = UserModel.fromJson({
      'id': 7,
      'name': 'Omar',
      'email': 'omar@codex.local',
      'role': 'department_manager',
      'department_id': 12,
      'department_name': 'IT',
    });

    expect(user.role, UserRole.departmentManager);
    expect(user.departmentId, 12);
    expect(user.toJson()['role'], 'department_manager');
  });

  test('GM is global read-only; DM manages own department only', () {
    final manager = DemoAccounts.departmentManager.user;
    final employee = DemoAccounts.employee.user;
    final gm = DemoAccounts.generalManager.user;

    expect(Authorization.canAccessCompanyWide(gm), isTrue);
    expect(Authorization.canMutateWorkspace(gm), isFalse);
    expect(Authorization.canManageDepartment(gm, departmentId: 12), isFalse);
    expect(Authorization.canManageTasksForOthers(gm), isFalse);
    expect(Authorization.canCreateAnnouncement(gm), isFalse);
    expect(Authorization.canReviewDailyReports(gm), isFalse);
    expect(Authorization.canUseManagerQuickActions(gm), isFalse);

    expect(Authorization.canManageDepartment(manager, departmentId: 12), isTrue);
    expect(Authorization.canManageDepartment(manager, departmentId: 99), isFalse);
    expect(
      Authorization.canManageTasksForOthers(manager, departmentId: 12),
      isTrue,
    );
    expect(Authorization.canUseManagerQuickActions(manager), isTrue);

    expect(Authorization.canViewEmployeesList(employee), isFalse);
    expect(Authorization.canViewEmployeesList(manager), isTrue);
    expect(Authorization.canSubmitDailyReport(employee), isTrue);
    expect(Authorization.canViewAllDepartmentReports(gm), isTrue);
    expect(Authorization.canRequestAssistance(employee), isTrue);
    expect(Authorization.canSendNoteToDepartmentHead(gm), isTrue);
    expect(
      Authorization.canDecideOutgoingAssistance(manager, fromDepartmentId: 12),
      isTrue,
    );
    expect(
      Authorization.canDecideOutgoingAssistance(manager, fromDepartmentId: 14),
      isFalse,
    );
  });

  test('repository blocks GM task mutations', () async {
    final repo = DemoTaskRepository(seed: DemoWorkspaceData.seedTasks());
    final gm = DemoAccounts.generalManager.user;

    expect(
      () => repo.createTask(
        creator: gm,
        title: 'x',
        description: 'y',
        assigneeId: 9003,
        assigneeName: 'Sarah',
        departmentId: 12,
        dueDate: DateTime.now(),
      ),
      throwsStateError,
    );

    expect(
      () => repo.transition(
        taskId: 'wt-3',
        actor: gm,
        to: WorkTaskStatus.completed,
      ),
      throwsStateError,
    );
  });

  test('bottom nav destinations differ by role', () {
    final l10n = AppLocalizationsEn();
    final gm = NavDestinations.forRole(UserRole.generalManager, l10n);
    final dm = NavDestinations.forRole(UserRole.departmentManager, l10n);
    final emp = NavDestinations.forRole(UserRole.employee, l10n);

    expect(gm.map((e) => e.id), containsAll(['departments', 'reports']));
    expect(dm.map((e) => e.id), contains('employees'));
    expect(
      emp.map((e) => e.id),
      containsAll(['home', 'tasks', 'calendar', 'settings']),
    );
    expect(emp.map((e) => e.id), isNot(contains('employees')));
    expect(emp.length, 4);
  });
}
