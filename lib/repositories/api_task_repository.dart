import 'package:usermanager/core/constants/api_endpoints.dart';
import 'package:usermanager/core/network/api_enums.dart';
import 'package:usermanager/core/network/api_payload.dart';
import 'package:usermanager/models/user_model.dart';
import 'package:usermanager/models/work_task.dart';
import 'package:usermanager/repositories/task_repository.dart';
import 'package:usermanager/services/api_service.dart';

class ApiTaskRepository implements TaskRepository {
  ApiTaskRepository(this._api);

  final ApiService _api;

  @override
  Future<List<WorkTask>> tasksForEmployee(int employeeId) async {
    final json = await _api.get(
      ApiEndpoints.myTasks,
      query: {'employee_id': employeeId},
    );
    return ApiPayload.mapList(json, WorkTask.fromJson);
  }

  @override
  Future<List<WorkTask>> tasksForDepartment(int departmentId) async {
    final json = await _api.get(ApiEndpoints.departmentTasks(departmentId));
    return ApiPayload.mapList(json, WorkTask.fromJson);
  }

  @override
  Future<List<WorkTask>> allTasks() async {
    final json = await _api.get(ApiEndpoints.tasks);
    return ApiPayload.mapList(json, WorkTask.fromJson);
  }

  @override
  Future<List<WorkTask>> underReview({int? departmentId}) async {
    final json = await _api.get(
      ApiEndpoints.tasks,
      query: {
        'status': ApiEnums.workTaskStatus(WorkTaskStatus.underReview),
        'department_id': ?departmentId,
      },
    );
    return ApiPayload.mapList(json, WorkTask.fromJson);
  }

  @override
  Future<WorkTask?> findById(String taskId) async {
    try {
      final json = await _api.get(ApiEndpoints.task(taskId));
      return WorkTask.fromJson(ApiPayload.asMap(json));
    } catch (_) {
      return null;
    }
  }

  @override
  Future<WorkTask> createTask({
    required UserModel creator,
    required String title,
    required String description,
    required int assigneeId,
    required String assigneeName,
    required int departmentId,
    required DateTime dueDate,
    WorkTaskPriority priority = WorkTaskPriority.medium,
  }) async {
    final json = await _api.post(
      ApiEndpoints.tasks,
      data: {
        'title': title.trim(),
        'description': description.trim(),
        'assignee_id': assigneeId,
        'assignee_name': assigneeName,
        'department_id': departmentId,
        'due_date': dueDate.toIso8601String(),
        'priority': ApiEnums.workTaskPriority(priority),
      },
    );
    return WorkTask.fromJson(ApiPayload.asMap(json));
  }

  @override
  Future<WorkTask> transition({
    required String taskId,
    required UserModel actor,
    required WorkTaskStatus to,
    String? reason,
    String? completionNote,
  }) async {
    final json = await _api.post(
      ApiEndpoints.taskTransition(taskId),
      data: {
        'to': ApiEnums.workTaskStatus(to),
        if (reason != null && reason.trim().isNotEmpty) 'reason': reason.trim(),
        if (completionNote != null && completionNote.trim().isNotEmpty)
          'completion_note': completionNote.trim(),
      },
    );
    return WorkTask.fromJson(ApiPayload.asMap(json));
  }

  @override
  Future<WorkTask> addNote({
    required String taskId,
    required int actorId,
    required String note,
  }) async {
    final json = await _api.post(
      ApiEndpoints.taskNotes(taskId),
      data: {'note': note.trim()},
    );
    return WorkTask.fromJson(ApiPayload.asMap(json));
  }
}
