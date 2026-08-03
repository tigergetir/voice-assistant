import 'package:equatable/equatable.dart';
import 'call_status.dart';

class CallResult extends Equatable {
  final bool success;
  final String? contactName;
  final String? phoneNumber;
  final DateTime startedAt;
  final Duration executionTime;
  final CallStatus status;
  final String? errorMessage;
  final String? responseMessage;

  const CallResult({
    required this.success,
    this.contactName,
    this.phoneNumber,
    required this.startedAt,
    required this.executionTime,
    required this.status,
    this.errorMessage,
    this.responseMessage,
  });

  factory CallResult.failure({
    required CallStatus status,
    required String errorMessage,
    required DateTime startedAt,
    required Duration executionTime,
    String? contactName,
    String? phoneNumber,
    String? responseMessage,
  }) {
    return CallResult(
      success: false,
      contactName: contactName,
      phoneNumber: phoneNumber,
      startedAt: startedAt,
      executionTime: executionTime,
      status: status,
      errorMessage: errorMessage,
      responseMessage: responseMessage,
    );
  }

  factory CallResult.successful({
    required String contactName,
    required String phoneNumber,
    required DateTime startedAt,
    required Duration executionTime,
    String? responseMessage,
  }) {
    return CallResult(
      success: true,
      contactName: contactName,
      phoneNumber: phoneNumber,
      startedAt: startedAt,
      executionTime: executionTime,
      status: CallStatus.success,
      responseMessage: responseMessage ?? '$contactName aranıyor ($phoneNumber)...',
    );
  }

  @override
  List<Object?> get props => [
        success,
        contactName,
        phoneNumber,
        startedAt,
        executionTime,
        status,
        errorMessage,
        responseMessage,
      ];
}
