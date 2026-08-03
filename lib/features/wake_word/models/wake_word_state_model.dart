import 'package:equatable/equatable.dart';
import 'wake_word_config.dart';
import 'wake_word_status.dart';

class WakeWordStateModel extends Equatable {
  final bool isInitialized;
  final bool isRunning;
  final String providerName;
  final DateTime? lastDetectionTime;
  final String? lastError;
  final WakeWordStatus status;
  final WakeWordConfig config;

  const WakeWordStateModel({
    this.isInitialized = false,
    this.isRunning = false,
    this.providerName = 'SimulatedWakeWordProvider',
    this.lastDetectionTime,
    this.lastError,
    this.status = WakeWordStatus.stopped,
    this.config = const WakeWordConfig(),
  });

  WakeWordStateModel copyWith({
    bool? isInitialized,
    bool? isRunning,
    String? providerName,
    DateTime? lastDetectionTime,
    String? lastError,
    WakeWordStatus? status,
    WakeWordConfig? config,
  }) {
    return WakeWordStateModel(
      isInitialized: isInitialized ?? this.isInitialized,
      isRunning: isRunning ?? this.isRunning,
      providerName: providerName ?? this.providerName,
      lastDetectionTime: lastDetectionTime ?? this.lastDetectionTime,
      lastError: lastError,
      status: status ?? this.status,
      config: config ?? this.config,
    );
  }

  @override
  List<Object?> get props => [
    isInitialized,
    isRunning,
    providerName,
    lastDetectionTime,
    lastError,
    status,
    config,
  ];
}
