import 'package:usermanager/models/gm_department_note.dart';
import 'package:usermanager/models/user_model.dart';
import 'package:usermanager/repositories/gm_note_repository.dart';

class DemoGmNoteRepository implements GmNoteRepository {
  final List<GmDepartmentNote> _notes = [];
  var _counter = 1;

  @override
  Future<List<GmDepartmentNote>> forSender(int fromUserId) async {
    return _notes.where((n) => n.fromUserId == fromUserId).toList()
      ..sort((a, b) => b.createdAt.compareTo(a.createdAt));
  }

  @override
  Future<GmDepartmentNote> send({
    required UserModel from,
    required UserModel toHead,
    required int departmentId,
    required String departmentName,
    required String body,
  }) async {
    final note = GmDepartmentNote(
      id: 'gm-note-${_counter++}',
      fromUserId: from.id,
      fromUserName: from.name,
      toUserId: toHead.id,
      toUserName: toHead.name,
      departmentId: departmentId,
      departmentName: departmentName,
      body: body.trim(),
      createdAt: DateTime.now(),
    );
    _notes.insert(0, note);
    return note;
  }
}
