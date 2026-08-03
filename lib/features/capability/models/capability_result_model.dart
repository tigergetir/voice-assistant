import 'package:equatable/equatable.dart';

class CapabilityResultModel extends Equatable {
  final bool success;
  final String message;
  final Duration executionTime;
  final bool permissionRequired;
  final String? error;
  final Map<String, dynamic>? metadata;

  const CapabilityResultModel({
    required this.success,
    required this.message,
    this.executionTime = Duration.zero,
    this.permissionRequired = false,
    this.error,
    this.metadata,
  });

  factory CapabilityResultModel.success({
    required String message,
    Duration executionTime = Duration.zero,
    Map<String, dynamic>? metadata,
  }) {
    return CapabilityResultModel(
      success: true,
      message: message,
      executionTime: executionTime,
      metadata: metadata,
    );
  }

  factory CapabilityResultModel.failure({
    required String message,
    String? error,
    bool permissionRequired = false,
    Duration executionTime = Duration.zero,
  }) {
    return CapabilityResultModel(
      success: false,
      message: message,
      error: error,
      permissionRequired: permissionRequired,
      executionTime: executionTime,
    );
  }

  @override
  List<Object?> get props => [
        success,
        message,
        executionTime,
        permissionRequired,
        error,
        metadata,
      ];
}
