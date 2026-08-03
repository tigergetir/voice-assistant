import 'package:equatable/equatable.dart';
import 'device_state_entity.dart';

class DeviceControlResult extends Equatable {
  final bool success;
  final String responseMessage;
  final Duration executionTime;
  final DeviceStateEntity? deviceState;
  final String status;
  final String? errorMessage;

  const DeviceControlResult({
    required this.success,
    required this.responseMessage,
    required this.executionTime,
    this.deviceState,
    required this.status,
    this.errorMessage,
  });

  factory DeviceControlResult.successful({
    required String responseMessage,
    required Duration executionTime,
    DeviceStateEntity? deviceState,
  }) {
    return DeviceControlResult(
      success: true,
      responseMessage: responseMessage,
      executionTime: executionTime,
      deviceState: deviceState,
      status: 'SUCCESS',
    );
  }

  factory DeviceControlResult.failure({
    required String responseMessage,
    required String errorMessage,
    required Duration executionTime,
    String status = 'FAILED',
  }) {
    return DeviceControlResult(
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
        deviceState,
        status,
        errorMessage,
      ];
}
