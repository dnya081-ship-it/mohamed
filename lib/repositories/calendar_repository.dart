import 'package:usermanager/models/calendar_event.dart';

abstract class CalendarRepository {
  Future<List<CalendarEvent>> events({
    DateTime? from,
    DateTime? to,
  });
}
