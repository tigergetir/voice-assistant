import 'package:equatable/equatable.dart';

class CalendarEvent extends Equatable {
  final String id;
  final String calendarId;
  final String title;
  final String? description;
  final String? location;
  final DateTime startTime;
  final DateTime endTime;
  final bool allDay;
  final String? timezone;
  final String? recurrenceRule;
  final int reminderMinutes; // 0, 5, 10, 15, 30, 60
  final DateTime createdAt;
  final DateTime updatedAt;

  const CalendarEvent({
    required this.id,
    this.calendarId = 'primary',
    required this.title,
    this.description,
    this.location,
    required this.startTime,
    required this.endTime,
    this.allDay = false,
    this.timezone,
    this.recurrenceRule,
    this.reminderMinutes = 15,
    required this.createdAt,
    required this.updatedAt,
  });

  CalendarEvent copyWith({
    String? id,
    String? calendarId,
    String? title,
    String? description,
    String? location,
    DateTime? startTime,
    DateTime? endTime,
    bool? allDay,
    String? timezone,
    String? recurrenceRule,
    int? reminderMinutes,
    DateTime? createdAt,
    DateTime? updatedAt,
  }) {
    return CalendarEvent(
      id: id ?? this.id,
      calendarId: calendarId ?? this.calendarId,
      title: title ?? this.title,
      description: description ?? this.description,
      location: location ?? this.location,
      startTime: startTime ?? this.startTime,
      endTime: endTime ?? this.endTime,
      allDay: allDay ?? this.allDay,
      timezone: timezone ?? this.timezone,
      recurrenceRule: recurrenceRule ?? this.recurrenceRule,
      reminderMinutes: reminderMinutes ?? this.reminderMinutes,
      createdAt: createdAt ?? this.createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
    );
  }

  @override
  List<Object?> get props => [
        id,
        calendarId,
        title,
        description,
        location,
        startTime,
        endTime,
        allDay,
        timezone,
        recurrenceRule,
        reminderMinutes,
        createdAt,
        updatedAt,
      ];
}
