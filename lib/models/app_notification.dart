import 'package:usermanager/core/network/api_enums.dart';
import 'package:usermanager/core/utils/helpers.dart';

enum AppNotificationKind {
  taskAssigned,
  taskStatusChanged,
  announcement,
  assistance,
  dailyReport,
  general,
}

class AppNotification {
  const AppNotification({
    required this.id,
    required this.recipientId,
    required this.title,
    required this.body,
    required this.kind,
    required this.createdAt,
    this.departmentId,
    this.read = false,
    this.payloadId,
  });

  final String id;
  final int recipientId;
  final String title;
  final String body;
  final AppNotificationKind kind;
  final DateTime createdAt;
  final int? departmentId;
  final bool read;
  final String? payloadId;

  AppNotification copyWith({bool? read}) {
    return AppNotification(
      id: id,
      recipientId: recipientId,
      title: title,
      body: body,
      kind: kind,
      createdAt: createdAt,
      departmentId: departmentId,
      read: read ?? this.read,
      payloadId: payloadId,
    );
  }

  factory AppNotification.fromJson(Map<String, dynamic> json) {
    return AppNotification(
      id: Helpers.asString(json['id']),
      recipientId: Helpers.asInt(
        json['recipient_id'] ?? json['recipientId'],
      ),
      title: Helpers.asString(json['title']),
      body: Helpers.asString(json['body']),
      kind: ApiEnums.parseNotificationKind(json['kind']),
      createdAt:
          Helpers.asDateTime(json['created_at'] ?? json['createdAt']) ??
              DateTime.now(),
      departmentId: Helpers.asIntOrNull(
        json['department_id'] ?? json['departmentId'],
      ),
      read: json['read'] == true || json['read'] == 1 || json['is_read'] == true,
      payloadId: _opt(json['payload_id'] ?? json['payloadId']),
    );
  }

  Map<String, dynamic> toJson() => {
        'id': id,
        'recipient_id': recipientId,
        'title': title,
        'body': body,
        'kind': ApiEnums.notificationKind(kind),
        'created_at': createdAt.toIso8601String(),
        'department_id': departmentId,
        'read': read,
        'payload_id': payloadId,
      };

  static String? _opt(Object? value) {
    final text = Helpers.asString(value, fallback: '').trim();
    return text.isEmpty ? null : text;
  }
}
