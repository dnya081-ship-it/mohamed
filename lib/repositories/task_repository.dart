import 'package:usermanager/models/user_model.dart';
import 'package:usermanager/models/work_task.dart';

abstract class TaskRepository {
  Future<List<WorkTask>> tasksForEmployee(int employeeId);

  Future<List<WorkTask>> tasksForDepartment(int departmentId);

  Future<List<WorkTask>> allTasks();

  Future<List<WorkTask>> underReview({int? departmentId});

  Future<WorkTask?> findById(String taskId);

  Future<WorkTask> createTask({
    required UserModel creator,
    required String title,
    required String description,
    required int assigneeId,
    required String assigneeName,
    required int departmentId,
    required DateTime dueDate,
    WorkTaskPriority priority = WorkTaskPriority.medium,
  });

  Future<WorkTask> transition({
    required String taskId,
    required UserModel actor,
    required WorkTaskStatus to,
    String? reason,
    String? completionNote,
  });

  Future<WorkTask> addNote({
    required String taskId,
    required int actorId,
    required String note,
  });
}
