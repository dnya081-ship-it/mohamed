import 'package:usermanager/data/demo_workspace_data.dart';
import 'package:usermanager/models/app_notification.dart';
import 'package:usermanager/repositories/notification_repository.dart';

class DemoNotificationRepository implements NotificationRepository {
  DemoNotificationRepository({List<AppNotification>? seed})
      : _items = {
          for (final n in seed ?? DemoWorkspaceData.seedNotifications())
            n.id: n,
        };

  final Map<String, AppNotification> _items;
  var _counter = 50;

  @override
  Future<List<AppNotification>> forRecipient(int recipientId) async {
    final list =
        _items.values.where((n) => n.recipientId == recipientId).toList()
          ..sort((a, b) => b.createdAt.compareTo(a.createdAt));
    return list;
  }

  @override
  Future<AppNotification> push(AppNotification notification) async {
    final withId = notification.id.isEmpty
        ? AppNotification(
            id: 'nt-${_counter++}',
            recipientId: notification.recipientId,
            title: notification.title,
            body: notification.body,
            kind: notification.kind,
            createdAt: notification.createdAt,
            departmentId: notification.departmentId,
            read: notification.read,
            payloadId: notification.payloadId,
          )
        : notification;
    _items[withId.id] = withId;
    return withId;
  }

  @override
  Future<void> markRead(String id) async {
    final current = _items[id];
    if (current == null) return;
    _items[id] = current.copyWith(read: true);
  }

  @override
  Future<void> markAllRead(int recipientId) async {
    for (final entry in _items.entries) {
      if (entry.value.recipientId == recipientId && !entry.value.read) {
        _items[entry.key] = entry.value.copyWith(read: true);
      }
    }
  }

  @override
  Future<int> unreadCount(int recipientId) async {
    return _items.values
        .where((n) => n.recipientId == recipientId && !n.read)
        .length;
  }
}
