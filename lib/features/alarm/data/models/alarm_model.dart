import '../../domain/entities/alarm_repeat_type.dart';
import '../../domain/entities/jarvis_alarm.dart';

class AlarmModel {
  final String id;
  final String title;
  final String timeIso;
  final String repeatTypeName;
  final List<int> daysOfWeek;
  final bool enabled;
  final String createdAtIso;
  final String updatedAtIso;
  final String nextTriggerTimeIso;
  final String? sound;
  final bool vibration;

  const AlarmModel({
    required this.id,
    required this.title,
    required this.timeIso,
    required this.repeatTypeName,
    required this.daysOfWeek,
    required this.enabled,
    required this.createdAtIso,
    required this.updatedAtIso,
    required this.nextTriggerTimeIso,
    this.sound,
    required this.vibration,
  });

  factory AlarmModel.fromEntity(JarvisAlarm entity) {
    return AlarmModel(
      id: entity.id,
      title: entity.title,
      timeIso: entity.time.toIso8601String(),
      repeatTypeName: entity.repeatType.name,
      daysOfWeek: entity.daysOfWeek,
      enabled: entity.enabled,
      createdAtIso: entity.createdAt.toIso8601String(),
      updatedAtIso: entity.updatedAt.toIso8601String(),
      nextTriggerTimeIso: entity.nextTriggerTime.toIso8601String(),
      sound: entity.sound,
      vibration: entity.vibration,
    );
  }

  JarvisAlarm toEntity() {
    AlarmRepeatType repeatType = AlarmRepeatType.none;
    try {
      repeatType = AlarmRepeatType.values.firstWhere((r) => r.name == repeatTypeName);
    } catch (_) {}

    return JarvisAlarm(
      id: id,
      title: title,
      time: DateTime.tryParse(timeIso) ?? DateTime.now(),
      repeatType: repeatType,
      daysOfWeek: daysOfWeek,
      enabled: enabled,
      createdAt: DateTime.tryParse(createdAtIso) ?? DateTime.now(),
      updatedAt: DateTime.tryParse(updatedAtIso) ?? DateTime.now(),
      nextTriggerTime: DateTime.tryParse(nextTriggerTimeIso) ?? DateTime.now(),
      sound: sound,
      vibration: vibration,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'title': title,
      'timeIso': timeIso,
      'repeatTypeName': repeatTypeName,
      'daysOfWeek': daysOfWeek,
      'enabled': enabled,
      'createdAtIso': createdAtIso,
      'updatedAtIso': updatedAtIso,
      'nextTriggerTimeIso': nextTriggerTimeIso,
      'sound': sound,
      'vibration': vibration,
    };
  }

  factory AlarmModel.fromJson(Map<String, dynamic> json) {
    return AlarmModel(
      id: json['id'] as String? ?? '',
      title: json['title'] as String? ?? 'Alarm',
      timeIso: json['timeIso'] as String? ?? DateTime.now().toIso8601String(),
      repeatTypeName: json['repeatTypeName'] as String? ?? AlarmRepeatType.none.name,
      daysOfWeek: (json['daysOfWeek'] as List<dynamic>?)?.map((e) => e as int).toList() ?? [],
      enabled: json['enabled'] as bool? ?? true,
      createdAtIso: json['createdAtIso'] as String? ?? DateTime.now().toIso8601String(),
      updatedAtIso: json['updatedAtIso'] as String? ?? DateTime.now().toIso8601String(),
      nextTriggerTimeIso: json['nextTriggerTimeIso'] as String? ?? DateTime.now().toIso8601String(),
      sound: json['sound'] as String?,
      vibration: json['vibration'] as bool? ?? true,
    );
  }
}
