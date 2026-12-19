import 'package:usermanager/models/gm_department_note.dart';
import 'package:usermanager/models/user_model.dart';

/// GM → department-head notes. Demo keeps them in memory until Backend exists.
abstract class GmNoteRepository {
  Future<List<GmDepartmentNote>> forSender(int fromUserId);

  Future<GmDepartmentNote> send({
    required UserModel from,
    required UserModel toHead,
    required int departmentId,
    required String departmentName,
    required String body,
  });
}
