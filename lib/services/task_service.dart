import 'package:usermanager/core/constants/api_endpoints.dart';
import 'package:usermanager/core/network/api_exception.dart';
import 'package:usermanager/services/api_service.dart';

/// Task accept / decline calls against Laravel.
///
/// [demoMode] is flipped on for DemoAccounts sessions only; backend sessions
/// always hit the API.
class TaskService {
  TaskService({
    required this.api,
    this.demoMode = false,
  });

  final ApiService api;
  bool demoMode;

  Future<void> acceptTask(int taskId) async {
    if (demoMode) {
      await Future<void>.delayed(const Duration(milliseconds: 650));
      return;
    }
    try {
      await api.post(ApiEndpoints.acceptTask(taskId));
    } on ApiException {
      rethrow;
    }
  }

  Future<void> declineTask(int taskId, String reason) async {
    if (demoMode) {
      await Future<void>.delayed(const Duration(milliseconds: 650));
      return;
    }
    try {
      await api.post(
        ApiEndpoints.declineTask(taskId),
        data: {'reason': reason},
      );
    } on ApiException {
      rethrow;
    }
  }
}
