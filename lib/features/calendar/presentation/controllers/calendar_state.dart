import 'package:equatable/equatable.dart';
import '../../domain/entities/calendar_event.dart';
import '../../domain/entities/calendar_result.dart';

class CalendarState extends Equatable {
  final List<CalendarEvent> events;
  final CalendarEvent? latestEvent;
  final CalendarResult? lastResult;
  final int totalCount;
  final int todayCount;
  final int upcomingCount;
  final bool isLoading;
  final String? lastQuery;

  const CalendarState({
    this.events = const [],
    this.latestEvent,
    this.lastResult,
    this.totalCount = 0,
    this.todayCount = 0,
    this.upcomingCount = 0,
    this.isLoading = false,
    this.lastQuery,
  });

  CalendarState copyWith({
    List<CalendarEvent>? events,
    CalendarEvent? latestEvent,
    CalendarResult? lastResult,
    int? totalCount,
    int? todayCount,
    int? upcomingCount,
    bool? isLoading,
    String? lastQuery,
  }) {
    return CalendarState(
      events: events ?? this.events,
      latestEvent: latestEvent ?? this.latestEvent,
      lastResult: lastResult ?? this.lastResult,
      totalCount: totalCount ?? this.totalCount,
      todayCount: todayCount ?? this.todayCount,
      upcomingCount: upcomingCount ?? this.upcomingCount,
      isLoading: isLoading ?? this.isLoading,
      lastQuery: lastQuery ?? this.lastQuery,
    );
  }

  @override
  List<Object?> get props => [
        events,
        latestEvent,
        lastResult,
        totalCount,
        todayCount,
        upcomingCount,
        isLoading,
        lastQuery,
      ];
}
