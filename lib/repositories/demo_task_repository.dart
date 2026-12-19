import 'package:usermanager/core/auth/authorization.dart';
import 'package:usermanager/data/demo_workspace_data.dart';
import 'package:usermanager/models/user_model.dart';
import 'package:usermanager/models/work_task.dart';
import 'package:usermanager/repositories/task_repository.dart';

class DemoTaskRepository implements TaskRepository {
  DemoTaskRepository({List<WorkTask>? seed})
      : _tasks = {
          for (final task in seed ?? DemoWorkspaceData.seedTasks())
            task.id: task,
        };

  final Map<String, WorkTask> _tasks;
  var _counter = 100;

  @override
  Future<List<WorkTask>> tasksForEmployee(int employeeId) async {
    final list = _tasks.values
        .where((task) => task.assigneeId == employeeId)
        .toList()
      ..sort((a, b) => b.createdAt.compareTo(a.createdAt));
    return list;
  }

  @override
  Future<List<WorkTask>> tasksForDepartment(int departmentId) async {
    final list = _tasks.values
        .where((task) => task.departmentId == departmentId)
        .toList()
      ..sort((a, b) => b.createdAt.compareTo(a.createdAt));
    return list;
  }

  @override
  Future<List<WorkTask>> allTasks() async {
    final list = _tasks.values.toList()
      ..sort((a, b) => b.createdAt.compareTo(a.createdAt));
    return list;
  }

  @override
  Future<List<WorkTask>> underReview({int? departmentId}) async {
    final list = _tasks.values.where((task) {
      if (task.status != WorkTaskStatus.underReview) return false;
      if (departmentId == null) return true;
      return task.departmentId == departmentId;
    }).toList()
      ..sort((a, b) => b.updatedAt?.compareTo(a.updatedAt ?? a.createdAt) ??
          b.createdAt.compareTo(a.createdAt));
    return list;
  }

  @override
  Future<WorkTask?> findById(String taskId) async => _tasks[taskId];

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
    if (!Authorization.canManageTasksForOthers(
      creator,
      departmentId: departmentId,
    )) {
      throw StateError('Not allowed to create tasks');
    }
    if (Authorization.isGeneralManager(creator)) {
      throw StateError('General manager is read-only');
    }
    final id = 'wt-${_counter++}';
    final task = WorkTask(
      id: id,
      title: title.trim(),
      description: description.trim(),
      assigneeId: assigneeId,
      assigneeName: assigneeName,
      departmentId: departmentId,
      createdById: creator.id,
      createdByName: creator.name,
      priority: priority,
      status: WorkTaskStatus.pendingAcceptance,
      createdAt: DateTime.now(),
      dueDate: dueDate,
    );
    _tasks[id] = task;
    return task;
  }

  @override
  Future<WorkTask> transition({
    required String taskId,
    required UserModel actor,
    required WorkTaskStatus to,
    String? reason,
    String? completionNote,
  }) async {
    final current = _tasks[taskId];
    if (current == null) throw StateError('Task not found');

    if (!TaskTransitions.canTransition(current.status, to)) {
      throw StateError('Invalid transition ${current.status.name} → ${to.name}');
    }

    if (Authorization.isGeneralManager(actor)) {
      throw StateError('General manager is read-only');
    }

    final isAssignee = current.assigneeId == actor.id;
    final isManager = Authorization.canReviewTask(
      actor,
      departmentId: current.departmentId,
    );

    final employeeTargets = {
      WorkTaskStatus.accepted,
      WorkTaskStatus.rejected,
      WorkTaskStatus.inProgress,
      WorkTaskStatus.blocked,
      WorkTaskStatus.underReview,
      WorkTaskStatus.completed,
    };
    final managerTargets = {
      WorkTaskStatus.completed,
      WorkTaskStatus.returned,
    };

    if (managerTargets.contains(to) &&
        current.status == WorkTaskStatus.underReview) {
      if (!isManager) throw StateError('Only managers can review');
    } else if (employeeTargets.contains(to)) {
      if (!isAssignee && !(isManager && to == WorkTaskStatus.returned)) {
        if (!isAssignee) throw StateError('Only assignee can update');
      }
    } else if (!isAssignee && !isManager) {
      throw StateError('Not allowed');
    }

    if (to == WorkTaskStatus.rejected || to == WorkTaskStatus.blocked) {
      if (reason == null || reason.trim().isEmpty) {
        throw StateError('Reason required');
      }
    }
    if (to == WorkTaskStatus.completed && isAssignee) {
      if (completionNote == null || completionNote.trim().isEmpty) {
        // Managers approving from review may omit; employees must note.
        if (current.status != WorkTaskStatus.underReview) {
          throw StateError('Completion note required');
        }
      }
    }

    final history = [
      ...current.history,
      TaskHistoryEntry(
        at: DateTime.now(),
        from: current.status,
        to: to,
        actorId: actor.id,
        note: reason ?? completionNote,
      ),
    ];

    final updated = current.copyWith(
      status: to,
      updatedAt: DateTime.now(),
      rejectReason: to == WorkTaskStatus.rejected ? reason : current.rejectReason,
      blockReason: to == WorkTaskStatus.blocked ? reason : current.blockReason,
      completionNote: completionNote ?? current.completionNote,
      history: history,
    );
    _tasks[taskId] = updated;
    return updated;
  }

  @override
  Future<WorkTask> addNote({
    required String taskId,
    required int actorId,
    required String note,
  }) async {
    final current = _tasks[taskId];
    if (current == null) throw StateError('Task not found');
    if (current.assigneeId != actorId &&
        current.createdById != actorId) {
      throw StateError('Not allowed to note this task');
    }
    final updated = current.copyWith(
      notes: [...current.notes, note.trim()],
      updatedAt: DateTime.now(),
    );
    _tasks[taskId] = updated;
    return updated;
  }

  static bool canView(UserModel user, WorkTask task) {
    if (Authorization.canAccessCompanyWide(user)) return true;
    if (user.role?.isDepartmentManager == true) {
      return Authorization.belongsToDepartment(user, task.departmentId);
    }
    return task.assigneeId == user.id;
  }
}
