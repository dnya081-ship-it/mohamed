import 'package:usermanager/models/assistance_request.dart';
import 'package:usermanager/models/user_model.dart';

abstract class AssistanceRepository {
  Future<List<AssistanceRequest>> forDepartment(int departmentId);

  Future<AssistanceRequest> create({
    required UserModel fromUser,
    required int toDepartmentId,
    required String details,
  });

  Future<AssistanceRequest> update(AssistanceRequest request);
}
