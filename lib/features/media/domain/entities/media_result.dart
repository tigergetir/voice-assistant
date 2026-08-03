import 'package:equatable/equatable.dart';

class MediaResult extends Equatable {
  final bool success;
  final String responseMessage;
  final Duration executionTime;
  final String status;
  final String? errorMessage;

  const MediaResult({
    required this.success,
    required this.responseMessage,
    required this.executionTime,
    required this.status,
    this.errorMessage,
  });

  factory MediaResult.successful({
    required String responseMessage,
    required Duration executionTime,
  }) {
    return MediaResult(
      success: true,
      responseMessage: responseMessage,
      executionTime: executionTime,
      status: 'SUCCESS',
    );
  }

  factory MediaResult.failure({
    required String responseMessage,
    required String errorMessage,
    required Duration executionTime,
    String status = 'FAILED',
  }) {
    return MediaResult(
      success: false,
      responseMessage: responseMessage,
      errorMessage: errorMessage,
      executionTime: executionTime,
      status: status,
    );
  }

  @override
  List<Object?> get props => [
        success,
        responseMessage,
        executionTime,
        status,
        errorMessage,
      ];
}
