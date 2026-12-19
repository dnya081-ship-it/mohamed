import 'package:usermanager/core/constants/api_endpoints.dart';
import 'package:usermanager/core/network/api_payload.dart';
import 'package:usermanager/models/calendar_event.dart';
import 'package:usermanager/repositories/calendar_repository.dart';
import 'package:usermanager/services/api_service.dart';

class ApiCalendarRepository implements CalendarRepository {
  ApiCalendarRepository(this._api);

  final ApiService _api;

  @override
  Future<List<CalendarEvent>> events({
    DateTime? from,
    DateTime? to,
  }) async {
    final json = await _api.get(
      ApiEndpoints.myCalendar,
      query: {
        if (from != null) 'from': from.toIso8601String(),
        if (to != null) 'to': to.toIso8601String(),
      },
    );
    return ApiPayload.mapList(json, CalendarEvent.fromJson);
  }
}
