import 'package:equatable/equatable.dart';
import 'jarvis_alarm.dart';

class AlarmResult extends Equatable {
  final bool success;
  final JarvisAlarm? alarm;
  final String responseMessage;
  final String? errorMessage;
  final DateTime timestamp;

  const AlarmResult({
    required this.success,
    this.alarm,
    required this.responseMessage,
    this.errorMessage,
    required this.timestamp,
  });

  factory AlarmResult.successful({
    required JarvisAlarm alarm,
    required String responseMessage,
  }) {
    return AlarmResult(
      success: true,
      alarm: alarm,
      responseMessage: responseMessage,
      timestamp: DateTime.now(),
    );
  }

  factory AlarmResult.failure({
    required String errorMessage,
    required String responseMessage,
  }) {
    return AlarmResult(
      success: false,
      errorMessage: errorMessage,
      responseMessage: responseMessage,
      timestamp: DateTime.now(),
    );
  }

  @override
  List<Object?> get props => [
        success,
        alarm,
        responseMessage,
        errorMessage,
        timestamp,
      ];
}
