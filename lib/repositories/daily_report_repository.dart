import 'package:usermanager/models/daily_report.dart';
import 'package:usermanager/models/user_model.dart';

abstract class DailyReportRepository {
  Future<List<DailyReport>> forEmployee(int employeeId);

  Future<List<DailyReport>> forDepartment(int departmentId);

  Future<List<DailyReport>> all();

  Future<DailyReport?> findById(String id);

  Future<DailyReport> submit({
    required UserModel employee,
    required String summary,
    required List<DailyReportTaskEntry> entries,
    DateTime? date,
  });

  Future<DailyReport> markReviewed({
    required String reportId,
    required UserModel manager,
    String? comment,
  });
}
