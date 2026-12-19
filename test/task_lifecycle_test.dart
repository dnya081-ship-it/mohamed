import 'package:flutter_test/flutter_test.dart';
import 'package:usermanager/core/auth/authorization.dart';
import 'package:usermanager/data/demo_accounts.dart';
import 'package:usermanager/data/demo_workspace_data.dart';
import 'package:usermanager/models/work_task.dart';
import 'package:usermanager/repositories/demo_daily_report_repository.dart';
import 'package:usermanager/repositories/demo_task_repository.dart';

void main() {
  test('task transitions guard invalid paths', () {
    expect(
      TaskTransitions.canTransition(
        WorkTaskStatus.pendingAcceptance,
        WorkTaskStatus.accepted,
      ),
      isTrue,
    );
    expect(
      TaskTransitions.canTransition(
        WorkTaskStatus.pendingAcceptance,
        WorkTaskStatus.completed,
      ),
      isFalse,
    );
    expect(
      TaskTransitions.canTransition(
        WorkTaskStatus.underReview,
        WorkTaskStatus.returned,
      ),
      isTrue,
    );
  });

  test('demo task repository enforces transitions and reasons', () async {
    final repo = DemoTaskRepository(seed: DemoWorkspaceData.seedTasks());
    final employee = DemoAccounts.employee.user;

    final accepted = await repo.transition(
      taskId: 'wt-2',
      actor: employee,
      to: WorkTaskStatus.accepted,
    );
    expect(accepted.status, WorkTaskStatus.accepted);

    expect(
      () => repo.transition(
        taskId: 'wt-2',
        actor: employee,
        to: WorkTaskStatus.blocked,
      ),
      throwsStateError,
    );

    final blocked = await repo.transition(
      taskId: 'wt-2',
      actor: employee,
      to: WorkTaskStatus.blocked,
      reason: 'Waiting on API keys',
    );
    expect(blocked.status, WorkTaskStatus.blocked);
    expect(blocked.blockReason, 'Waiting on API keys');
  });

  test('department isolation for tasks and reports', () async {
    final tasks = DemoTaskRepository(seed: DemoWorkspaceData.seedTasks());
    final reports = DemoDailyReportRepository();
    final dm = DemoAccounts.departmentManager.user;

    final deptTasks = await tasks.tasksForDepartment(12);
    expect(deptTasks.every((t) => t.departmentId == 12), isTrue);

    final deptReports = await reports.forDepartment(12);
    expect(deptReports.every((r) => r.departmentId == 12), isTrue);
    expect(Authorization.canUseManagerQuickActions(dm), isTrue);
    expect(
      Authorization.canUseManagerQuickActions(DemoAccounts.employee.user),
      isFalse,
    );
    expect(
      Authorization.canUseManagerQuickActions(
        DemoAccounts.generalManager.user,
      ),
      isFalse,
    );
  });

  test('employee can submit daily report', () async {
    final reports = DemoDailyReportRepository(seed: const []);
    final employee = DemoAccounts.employee.user;
    final report = await reports.submit(
      employee: employee,
      summary: 'Shipped header scroll work',
      entries: const [],
    );
    expect(report.employeeId, employee.id);
    expect(report.departmentId, 12);
  });
}
