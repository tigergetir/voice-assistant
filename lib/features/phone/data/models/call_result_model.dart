import '../../domain/entities/call_result.dart';
import '../../domain/entities/call_status.dart';

class CallResultModel {
  final bool success;
  final String? contactName;
  final String? phoneNumber;
  final String startedAtIso;
  final int executionTimeMs;
  final String statusName;
  final String? errorMessage;
  final String? responseMessage;

  const CallResultModel({
    required this.success,
    this.contactName,
    this.phoneNumber,
    required this.startedAtIso,
    required this.executionTimeMs,
    required this.statusName,
    this.errorMessage,
    this.responseMessage,
  });

  factory CallResultModel.fromEntity(CallResult entity) {
    return CallResultModel(
      success: entity.success,
      contactName: entity.contactName,
      phoneNumber: entity.phoneNumber,
      startedAtIso: entity.startedAt.toIso8601String(),
      executionTimeMs: entity.executionTime.inMilliseconds,
      statusName: entity.status.name,
      errorMessage: entity.errorMessage,
      responseMessage: entity.responseMessage,
    );
  }

  CallResult toEntity() {
    CallStatus resolvedStatus = CallStatus.failed;
    try {
      resolvedStatus = CallStatus.values.firstWhere((s) => s.name == statusName);
    } catch (_) {}

    return CallResult(
      success: success,
      contactName: contactName,
      phoneNumber: phoneNumber,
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
      'startedAtIso': startedAtIso,
      'executionTimeMs': executionTimeMs,
      'statusName': statusName,
      'errorMessage': errorMessage,
      'responseMessage': responseMessage,
    };
  }

  factory CallResultModel.fromJson(Map<String, dynamic> json) {
    return CallResultModel(
      success: json['success'] as bool? ?? false,
      contactName: json['contactName'] as String?,
      phoneNumber: json['phoneNumber'] as String?,
      startedAtIso: json['startedAtIso'] as String? ?? DateTime.now().toIso8601String(),
      executionTimeMs: json['executionTimeMs'] as int? ?? 0,
      statusName: json['statusName'] as String? ?? CallStatus.failed.name,
      errorMessage: json['errorMessage'] as String?,
      responseMessage: json['responseMessage'] as String?,
    );
  }
}
