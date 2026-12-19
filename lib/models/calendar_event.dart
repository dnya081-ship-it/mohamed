import 'package:flutter/material.dart';
import 'package:usermanager/core/network/api_enums.dart';
import 'package:usermanager/core/theme/app_colors.dart';
import 'package:usermanager/core/utils/helpers.dart';

enum CalendarEventKind { task, meeting, appointment }

enum CalendarItemStatus {
  neu,
  accepted,
  inProgress,
  completed,
  delayed,
  blocked,
  meeting,
}

extension CalendarItemStatusX on CalendarItemStatus {
  Color color(BuildContext context) {
    switch (this) {
      case CalendarItemStatus.neu:
      case CalendarItemStatus.accepted:
        return AppColors.info;
      case CalendarItemStatus.inProgress:
        return AppColors.brand;
      case CalendarItemStatus.completed:
        return AppColors.success;
      case CalendarItemStatus.delayed:
        return AppColors.warning;
      case CalendarItemStatus.blocked:
        return AppColors.error;
      case CalendarItemStatus.meeting:
        return const Color(0xFF7C3AED);
    }
  }
}

class CalendarEvent {
  const CalendarEvent({
    required this.id,
    required this.title,
    required this.start,
    required this.end,
    required this.employeeName,
    required this.department,
    required this.status,
    required this.kind,
  });

  final String id;
  final String title;
  final DateTime start;
  final DateTime end;
  final String employeeName;
  final String department;
  final CalendarItemStatus status;
  final CalendarEventKind kind;

  DateTime get day => DateTime(start.year, start.month, start.day);

  bool overlapsDay(DateTime d) {
    final dayStart = DateTime(d.year, d.month, d.day);
    final dayEnd = dayStart.add(const Duration(days: 1));
    return start.isBefore(dayEnd) && end.isAfter(dayStart);
  }

  factory CalendarEvent.fromJson(Map<String, dynamic> json) {
    return CalendarEvent(
      id: Helpers.asString(json['id']),
      title: Helpers.asString(json['title']),
      start: Helpers.asDateTime(json['start'] ?? json['starts_at']) ??
          DateTime.now(),
      end: Helpers.asDateTime(json['end'] ?? json['ends_at']) ?? DateTime.now(),
      employeeName: Helpers.asString(
        json['employee_name'] ?? json['employeeName'],
      ),
      department: Helpers.asString(
        json['department'] ?? json['department_name'],
      ),
      status: ApiEnums.parseCalendarStatus(json['status']),
      kind: ApiEnums.parseCalendarKind(json['kind']),
    );
  }

  Map<String, dynamic> toJson() => {
        'id': id,
        'title': title,
        'start': start.toIso8601String(),
        'end': end.toIso8601String(),
        'employee_name': employeeName,
        'department': department,
        'status': ApiEnums.calendarStatus(status),
        'kind': ApiEnums.calendarKind(kind),
      };
}
