import 'package:usermanager/core/auth/authorization.dart';
import 'package:usermanager/data/demo_workspace_data.dart';
import 'package:usermanager/models/daily_report.dart';
import 'package:usermanager/models/user_model.dart';
import 'package:usermanager/repositories/daily_report_repository.dart';

class DemoDailyReportRepository implements DailyReportRepository {
  DemoDailyReportRepository({List<DailyReport>? seed})
      : _reports = {
          for (final r in seed ?? DemoWorkspaceData.seedReports()) r.id: r,
        };

  final Map<String, DailyReport> _reports;
  var _counter = 20;

  @override
  Future<List<DailyReport>> forEmployee(int employeeId) async {
    final list =
        _reports.values.where((r) => r.employeeId == employeeId).toList()
          ..sort((a, b) => b.submittedAt.compareTo(a.submittedAt));
    return list;
  }

  @override
  Future<List<DailyReport>> forDepartment(int departmentId) async {
    final list =
        _reports.values.where((r) => r.departmentId == departmentId).toList()
          ..sort((a, b) => b.submittedAt.compareTo(a.submittedAt));
    return list;
  }

  @override
  Future<List<DailyReport>> all() async {
    final list = _reports.values.toList()
      ..sort((a, b) => b.submittedAt.compareTo(a.submittedAt));
    return list;
  }

  @override
  Future<DailyReport?> findById(String id) async => _reports[id];

  @override
  Future<DailyReport> submit({
    required UserModel employee,
    required String summary,
    required List<DailyReportTaskEntry> entries,
    DateTime? date,
  }) async {
    if (employee.departmentId == null) {
      throw StateError('Employee has no department');
    }
    final now = DateTime.now();
    final day = date ?? DateTime(now.year, now.month, now.day);
    final id = 'dr-${_counter++}';
    final report = DailyReport(
      id: id,
      employeeId: employee.id,
      employeeName: employee.name,
      departmentId: employee.departmentId!,
      date: day,
      summary: summary.trim(),
      entries: entries,
      status: DailyReportStatus.submitted,
      submittedAt: now,
    );
    _reports[id] = report;
    return report;
  }

  @override
  Future<DailyReport> markReviewed({
    required String reportId,
    required UserModel manager,
    String? comment,
  }) async {
    final current = _reports[reportId];
    if (current == null) throw StateError('Report not found');
    if (!Authorization.canManageDepartment(
      manager,
      departmentId: current.departmentId,
    )) {
      throw StateError('Not allowed');
    }
    final updated = current.copyWith(
      status: DailyReportStatus.reviewed,
      managerComment: comment,
      reviewedAt: DateTime.now(),
      reviewedById: manager.id,
    );
    _reports[reportId] = updated;
    return updated;
  }
}
