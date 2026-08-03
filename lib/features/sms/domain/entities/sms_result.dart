import 'package:equatable/equatable.dart';
import 'sms_status.dart';

class SMSResult extends Equatable {
  final bool success;
  final String? contactName;
  final String? phoneNumber;
  final String? messageBody;
  final DateTime startedAt;
  final Duration executionTime;
  final SMSStatus status;
  final String? errorMessage;
  final String? responseMessage;

  const SMSResult({
    required this.success,
    this.contactName,
    this.phoneNumber,
    this.messageBody,
    required this.startedAt,
    required this.executionTime,
    required this.status,
    this.errorMessage,
    this.responseMessage,
  });

  factory SMSResult.failure({
    required SMSStatus status,
    required String errorMessage,
    required DateTime startedAt,
    required Duration executionTime,
    String? contactName,
    String? phoneNumber,
    String? messageBody,
    String? responseMessage,
  }) {
    return SMSResult(
      success: false,
      contactName: contactName,
      phoneNumber: phoneNumber,
      messageBody: messageBody,
      startedAt: startedAt,
      executionTime: executionTime,
      status: status,
      errorMessage: errorMessage,
      responseMessage: responseMessage,
    );
  }

  factory SMSResult.successful({
    required String contactName,
    required String phoneNumber,
    required String messageBody,
    required DateTime startedAt,
    required Duration executionTime,
    String? responseMessage,
  }) {
    return SMSResult(
      success: true,
      contactName: contactName,
      phoneNumber: phoneNumber,
      messageBody: messageBody,
      startedAt: startedAt,
      executionTime: executionTime,
      status: SMSStatus.success,
      responseMessage: responseMessage ?? '$contactName kişisine mesaj hazırlanıyor...',
    );
  }

  @override
  List<Object?> get props => [
        success,
        contactName,
        phoneNumber,
        messageBody,
        startedAt,
        executionTime,
        status,
        errorMessage,
        responseMessage,
      ];
}
