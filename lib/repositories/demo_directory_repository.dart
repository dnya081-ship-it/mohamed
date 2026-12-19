import 'package:usermanager/data/demo_workspace_data.dart';
import 'package:usermanager/models/user_model.dart';
import 'package:usermanager/repositories/directory_repository.dart';

class DemoDirectoryRepository implements DirectoryRepository {
  DemoDirectoryRepository({this.useDemoDirectory = true});

  /// When false (production without API), directory APIs return empty sets.
  final bool useDemoDirectory;

  @override
  Future<List<({int id, String name})>> departments() async =>
      useDemoDirectory ? DemoWorkspaceData.departments : const [];

  @override
  Future<List<UserModel>> employeesForDepartment(int departmentId) async {
    if (!useDemoDirectory) return const [];
    return DemoWorkspaceData.departmentEmployees
        .where((e) => e.departmentId == departmentId)
        .toList();
  }

  @override
  Future<UserModel?> departmentHead(int departmentId) async =>
      useDemoDirectory
          ? DemoWorkspaceData.headForDepartment(departmentId)
          : null;

  @override
  Future<List<UserModel>> departmentHeads() async =>
      useDemoDirectory ? DemoWorkspaceData.departmentHeads : const [];
}
