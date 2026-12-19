import 'package:usermanager/data/demo_calendar_events.dart';
import 'package:usermanager/models/calendar_event.dart';
import 'package:usermanager/repositories/calendar_repository.dart';

class DemoCalendarRepository implements CalendarRepository {
  DemoCalendarRepository({this.seedDemo = true});

  final bool seedDemo;

  @override
  Future<List<CalendarEvent>> events({
    DateTime? from,
    DateTime? to,
  }) async {
    if (!seedDemo) return const [];
    final all = demoCalendarEvents(DateTime.now());
    return all.where((e) {
      if (from != null && e.end.isBefore(from)) return false;
      if (to != null && e.start.isAfter(to)) return false;
      return true;
    }).toList();
  }
}
