import 'package:equatable/equatable.dart';
import '../../domain/entities/alarm_result.dart';
import '../../domain/entities/jarvis_alarm.dart';

class AlarmState extends Equatable {
  final List<JarvisAlarm> alarms;
  final JarvisAlarm? latestAlarm;
  final AlarmResult? lastResult;
  final int totalCount;
  final int activeCount;
  final bool isLoading;
  final String? lastQuery;

  const AlarmState({
    this.alarms = const [],
    this.latestAlarm,
    this.lastResult,
    this.totalCount = 0,
    this.activeCount = 0,
    this.isLoading = false,
    this.lastQuery,
  });

  AlarmState copyWith({
    List<JarvisAlarm>? alarms,
    JarvisAlarm? latestAlarm,
    AlarmResult? lastResult,
    int? totalCount,
    int? activeCount,
    bool? isLoading,
    String? lastQuery,
  }) {
    return AlarmState(
      alarms: alarms ?? this.alarms,
      latestAlarm: latestAlarm ?? this.latestAlarm,
      lastResult: lastResult ?? this.lastResult,
      totalCount: totalCount ?? this.totalCount,
      activeCount: activeCount ?? this.activeCount,
      isLoading: isLoading ?? this.isLoading,
      lastQuery: lastQuery ?? this.lastQuery,
    );
  }

  @override
  List<Object?> get props => [
        alarms,
        latestAlarm,
        lastResult,
        totalCount,
        activeCount,
        isLoading,
        lastQuery,
      ];
}
