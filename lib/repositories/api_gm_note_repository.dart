import 'package:usermanager/core/constants/api_endpoints.dart';
import 'package:usermanager/core/network/api_payload.dart';
import 'package:usermanager/models/gm_department_note.dart';
import 'package:usermanager/models/user_model.dart';
import 'package:usermanager/repositories/gm_note_repository.dart';
import 'package:usermanager/services/api_service.dart';

class ApiGmNoteRepository implements GmNoteRepository {
  ApiGmNoteRepository(this._api);

  final ApiService _api;

  @override
  Future<List<GmDepartmentNote>> forSender(int fromUserId) async {
    final json = await _api.get(
      ApiEndpoints.myGmNotesSent,
      query: {'from_user_id': fromUserId},
    );
    return ApiPayload.mapList(json, GmDepartmentNote.fromJson);
  }

  @override
  Future<GmDepartmentNote> send({
    required UserModel from,
    required UserModel toHead,
    required int departmentId,
    required String departmentName,
    required String body,
  }) async {
    final json = await _api.post(
      ApiEndpoints.gmNotes,
      data: {
        'department_id': departmentId,
        'body': body.trim(),
        // Optional hints — server should resolve head if omitted.
        'to_user_id': toHead.id,
        'department_name': departmentName,
      },
    );
    return GmDepartmentNote.fromJson(ApiPayload.asMap(json));
  }
}
