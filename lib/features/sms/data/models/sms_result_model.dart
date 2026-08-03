import '../../domain/entities/sms_result.dart';
import '../../domain/entities/sms_status.dart';

class SMSResultModel {
  final bool success;
  final String? contactName;
  final String? phoneNumber;
  final String? messageBody;
  final String startedAtIso;
  final int executionTimeMs;
  final String statusName;
  final String? errorMessage;
  final String? responseMessage;

  const SMSResultModel({
    required this.success,
    this.contactName,
    this.phoneNumber,
    this.messageBody,
    required this.startedAtIso,
    required this.executionTimeMs,
    required this.statusName,
    this.errorMessage,
    this.responseMessage,
  });

  factory SMSResultModel.fromEntity(SMSResult entity) {
    return SMSResultModel(
      success: entity.success,
      contactName: entity.contactName,
      phoneNumber: entity.phoneNumber,
      messageBody: entity.messageBody,
      startedAtIso: entity.startedAt.toIso8601String(),
      executionTimeMs: entity.executionTime.inMilliseconds,
      statusName: entity.status.name,
      errorMessage: entity.errorMessage,
      responseMessage: entity.responseMessage,
    );
  }

  SMSResult toEntity() {
    SMSStatus resolvedStatus = SMSStatus.failed;
    try {
      resolvedStatus = SMSStatus.values.firstWhere((s) => s.name == statusName);
    } catch (_) {}

    return SMSResult(
      success: success,
      contactName: contactName,
      phoneNumber: phoneNumber,
      messageBody: messageBody,
      startedAt: DateTime.tryParse(startedAtIso) ?? DateTime.now(),
      executionTime: Duration(milliseconds: executionTimeMs),
      status: resolvedStatus,
      errorMessage: errorMessage,
      responseMessage: responseMessage,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'success': success,
      'contactName': contactName,
      'phoneNumber': phoneNumber,
      'messageBody': messageBody,
      'startedAtIso': startedAtIso,
      'executionTimeMs': executionTimeMs,
      'statusName': statusName,
      'errorMessage': errorMessage,
      'responseMessage': responseMessage,
    };
  }

  factory SMSResultModel.fromJson(Map<String, dynamic> json) {
    return SMSResultModel(
      success: json['success'] as bool? ?? false,
      contactName: json['contactName'] as String?,
      phoneNumber: json['phoneNumber'] as String?,
      messageBody: json['messageBody'] as String?,
      startedAtIso: json['startedAtIso'] as String? ?? DateTime.now().toIso8601String(),
      executionTimeMs: json['executionTimeMs'] as int? ?? 0,
      statusName: json['statusName'] as String? ?? SMSStatus.failed.name,
      errorMessage: json['errorMessage'] as String?,
      responseMessage: json['responseMessage'] as String?,
    );
  }
}
