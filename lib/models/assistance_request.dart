import 'package:usermanager/core/network/api_enums.dart';
import 'package:usermanager/core/utils/helpers.dart';

enum AssistanceRequestStatus {
  /// Awaiting decision from the requesting department's manager.
  pendingManager,
  /// From-dept manager approved; awaiting receiving department manager.
  pendingReceivingManager,
  /// Legacy / from-dept approved marker (treated like pendingReceivingManager).
  approved,
  rejected,
  pendingHelper,
  helperAccepted,
  helperRejected,
  closed,
}

/// Cross-department assistance request (demo + workspace).
class AssistanceRequest {
  const AssistanceRequest({
    required this.id,
    required this.fromDepartmentId,
    required this.toDepartmentId,
    required this.fromUserId,
    required this.fromUserName,
    required this.details,
    required this.createdAt,
    this.status = AssistanceRequestStatus.pendingManager,
    this.fromDepartmentName,
    this.toDepartmentName,
    this.taskId,
    this.taskTitle,
    this.helperUserId,
    this.helperUserName,
    this.managerNote,
    this.decisionAt,
  });

  final String id;
  final int fromDepartmentId;
  final int toDepartmentId;
  final int fromUserId;
  final String fromUserName;
  final String details;
  final DateTime createdAt;
  final AssistanceRequestStatus status;
  final String? fromDepartmentName;
  final String? toDepartmentName;
  final String? taskId;
  final String? taskTitle;
  final int? helperUserId;
  final String? helperUserName;
  final String? managerNote;
  final DateTime? decisionAt;

  bool get isOutgoingFor => true;

  AssistanceRequest copyWith({
    AssistanceRequestStatus? status,
    int? helperUserId,
    String? helperUserName,
    String? managerNote,
    DateTime? decisionAt,
  }) {
    return AssistanceRequest(
      id: id,
      fromDepartmentId: fromDepartmentId,
      toDepartmentId: toDepartmentId,
      fromUserId: fromUserId,
      fromUserName: fromUserName,
      details: details,
      createdAt: createdAt,
      status: status ?? this.status,
      fromDepartmentName: fromDepartmentName,
      toDepartmentName: toDepartmentName,
      taskId: taskId,
      taskTitle: taskTitle,
      helperUserId: helperUserId ?? this.helperUserId,
      helperUserName: helperUserName ?? this.helperUserName,
      managerNote: managerNote ?? this.managerNote,
      decisionAt: decisionAt ?? this.decisionAt,
    );
  }

  factory AssistanceRequest.fromJson(Map<String, dynamic> json) {
    return AssistanceRequest(
      id: Helpers.asString(json['id']),
      fromDepartmentId: Helpers.asInt(
        json['from_department_id'] ?? json['fromDepartmentId'],
      ),
      toDepartmentId: Helpers.asInt(
        json['to_department_id'] ?? json['toDepartmentId'],
      ),
      fromUserId: Helpers.asInt(json['from_user_id'] ?? json['fromUserId']),
      fromUserName: Helpers.asString(
        json['from_user_name'] ?? json['fromUserName'],
      ),
      details: Helpers.asString(json['details']),
      createdAt:
          Helpers.asDateTime(json['created_at'] ?? json['createdAt']) ??
              DateTime.now(),
      status: ApiEnums.parseAssistanceStatus(json['status']),
      fromDepartmentName: _opt(
        json['from_department_name'] ?? json['fromDepartmentName'],
      ),
      toDepartmentName: _opt(
        json['to_department_name'] ?? json['toDepartmentName'],
      ),
      taskId: _opt(json['task_id'] ?? json['taskId']),
      taskTitle: _opt(json['task_title'] ?? json['taskTitle']),
      helperUserId: Helpers.asIntOrNull(
        json['helper_user_id'] ?? json['helperUserId'],
      ),
      helperUserName: _opt(
        json['helper_user_name'] ?? json['helperUserName'],
      ),
      managerNote: _opt(json['manager_note'] ?? json['managerNote']),
      decisionAt: Helpers.asDateTime(json['decision_at'] ?? json['decisionAt']),
    );
  }

  Map<String, dynamic> toJson() => {
        'id': id,
        'from_department_id': fromDepartmentId,
        'to_department_id': toDepartmentId,
        'from_user_id': fromUserId,
        'from_user_name': fromUserName,
        'details': details,
        'created_at': createdAt.toIso8601String(),
        'status': ApiEnums.assistanceStatus(status),
        'from_department_name': fromDepartmentName,
        'to_department_name': toDepartmentName,
        'task_id': taskId,
        'task_title': taskTitle,
        'helper_user_id': helperUserId,
        'helper_user_name': helperUserName,
        'manager_note': managerNote,
        'decision_at': decisionAt?.toIso8601String(),
      };

  static String? _opt(Object? value) {
    final text = Helpers.asString(value, fallback: '').trim();
    return text.isEmpty ? null : text;
  }
}
