import 'package:usermanager/models/announcement.dart';

abstract class AnnouncementRepository {
  Future<List<Announcement>> forDepartment(int departmentId);

  /// Manager APIs — ready for Laravel wiring later.
  Future<Announcement> create(Announcement draft);

  Future<Announcement> update(Announcement announcement);

  Future<void> delete(String announcementId);
}
