import 'package:usermanager/core/constants/api_endpoints.dart';
import 'package:usermanager/core/network/api_payload.dart';
import 'package:usermanager/core/utils/helpers.dart';
import 'package:usermanager/models/app_notification.dart';
import 'package:usermanager/repositories/notification_repository.dart';
import 'package:usermanager/services/api_service.dart';

class ApiNotificationRepository implements NotificationRepository {
  ApiNotificationRepository(this._api);

  final ApiService _api;

  @override
  Future<List<AppNotification>> forRecipient(int recipientId) async {
    final json = await _api.get(
      ApiEndpoints.myNotifications,
      query: {'recipient_id': recipientId},
    );
    return ApiPayload.mapList(json, AppNotification.fromJson);
  }

  @override
  Future<AppNotification> push(AppNotification notification) async {
    // Prefer server-side fan-out; this endpoint is for clients that still
    // mirror the demo "push locally after mutation" pattern.
    final json = await _api.post(
      ApiEndpoints.notifications,
      data: notification.toJson()..remove('id'),
    );
    return AppNotification.fromJson(ApiPayload.asMap(json));
  }

  @override
  Future<void> markRead(String id) async {
    await _api.patch(ApiEndpoints.notificationRead(id));
  }

  @override
  Future<void> markAllRead(int recipientId) async {
    await _api.post(
      ApiEndpoints.myNotificationsReadAll,
      data: {'recipient_id': recipientId},
    );
  }

  @override
  Future<int> unreadCount(int recipientId) async {
    final json = await _api.get(
      ApiEndpoints.myNotificationsUnreadCount,
      query: {'recipient_id': recipientId},
    );
    final data = json['data'];
    if (data is Map) {
      return Helpers.asInt(data['count'] ?? data['unread'] ?? 0);
    }
    if (data is num) return data.toInt();
    return 0;
  }
}
