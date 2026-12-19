import 'package:usermanager/data/demo_workspace_data.dart';
import 'package:usermanager/models/assistance_request.dart';
import 'package:usermanager/models/user_model.dart';
import 'package:usermanager/repositories/assistance_repository.dart';

class DemoAssistanceRepository implements AssistanceRepository {
  DemoAssistanceRepository({bool seedDemo = true}) {
    if (!seedDemo) return;
    final now = DateTime.now();
    _items['as-out-1'] = AssistanceRequest(
      id: 'as-out-1',
      fromDepartmentId: 12,
      toDepartmentId: 14,
      fromDepartmentName: 'Information Technology',
      toDepartmentName: 'Human Resources',
      fromUserId: 9003,
      fromUserName: 'Sarah Jenkins',
      details: 'Need HR confirmation for onboarding asset access.',
      createdAt: now.subtract(const Duration(hours: 8)),
      status: AssistanceRequestStatus.pendingManager,
      taskId: 'wt-4',
      taskTitle: 'Complete onboarding checklist',
    );
    _items['as-in-1'] = AssistanceRequest(
      id: 'as-in-1',
      fromDepartmentId: 18,
      toDepartmentId: 12,
      fromDepartmentName: 'Finance',
      toDepartmentName: 'Information Technology',
      fromUserId: 9101,
      fromUserName: 'Hana Saleh',
      details: 'Need help validating invoice API error codes.',
      createdAt: now.subtract(const Duration(hours: 12)),
      status: AssistanceRequestStatus.pendingManager,
      taskId: 'fin-22',
      taskTitle: 'Invoice sync audit',
    );
    _items['as-in-2'] = AssistanceRequest(
      id: 'as-in-2',
      fromDepartmentId: 14,
      toDepartmentId: 12,
      fromDepartmentName: 'Human Resources',
      toDepartmentName: 'Information Technology',
      fromUserId: 9102,
      fromUserName: 'Mona Ali',
      details: 'Need mobile build for HR onboarding demo.',
      createdAt: now.subtract(const Duration(days: 1)),
      status: AssistanceRequestStatus.helperRejected,
      helperUserId: 9004,
      helperUserName: 'Nour Haddad',
      managerNote: 'Assigned to QA; helper declined due to capacity.',
      decisionAt: now.subtract(const Duration(hours: 20)),
    );
  }

  final Map<String, AssistanceRequest> _items = {};
  var _counter = 10;

  @override
  Future<List<AssistanceRequest>> forDepartment(int departmentId) async {
    final list = _items.values
        .where(
          (r) =>
              r.fromDepartmentId == departmentId ||
              r.toDepartmentId == departmentId,
        )
        .toList()
      ..sort((a, b) => b.createdAt.compareTo(a.createdAt));
    return list;
  }

  @override
  Future<AssistanceRequest> create({
    required UserModel fromUser,
    required int toDepartmentId,
    required String details,
  }) async {
    if (fromUser.departmentId == null) {
      throw StateError('Missing department');
    }
    String? toName;
    for (final d in DemoWorkspaceData.departments) {
      if (d.id == toDepartmentId) {
        toName = d.name;
        break;
      }
    }
    final id = 'as-${_counter++}';
    final request = AssistanceRequest(
      id: id,
      fromDepartmentId: fromUser.departmentId!,
      toDepartmentId: toDepartmentId,
      fromDepartmentName: fromUser.departmentName,
      toDepartmentName: toName,
      fromUserId: fromUser.id,
      fromUserName: fromUser.name,
      details: details.trim(),
      createdAt: DateTime.now(),
      status: AssistanceRequestStatus.pendingManager,
    );
    _items[id] = request;
    return request;
  }

  @override
  Future<AssistanceRequest> update(AssistanceRequest request) async {
    _items[request.id] = request;
    return request;
  }
}
