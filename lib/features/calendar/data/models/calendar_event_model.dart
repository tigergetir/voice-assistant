import '../../domain/entities/calendar_event.dart';

class CalendarEventModel {
  final String id;
  final String calendarId;
  final String title;
  final String? description;
  final String? location;
  final String startTimeIso;
  final String endTimeIso;
  final bool allDay;
  final String? timezone;
  final String? recurrenceRule;
  final int reminderMinutes;
  final String createdAtIso;
  final String updatedAtIso;

  const CalendarEventModel({
    required this.id,
    required this.calendarId,
    required this.title,
    this.description,
    this.location,
    required this.startTimeIso,
    required this.endTimeIso,
    required this.allDay,
    this.timezone,
    this.recurrenceRule,
    required this.reminderMinutes,
    required this.createdAtIso,
    required this.updatedAtIso,
  });

  factory CalendarEventModel.fromEntity(CalendarEvent entity) {
    return CalendarEventModel(
      id: entity.id,
      calendarId: entity.calendarId,
      title: entity.title,
      description: entity.description,
      location: entity.location,
      startTimeIso: entity.startTime.toIso8601String(),
      endTimeIso: entity.endTime.toIso8601String(),
      allDay: entity.allDay,
      timezone: entity.timezone,
      recurrenceRule: entity.recurrenceRule,
      reminderMinutes: entity.reminderMinutes,
      createdAtIso: entity.createdAt.toIso8601String(),
      updatedAtIso: entity.updatedAt.toIso8601String(),
    );
  }

  CalendarEvent toEntity() {
    return CalendarEvent(
      id: id,
      calendarId: calendarId,
      title: title,
      description: description,
      location: location,
      startTime: DateTime.tryParse(startTimeIso) ?? DateTime.now(),
      endTime: DateTime.tryParse(endTimeIso) ?? DateTime.now().add(const Duration(hours: 1)),
      allDay: allDay,
      timezone: timezone,
      recurrenceRule: recurrenceRule,
      reminderMinutes: reminderMinutes,
      createdAt: DateTime.tryParse(createdAtIso) ?? DateTime.now(),
      updatedAt: DateTime.tryParse(updatedAtIso) ?? DateTime.now(),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'calendarId': calendarId,
      'title': title,
      'description': description,
      'location': location,
      'startTimeIso': startTimeIso,
      'endTimeIso': endTimeIso,
      'allDay': allDay,
      'timezone': timezone,
      'recurrenceRule': recurrenceRule,
      'reminderMinutes': reminderMinutes,
      'createdAtIso': createdAtIso,
      'updatedAtIso': updatedAtIso,
    };
  }

  factory CalendarEventModel.fromJson(Map<String, dynamic> json) {
    return CalendarEventModel(
      id: json['id'] as String? ?? '',
      calendarId: json['calendarId'] as String? ?? 'primary',
      title: json['title'] as String? ?? '',
      description: json['description'] as String?,
      location: json['location'] as String?,
      startTimeIso: json['startTimeIso'] as String? ?? DateTime.now().toIso8601String(),
      endTimeIso: json['endTimeIso'] as String? ?? DateTime.now().add(const Duration(hours: 1)).toIso8601String(),
      allDay: json['allDay'] as bool? ?? false,
      timezone: json['timezone'] as String?,
      recurrenceRule: json['recurrenceRule'] as String?,
      reminderMinutes: json['reminderMinutes'] as int? ?? 15,
      createdAtIso: json['createdAtIso'] as String? ?? DateTime.now().toIso8601String(),
      updatedAtIso: json['updatedAtIso'] as String? ?? DateTime.now().toIso8601String(),
    );
  }
}
