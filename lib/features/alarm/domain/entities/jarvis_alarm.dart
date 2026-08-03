import 'package:equatable/equatable.dart';
import 'alarm_repeat_type.dart';

class JarvisAlarm extends Equatable {
  final String id;
  final String title;
  final DateTime time;
  final AlarmRepeatType repeatType;
  final List<int> daysOfWeek; // 1=Mon, 2=Tue, ..., 7=Sun
  final bool enabled;
  final DateTime createdAt;
  final DateTime updatedAt;
  final DateTime nextTriggerTime;
  final String? sound;
  final bool vibration;

  const JarvisAlarm({
    required this.id,
    required this.title,
    required this.time,
    this.repeatType = AlarmRepeatType.none,
    this.daysOfWeek = const [],
    this.enabled = true,
    required this.createdAt,
    required this.updatedAt,
    required this.nextTriggerTime,
    this.sound,
    this.vibration = true,
  });

  JarvisAlarm copyWith({
    String? id,
    String? title,
    DateTime? time,
    AlarmRepeatType? repeatType,
    List<int>? daysOfWeek,
    bool? enabled,
    DateTime? createdAt,
    DateTime? updatedAt,
    DateTime? nextTriggerTime,
    String? sound,
    bool? vibration,
  }) {
    return JarvisAlarm(
      id: id ?? this.id,
      title: title ?? this.title,
      time: time ?? this.time,
      repeatType: repeatType ?? this.repeatType,
      daysOfWeek: daysOfWeek ?? this.daysOfWeek,
      enabled: enabled ?? this.enabled,
      createdAt: createdAt ?? this.createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
      nextTriggerTime: nextTriggerTime ?? this.nextTriggerTime,
      sound: sound ?? this.sound,
      vibration: vibration ?? this.vibration,
    );
  }

  @override
  List<Object?> get props => [
        id,
        title,
        time,
        repeatType,
        daysOfWeek,
        enabled,
        createdAt,
        updatedAt,
        nextTriggerTime,
        sound,
        vibration,
      ];
}
