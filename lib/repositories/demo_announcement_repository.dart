import 'package:usermanager/data/demo_workspace_data.dart';
import 'package:usermanager/models/announcement.dart';
import 'package:usermanager/repositories/announcement_repository.dart';

class DemoAnnouncementRepository implements AnnouncementRepository {
  DemoAnnouncementRepository() : _items = {};

  final Map<String, Announcement> _items;
  final Set<int> _seededDepartments = {};

  void _ensureSeed(int departmentId) {
    if (_seededDepartments.contains(departmentId)) return;
    for (final item
        in DemoWorkspaceData.announcementsForDepartment(departmentId)) {
      _items.putIfAbsent(item.id, () => item);
    }
    _seededDepartments.add(departmentId);
  }

  @override
  Future<List<Announcement>> forDepartment(int departmentId) async {
    _ensureSeed(departmentId);
    final list = _items.values
        .where((item) => item.departmentId == departmentId && item.isActive)
        .toList()
      ..sort((a, b) => b.publishedAt.compareTo(a.publishedAt));
    return list;
  }

  @override
  Future<Announcement> create(Announcement draft) async {
    _items[draft.id] = draft;
    return draft;
  }

  @override
  Future<Announcement> update(Announcement announcement) async {
    _items[announcement.id] = announcement;
    return announcement;
  }

  @override
  Future<void> delete(String announcementId) async {
    _items.remove(announcementId);
  }
}
