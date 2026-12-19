import 'package:usermanager/models/app_notification.dart';

abstract class NotificationRepository {
  Future<List<AppNotification>> forRecipient(int recipientId);

  Future<AppNotification> push(AppNotification notification);

  Future<void> markRead(String id);

  Future<void> markAllRead(int recipientId);

  Future<int> unreadCount(int recipientId);
}
