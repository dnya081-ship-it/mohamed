import 'package:usermanager/core/constants/api_endpoints.dart';
import 'package:usermanager/core/network/api_payload.dart';
import 'package:usermanager/core/utils/helpers.dart';
import 'package:usermanager/models/user_model.dart';
import 'package:usermanager/repositories/directory_repository.dart';
import 'package:usermanager/services/api_service.dart';

class ApiDirectoryRepository implements DirectoryRepository {
  ApiDirectoryRepository(this._api);

  final ApiService _api;

  @override
  Future<List<({int id, String name})>> departments() async {
    final json = await _api.get(ApiEndpoints.departments);
    return [
      for (final item in ApiPayload.asMapList(json))
        (
          id: Helpers.asInt(item['id']),
          name: Helpers.asString(item['name']),
        ),
    ];
  }

  @override
  Future<List<UserModel>> employeesForDepartment(int departmentId) async {
    final json = await _api.get(ApiEndpoints.departmentEmployees(departmentId));
    return ApiPayload.mapList(json, UserModel.fromJson);
  }

  @override
  Future<UserModel?> departmentHead(int departmentId) async {
    try {
      final json = await _api.get(ApiEndpoints.departmentHead(departmentId));
      final data = json['data'];
      if (data == null) return null;
      return UserModel.fromJson(ApiPayload.asMap(json));
    } catch (_) {
      return null;
    }
  }

  @override
  Future<List<UserModel>> departmentHeads() async {
    final json = await _api.get(ApiEndpoints.departmentHeads);
    return ApiPayload.mapList(json, UserModel.fromJson);
  }
}
