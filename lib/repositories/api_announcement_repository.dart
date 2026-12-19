import 'package:usermanager/core/constants/api_endpoints.dart';
import 'package:usermanager/core/network/api_enums.dart';
import 'package:usermanager/core/network/api_payload.dart';
import 'package:usermanager/models/announcement.dart';
import 'package:usermanager/repositories/announcement_repository.dart';
import 'package:usermanager/services/api_service.dart';

class ApiAnnouncementRepository implements AnnouncementRepository {
  ApiAnnouncementRepository(this._api);

  final ApiService _api;

  @override
  Future<List<Announcement>> forDepartment(int departmentId) async {
    final json =
        await _api.get(ApiEndpoints.departmentAnnouncements(departmentId));
    return ApiPayload.mapList(json, Announcement.fromJson);
  }

  @override
  Future<Announcement> create(Announcement draft) async {
    final json = await _api.post(
      ApiEndpoints.departmentAnnouncements(draft.departmentId),
      data: {
        'title': draft.title,
        'content': draft.content,
        'kind': ApiEnums.announcementKind(draft.kind),
        'priority': ApiEnums.announcementPriority(draft.priority),
        if (draft.imageUrl != null) 'image_url': draft.imageUrl,
        if (draft.expiresAt != null)
          'expires_at': draft.expiresAt!.toIso8601String(),
      },
    );
    return Announcement.fromJson(ApiPayload.asMap(json));
  }

  @override
  Future<Announcement> update(Announcement announcement) async {
    final json = await _api.put(
      ApiEndpoints.announcement(announcement.id),
      data: announcement.toJson(),
    );
    return Announcement.fromJson(ApiPayload.asMap(json));
  }

  @override
  Future<void> delete(String announcementId) async {
    await _api.delete(ApiEndpoints.announcement(announcementId));
  }
}
