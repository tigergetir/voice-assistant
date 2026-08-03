import 'package:equatable/equatable.dart';

enum CalendarActionType {
  create,
  delete,
  update,
  listToday,
  listTomorrow,
  listWeek,
  listAll,
  unknown,
}

class CalendarQueryPayload extends Equatable {
  final CalendarActionType actionType;
  final String? title;
  final String? description;
  final String? location;
  final DateTime? startTime;
  final DateTime? endTime;
  final bool allDay;
  final int reminderMinutes;
  final String? targetEventId;

  const CalendarQueryPayload({
    required this.actionType,
    this.title,
    this.description,
    this.location,
    this.startTime,
    this.endTime,
    this.allDay = false,
    this.reminderMinutes = 15,
    this.targetEventId,
  });

  @override
  List<Object?> get props => [
        actionType,
        title,
        description,
        location,
        startTime,
        endTime,
        allDay,
        reminderMinutes,
        targetEventId,
      ];
}
