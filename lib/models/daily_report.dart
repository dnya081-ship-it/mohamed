import 'package:usermanager/core/network/api_enums.dart';
import 'package:usermanager/core/utils/helpers.dart';

enum DailyReportStatus { submitted, reviewed }

class DailyReportTaskEntry {
  const DailyReportTaskEntry({
    required this.taskId,
    required this.taskTitle,
    required this.workDone,
    this.issues,
  });

  final String taskId;
  final String taskTitle;
  final String workDone;
  final String? issues;

  DailyReportTaskEntry copyWith({String? workDone, String? issues}) {
    return DailyReportTaskEntry(
      taskId: taskId,
      taskTitle: taskTitle,
      workDone: workDone ?? this.workDone,
      issues: issues ?? this.issues,
    );
  }

  factory DailyReportTaskEntry.fromJson(Map<String, dynamic> json) {
    return DailyReportTaskEntry(
      taskId: Helpers.asString(json['task_id'] ?? json['taskId']),
      taskTitle: Helpers.asString(json['task_title'] ?? json['taskTitle']),
      workDone: Helpers.asString(json['work_done'] ?? json['workDone']),
      issues: _opt(json['issues']),
    );
  }

  Map<String, dynamic> toJson() => {
        'task_id': taskId,
        'task_title': taskTitle,
        'work_done': workDone,
        'issues': issues,
      };

  static String? _opt(Object? value) {
    final text = Helpers.asString(value, fallback: '').trim();
    return text.isEmpty ? null : text;
  }
}

class DailyReport {
  const DailyReport({
    required this.id,
    required this.employeeId,
    required this.employeeName,
    required this.departmentId,
    required this.date,
    required this.summary,
    required this.entries,
    required this.status,
    required this.submittedAt,
    this.managerComment,
    this.reviewedAt,
    this.reviewedById,
  });

  final String id;
  final int employeeId;
  final String employeeName;
  final int departmentId;
  final DateTime date;
  final String summary;
  final List<DailyReportTaskEntry> entries;
  final DailyReportStatus status;
  final DateTime submittedAt;
  final String? managerComment;
  final DateTime? reviewedAt;
  final int? reviewedById;

  DailyReport copyWith({
    DailyReportStatus? status,
    String? managerComment,
    DateTime? reviewedAt,
    int? reviewedById,
  }) {
    return DailyReport(
      id: id,
      employeeId: employeeId,
      employeeName: employeeName,
      departmentId: departmentId,
      date: date,
      summary: summary,
      entries: entries,
      status: status ?? this.status,
      submittedAt: submittedAt,
      managerComment: managerComment ?? this.managerComment,
      reviewedAt: reviewedAt ?? this.reviewedAt,
      reviewedById: reviewedById ?? this.reviewedById,
    );
  }

  factory DailyReport.fromJson(Map<String, dynamic> json) {
    final entriesRaw = json['entries'];
    return DailyReport(
      id: Helpers.asString(json['id']),
      employeeId: Helpers.asInt(json['employee_id'] ?? json['employeeId']),
      employeeName: Helpers.asString(
        json['employee_name'] ?? json['employeeName'],
      ),
      departmentId: Helpers.asInt(
        json['department_id'] ?? json['departmentId'],
      ),
      date: Helpers.asDateTime(json['date']) ?? DateTime.now(),
      summary: Helpers.asString(json['summary']),
      entries: entriesRaw is List
          ? [
              for (final e in entriesRaw)
                if (e is Map)
                  DailyReportTaskEntry.fromJson(Map<String, dynamic>.from(e)),
            ]
          : const [],
      status: ApiEnums.parseDailyReportStatus(json['status']),
      submittedAt:
          Helpers.asDateTime(json['submitted_at'] ?? json['submittedAt']) ??
              DateTime.now(),
      managerComment: _opt(json['manager_comment'] ?? json['managerComment']),
      reviewedAt: Helpers.asDateTime(json['reviewed_at'] ?? json['reviewedAt']),
      reviewedById: Helpers.asIntOrNull(
        json['reviewed_by_id'] ?? json['reviewedById'],
      ),
    );
  }

  Map<String, dynamic> toJson() => {
        'id': id,
        'employee_id': employeeId,
        'employee_name': employeeName,
        'department_id': departmentId,
        'date': date.toIso8601String(),
        'summary': summary,
        'entries': [for (final e in entries) e.toJson()],
        'status': ApiEnums.dailyReportStatus(status),
        'submitted_at': submittedAt.toIso8601String(),
        'manager_comment': managerComment,
        'reviewed_at': reviewedAt?.toIso8601String(),
        'reviewed_by_id': reviewedById,
      };

  static String? _opt(Object? value) {
    final text = Helpers.asString(value, fallback: '').trim();
    return text.isEmpty ? null : text;
  }
}
