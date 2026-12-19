import 'package:usermanager/models/user_model.dart';

/// Org directory — swap DemoDirectoryRepository for an API implementation later.
abstract class DirectoryRepository {
  Future<List<({int id, String name})>> departments();

  Future<List<UserModel>> employeesForDepartment(int departmentId);

  Future<UserModel?> departmentHead(int departmentId);

  Future<List<UserModel>> departmentHeads();
}
