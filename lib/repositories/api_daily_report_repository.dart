import 'package:usermanager/core/constants/api_endpoints.dart';
import 'package:usermanager/core/network/api_payload.dart';
import 'package:usermanager/models/daily_report.dart';
import 'package:usermanager/models/user_model.dart';
import 'package:usermanager/repositories/daily_report_repository.dart';
import 'package:usermanager/services/api_service.dart';

class ApiDailyReportRepository implements DailyReportRepository {
  ApiDailyReportRepository(this._api);

  final ApiService _api;

  @override
  Future<List<DailyReport>> forEmployee(int employeeId) async {
    final json = await _api.get(
      ApiEndpoints.myDailyReports,
      query: {'employee_id': employeeId},
    );
    return ApiPayload.mapList(json, DailyReport.fromJson);
  }

  @override
  Future<List<DailyReport>> forDepartment(int departmentId) async {
    final json =
        await _api.get(ApiEndpoints.departmentDailyReports(departmentId));
    return ApiPayload.mapList(json, DailyReport.fromJson);
  }

  @override
  Future<List<DailyReport>> all() async {
    final json = await _api.get(ApiEndpoints.dailyReports);
    return ApiPayload.mapList(json, DailyReport.fromJson);
  }

  @override
  Future<DailyReport?> findById(String id) async {
    try {
      final json = await _api.get(ApiEndpoints.dailyReport(id));
      return DailyReport.fromJson(ApiPayload.asMap(json));
    } catch (_) {
      return null;
    }
  }

  @override
  Future<DailyReport> submit({
    required UserModel employee,
    required String summary,
    required List<DailyReportTaskEntry> entries,
    DateTime? date,
  }) async {
    final json = await _api.post(
      ApiEndpoints.dailyReports,
      data: {
        'summary': summary.trim(),
        'entries': [for (final e in entries) e.toJson()],
        if (date != null) 'date': date.toIso8601String(),
      },
    );
    return DailyReport.fromJson(ApiPayload.asMap(json));
  }

  @override
  Future<DailyReport> markReviewed({
    required String reportId,
    required UserModel manager,
    String? comment,
  }) async {
    final json = await _api.post(
      ApiEndpoints.reviewDailyReport(reportId),
      data: {
        if (comment != null && comment.trim().isNotEmpty)
          'comment': comment.trim(),
      },
    );
    return DailyReport.fromJson(ApiPayload.asMap(json));
  }
}
