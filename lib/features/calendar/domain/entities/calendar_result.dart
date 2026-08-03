import 'package:equatable/equatable.dart';

class CalendarResult extends Equatable {
  final bool success;
  final String? eventId;
  final String message;
  final Duration executionTime;
  final String status;
  final String? error;

  const CalendarResult({
    required this.success,
    this.eventId,
    required this.message,
    required this.executionTime,
    required this.status,
    this.error,
  });

  factory CalendarResult.successful({
    String? eventId,
    required String message,
    required Duration executionTime,
  }) {
    return CalendarResult(
      success: true,
      eventId: eventId,
      message: message,
      executionTime: executionTime,
      status: 'SUCCESS',
    );
  }

  factory CalendarResult.failure({
    required String message,
    required String error,
    required Duration executionTime,
    String status = 'FAILED',
  }) {
    return CalendarResult(
      success: false,
      message: message,
      error: error,
      executionTime: executionTime,
      status: status,
    );
  }

  @override
  List<Object?> get props => [
        success,
        eventId,
        message,
        executionTime,
        status,
        error,
      ];
}
