import 'package:equatable/equatable.dart';
import 'alarm_repeat_type.dart';

enum AlarmActionType {
  create,
  delete,
  list,
  toggle,
  unknown,
}

class AlarmQueryPayload extends Equatable {
  final AlarmActionType actionType;
  final int? hour;
  final int? minute;
  final DateTime? targetDate;
  final AlarmRepeatType repeatType;
  final List<int> daysOfWeek;
  final String? title;
  final String? targetAlarmId;

  const AlarmQueryPayload({
    required this.actionType,
    this.hour,
    this.minute,
    this.targetDate,
    this.repeatType = AlarmRepeatType.none,
    this.daysOfWeek = const [],
    this.title,
    this.targetAlarmId,
  });

  @override
  List<Object?> get props => [
        actionType,
        hour,
        minute,
        targetDate,
        repeatType,
        daysOfWeek,
        title,
        targetAlarmId,
      ];
}
