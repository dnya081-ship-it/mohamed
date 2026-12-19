import 'package:usermanager/core/constants/api_endpoints.dart';
import 'package:usermanager/core/network/api_enums.dart';
import 'package:usermanager/core/network/api_payload.dart';
import 'package:usermanager/models/assistance_request.dart';
import 'package:usermanager/models/user_model.dart';
import 'package:usermanager/repositories/assistance_repository.dart';
import 'package:usermanager/services/api_service.dart';

class ApiAssistanceRepository implements AssistanceRepository {
  ApiAssistanceRepository(this._api);

  final ApiService _api;

  @override
  Future<List<AssistanceRequest>> forDepartment(int departmentId) async {
    final json = await _api.get(ApiEndpoints.departmentAssistance(departmentId));
    return ApiPayload.mapList(json, AssistanceRequest.fromJson);
  }

  @override
  Future<AssistanceRequest> create({
    required UserModel fromUser,
    required int toDepartmentId,
    required String details,
  }) async {
    final json = await _api.post(
      ApiEndpoints.assistanceRequests,
      data: {
        'to_department_id': toDepartmentId,
        'details': details.trim(),
      },
    );
    return AssistanceRequest.fromJson(ApiPayload.asMap(json));
  }

  @override
  Future<AssistanceRequest> update(AssistanceRequest request) async {
    final json = await _api.patch(
      ApiEndpoints.assistanceRequest(request.id),
      data: {
        'status': ApiEnums.assistanceStatus(request.status),
        if (request.managerNote != null) 'manager_note': request.managerNote,
        if (request.helperUserId != null)
          'helper_user_id': request.helperUserId,
        if (request.helperUserName != null)
          'helper_user_name': request.helperUserName,
      },
    );
    return AssistanceRequest.fromJson(ApiPayload.asMap(json));
  }
}
