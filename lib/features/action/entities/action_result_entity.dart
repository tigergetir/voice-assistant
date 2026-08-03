import 'package:equatable/equatable.dart';

class ActionResultEntity extends Equatable {
  final bool success;
  final String status;
  final String message;
  final Duration executionTime;
  final String intentCode;
  final String handlerName;
  final String? error;
  final DateTime createdAt;

  ActionResultEntity({
    required this.success,
    required this.status,
    required this.message,
    required this.executionTime,
    required this.intentCode,
    required this.handlerName,
    this.error,
    DateTime? createdAt,
  }) : createdAt = createdAt ?? DateTime.now();

  factory ActionResultEntity.failure({
    required String message,
    required String intentCode,
    required String handlerName,
    String? error,
    Duration executionTime = Duration.zero,
  }) {
    return ActionResultEntity(
      success: false,
      status: 'FAILURE',
      message: message,
      executionTime: executionTime,
      intentCode: intentCode,
      handlerName: handlerName,
      error: error,
    );
  }

  @override
  List<Object?> get props => [
        success,
        status,
        message,
        executionTime,
        intentCode,
        handlerName,
        error,
        createdAt,
      ];
}
