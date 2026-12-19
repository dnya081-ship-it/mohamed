import 'package:usermanager/core/network/api_enums.dart';
import 'package:usermanager/core/utils/helpers.dart';
import 'package:usermanager/models/user_model.dart';

enum WorkTaskStatus {
  /// Newly assigned; waiting for employee acceptance.
  pendingAcceptance,
  accepted,
  rejected,
  inProgress,
  blocked,
  underReview,
  returned,
  completed,
  overdue,
}

enum WorkTaskPriority { high, medium, low }

class TaskHistoryEntry {
  const TaskHistoryEntry({
    required this.at,
    required this.from,
    required this.to,
    required this.actorId,
    this.note,
  });

  final DateTime at;
  final WorkTaskStatus from;
  final WorkTaskStatus to;
  final int actorId;
  final String? note;

  factory TaskHistoryEntry.fromJson(Map<String, dynamic> json) {
    return TaskHistoryEntry(
      at: Helpers.asDateTime(json['at'] ?? json['created_at']) ?? DateTime.now(),
      from: ApiEnums.parseWorkTaskStatus(json['from']),
      to: ApiEnums.parseWorkTaskStatus(json['to']),
      actorId: Helpers.asInt(json['actor_id'] ?? json['actorId']),
      note: Helpers.asString(json['note'], fallback: '').trim().isEmpty
          ? null
          : Helpers.asString(json['note']),
    );
  }

  Map<String, dynamic> toJson() => {
        'at': at.toIso8601String(),
        'from': ApiEnums.workTaskStatus(from),
        'to': ApiEnums.workTaskStatus(to),
        'actor_id': actorId,
        'note': note,
      };
}

/// Domain workspace task entity (demo + transitions).
/// Incoming push payload uses [TaskModel] in `task_model.dart`.
class WorkTask {
  const WorkTask({
    required this.id,
    required this.title,
    required this.description,
    required this.assigneeId,
    required this.assigneeName,
    required this.departmentId,
    required this.createdById,
    required this.createdByName,
    required this.priority,
    required this.status,
    required this.createdAt,
    required this.dueDate,
    this.updatedAt,
    this.notes = const [],
    this.rejectReason,
    this.blockReason,
    this.completionNote,
    this.history = const [],
  });

  final String id;
  final String title;
  final String description;
  final int assigneeId;
  final String assigneeName;
  final int departmentId;
  final int createdById;
  final String createdByName;
  final WorkTaskPriority priority;
  final WorkTaskStatus status;
  final DateTime createdAt;
  final DateTime dueDate;
  final DateTime? updatedAt;
  final List<String> notes;
  final String? rejectReason;
  final String? blockReason;
  final String? completionNote;
  final List<TaskHistoryEntry> history;

  WorkTask copyWith({
    WorkTaskStatus? status,
    DateTime? updatedAt,
    List<String>? notes,
    String? rejectReason,
    String? blockReason,
    String? completionNote,
    List<TaskHistoryEntry>? history,
    String? title,
    String? description,
    DateTime? dueDate,
    WorkTaskPriority? priority,
    int? assigneeId,
    String? assigneeName,
  }) {
    return WorkTask(
      id: id,
      title: title ?? this.title,
      description: description ?? this.description,
      assigneeId: assigneeId ?? this.assigneeId,
      assigneeName: assigneeName ?? this.assigneeName,
      departmentId: departmentId,
      createdById: createdById,
      createdByName: createdByName,
      priority: priority ?? this.priority,
      status: status ?? this.status,
      createdAt: createdAt,
      dueDate: dueDate ?? this.dueDate,
      updatedAt: updatedAt ?? this.updatedAt,
      notes: notes ?? this.notes,
      rejectReason: rejectReason ?? this.rejectReason,
      blockReason: blockReason ?? this.blockReason,
      completionNote: completionNote ?? this.completionNote,
      history: history ?? this.history,
    );
  }

  factory WorkTask.fromJson(Map<String, dynamic> json) {
    final notesRaw = json['notes'];
    final historyRaw = json['history'];
    return WorkTask(
      id: Helpers.asString(json['id']),
      title: Helpers.asString(json['title']),
      description: Helpers.asString(json['description']),
      assigneeId: Helpers.asInt(json['assignee_id'] ?? json['assigneeId']),
      assigneeName: Helpers.asString(
        json['assignee_name'] ?? json['assigneeName'],
      ),
      departmentId: Helpers.asInt(
        json['department_id'] ?? json['departmentId'],
      ),
      createdById: Helpers.asInt(
        json['created_by_id'] ?? json['createdById'],
      ),
      createdByName: Helpers.asString(
        json['created_by_name'] ?? json['createdByName'],
      ),
      priority: ApiEnums.parseWorkTaskPriority(json['priority']),
      status: ApiEnums.parseWorkTaskStatus(json['status']),
      createdAt: Helpers.asDateTime(json['created_at'] ?? json['createdAt']) ??
          DateTime.now(),
      dueDate: Helpers.asDateTime(json['due_date'] ?? json['dueDate']) ??
          DateTime.now(),
      updatedAt: Helpers.asDateTime(json['updated_at'] ?? json['updatedAt']),
      notes: notesRaw is List
          ? [
              for (final n in notesRaw) Helpers.asString(n),
            ]
          : const [],
      rejectReason: _opt(json['reject_reason'] ?? json['rejectReason']),
      blockReason: _opt(json['block_reason'] ?? json['blockReason']),
      completionNote: _opt(json['completion_note'] ?? json['completionNote']),
      history: historyRaw is List
          ? [
              for (final h in historyRaw)
                if (h is Map)
                  TaskHistoryEntry.fromJson(Map<String, dynamic>.from(h)),
            ]
          : const [],
    );
  }

  Map<String, dynamic> toJson() => {
        'id': id,
        'title': title,
        'description': description,
        'assignee_id': assigneeId,
        'assignee_name': assigneeName,
        'department_id': departmentId,
        'created_by_id': createdById,
        'created_by_name': createdByName,
        'priority': ApiEnums.workTaskPriority(priority),
        'status': ApiEnums.workTaskStatus(status),
        'created_at': createdAt.toIso8601String(),
        'due_date': dueDate.toIso8601String(),
        'updated_at': updatedAt?.toIso8601String(),
        'notes': notes,
        'reject_reason': rejectReason,
        'block_reason': blockReason,
        'completion_note': completionNote,
        'history': [for (final h in history) h.toJson()],
      };

  static String? _opt(Object? value) {
    final text = Helpers.asString(value, fallback: '').trim();
    return text.isEmpty ? null : text;
  }
}

class EmployeeTaskStats {
  const EmployeeTaskStats({
    required this.total,
    required this.completed,
    required this.inProgress,
    required this.overdue,
    this.blocked = 0,
    this.neu = 0,
    this.underReview = 0,
    this.rejected = 0,
    this.returned = 0,
  });

  final int total;
  final int completed;
  final int inProgress;
  final int overdue;
  final int blocked;
  /// Newly assigned / awaiting acceptance.
  final int neu;
  final int underReview;
  final int rejected;
  final int returned;

  /// Blocked + overdue — "stalled" in the dashboard stats card.
  int get stalled => blocked + overdue;

  double get completionRate => total == 0 ? 0 : completed / total;

  factory EmployeeTaskStats.fromTasks(Iterable<WorkTask> tasks) {
    var completed = 0;
    var inProgress = 0;
    var overdue = 0;
    var blocked = 0;
    var neu = 0;
    var underReview = 0;
    var rejected = 0;
    var returned = 0;
    var total = 0;
    for (final task in tasks) {
      total++;
      switch (task.status) {
        case WorkTaskStatus.completed:
          completed++;
        case WorkTaskStatus.inProgress:
        case WorkTaskStatus.accepted:
          inProgress++;
        case WorkTaskStatus.returned:
          returned++;
          inProgress++;
        case WorkTaskStatus.overdue:
          overdue++;
        case WorkTaskStatus.blocked:
          blocked++;
        case WorkTaskStatus.pendingAcceptance:
          neu++;
        case WorkTaskStatus.rejected:
          rejected++;
        case WorkTaskStatus.underReview:
          underReview++;
      }
    }
    return EmployeeTaskStats(
      total: total,
      completed: completed,
      inProgress: inProgress,
      overdue: overdue,
      blocked: blocked,
      neu: neu,
      underReview: underReview,
      rejected: rejected,
      returned: returned,
    );
  }
}

/// Per-employee rollup for department manager staff section.
class StaffPerformance {
  const StaffPerformance({
    required this.employee,
    required this.stats,
  });

  final UserModel employee;
  final EmployeeTaskStats stats;
}

/// Allowed status transitions (employee + manager paths).
class TaskTransitions {
  const TaskTransitions._();

  static const Map<WorkTaskStatus, Set<WorkTaskStatus>> _allowed = {
    WorkTaskStatus.pendingAcceptance: {
      WorkTaskStatus.accepted,
      WorkTaskStatus.rejected,
    },
    WorkTaskStatus.accepted: {
      WorkTaskStatus.inProgress,
      WorkTaskStatus.blocked,
    },
    WorkTaskStatus.returned: {
      WorkTaskStatus.inProgress,
      WorkTaskStatus.blocked,
    },
    WorkTaskStatus.inProgress: {
      WorkTaskStatus.blocked,
      WorkTaskStatus.underReview,
      WorkTaskStatus.completed,
    },
    WorkTaskStatus.blocked: {
      WorkTaskStatus.inProgress,
      WorkTaskStatus.underReview,
    },
    WorkTaskStatus.underReview: {
      WorkTaskStatus.completed,
      WorkTaskStatus.returned,
    },
    WorkTaskStatus.rejected: {},
    WorkTaskStatus.completed: {},
    WorkTaskStatus.overdue: {
      WorkTaskStatus.inProgress,
      WorkTaskStatus.blocked,
      WorkTaskStatus.underReview,
      WorkTaskStatus.completed,
    },
  };

  static bool canTransition(WorkTaskStatus from, WorkTaskStatus to) {
    return _allowed[from]?.contains(to) ?? false;
  }

  static Set<WorkTaskStatus> allowedFrom(WorkTaskStatus from) {
    return _allowed[from] ?? const {};
  }
}
