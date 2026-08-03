import 'package:equatable/equatable.dart';
import 'background_service_state.dart';

class BackgroundServiceModel extends Equatable {
  final bool isRunning;
  final BackgroundServiceState status;
  final DateTime? startedAt;
  final bool autoStartOnBoot;
  final bool batteryOptimizationIgnored;
  final String? errorMessage;

  const BackgroundServiceModel({
    this.isRunning = false,
    this.status = BackgroundServiceState.stopped,
    this.startedAt,
    this.autoStartOnBoot = true,
    this.batteryOptimizationIgnored = false,
    this.errorMessage,
  });

  Duration get uptime => isRunning && startedAt != null
      ? DateTime.now().difference(startedAt!)
      : Duration.zero;

  BackgroundServiceModel copyWith({
    bool? isRunning,
    BackgroundServiceState? status,
    DateTime? startedAt,
    bool? autoStartOnBoot,
    bool? batteryOptimizationIgnored,
    String? errorMessage,
  }) {
    return BackgroundServiceModel(
      isRunning: isRunning ?? this.isRunning,
      status: status ?? this.status,
      startedAt: startedAt ?? this.startedAt,
      autoStartOnBoot: autoStartOnBoot ?? this.autoStartOnBoot,
      batteryOptimizationIgnored:
          batteryOptimizationIgnored ?? this.batteryOptimizationIgnored,
      errorMessage: errorMessage,
    );
  }

  @override
  List<Object?> get props => [
        isRunning,
        status,
        startedAt,
        autoStartOnBoot,
        batteryOptimizationIgnored,
        errorMessage,
      ];
}
