import 'package:equatable/equatable.dart';
import 'response_status.dart';

class ResponseEntity extends Equatable {
  final String message;
  final String displayMessage;
  final String speakMessage;
  final String intentCode;
  final double confidence;
  final DateTime createdAt;
  final Duration executionTime;
  final ResponseStatus status;

  ResponseEntity({
    required this.message,
    required this.displayMessage,
    required this.speakMessage,
    required this.intentCode,
    required this.confidence,
    DateTime? createdAt,
    required this.executionTime,
    required this.status,
  }) : createdAt = createdAt ?? DateTime.now();

  @override
  List<Object?> get props => [
        message,
        displayMessage,
        speakMessage,
        intentCode,
        confidence,
        createdAt,
        executionTime,
        status,
      ];
}
