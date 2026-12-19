import 'package:usermanager/core/network/api_enums.dart';
import 'package:usermanager/core/utils/helpers.dart';

enum AnnouncementKind { text, image }

/// Department-scoped announcement. Managed by department managers.
class Announcement {
  const Announcement({
    required this.id,
    required this.departmentId,
    required this.title,
    required this.content,
    required this.kind,
    required this.createdById,
    required this.createdByName,
    required this.publishedAt,
    this.imageUrl,
    this.expiresAt,
    this.priority = AnnouncementPriority.normal,
  });

  final String id;
  final int departmentId;
  final String title;
  final String content;
  final AnnouncementKind kind;
  final String? imageUrl;
  final int createdById;
  final String createdByName;
  final DateTime publishedAt;
  final DateTime? expiresAt;
  final AnnouncementPriority priority;

  bool get isActive {
    if (expiresAt == null) return true;
    return !expiresAt!.isBefore(DateTime.now());
  }

  factory Announcement.fromJson(Map<String, dynamic> json) {
    return Announcement(
      id: Helpers.asString(json['id']),
      departmentId: Helpers.asInt(
        json['department_id'] ?? json['departmentId'],
      ),
      title: Helpers.asString(json['title']),
      content: Helpers.asString(json['content'] ?? json['body']),
      kind: ApiEnums.parseAnnouncementKind(json['kind']),
      createdById: Helpers.asInt(
        json['created_by_id'] ?? json['createdById'],
      ),
      createdByName: Helpers.asString(
        json['created_by_name'] ?? json['createdByName'],
      ),
      publishedAt:
          Helpers.asDateTime(json['published_at'] ?? json['publishedAt']) ??
              DateTime.now(),
      imageUrl: _opt(json['image_url'] ?? json['imageUrl']),
      expiresAt: Helpers.asDateTime(json['expires_at'] ?? json['expiresAt']),
      priority: ApiEnums.parseAnnouncementPriority(json['priority']),
    );
  }

  Map<String, dynamic> toJson() => {
        'id': id,
        'department_id': departmentId,
        'title': title,
        'content': content,
        'kind': ApiEnums.announcementKind(kind),
        'image_url': imageUrl,
        'created_by_id': createdById,
        'created_by_name': createdByName,
        'published_at': publishedAt.toIso8601String(),
        'expires_at': expiresAt?.toIso8601String(),
        'priority': ApiEnums.announcementPriority(priority),
      };

  static String? _opt(Object? value) {
    final text = Helpers.asString(value, fallback: '').trim();
    return text.isEmpty ? null : text;
  }
}

enum AnnouncementPriority { normal, high, urgent }
