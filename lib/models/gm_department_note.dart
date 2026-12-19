import 'package:usermanager/core/utils/helpers.dart';

/// GM → department-head advisory note.
class GmDepartmentNote {
  const GmDepartmentNote({
    required this.id,
    required this.fromUserId,
    required this.fromUserName,
    required this.toUserId,
    required this.toUserName,
    required this.departmentId,
    required this.departmentName,
    required this.body,
    required this.createdAt,
  });

  final String id;
  final int fromUserId;
  final String fromUserName;
  final int toUserId;
  final String toUserName;
  final int departmentId;
  final String departmentName;
  final String body;
  final DateTime createdAt;

  factory GmDepartmentNote.fromJson(Map<String, dynamic> json) {
    return GmDepartmentNote(
      id: Helpers.asString(json['id']),
      fromUserId: Helpers.asInt(json['from_user_id'] ?? json['fromUserId']),
      fromUserName: Helpers.asString(
        json['from_user_name'] ?? json['fromUserName'],
      ),
      toUserId: Helpers.asInt(json['to_user_id'] ?? json['toUserId']),
      toUserName: Helpers.asString(json['to_user_name'] ?? json['toUserName']),
      departmentId: Helpers.asInt(
        json['department_id'] ?? json['departmentId'],
      ),
      departmentName: Helpers.asString(
        json['department_name'] ?? json['departmentName'],
      ),
      body: Helpers.asString(json['body']),
      createdAt:
          Helpers.asDateTime(json['created_at'] ?? json['createdAt']) ??
              DateTime.now(),
    );
  }

  Map<String, dynamic> toJson() => {
        'id': id,
        'from_user_id': fromUserId,
        'from_user_name': fromUserName,
        'to_user_id': toUserId,
        'to_user_name': toUserName,
        'department_id': departmentId,
        'department_name': departmentName,
        'body': body,
        'created_at': createdAt.toIso8601String(),
      };
}
