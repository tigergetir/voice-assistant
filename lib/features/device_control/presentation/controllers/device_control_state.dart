import 'package:equatable/equatable.dart';
import '../../domain/entities/device_control_result.dart';
import '../../domain/entities/device_state_entity.dart';

class DeviceControlState extends Equatable {
  final DeviceStateEntity? deviceState;
  final DeviceControlResult? lastResult;
  final bool isLoading;
  final String? lastQuery;

  const DeviceControlState({
    this.deviceState,
    this.lastResult,
    this.isLoading = false,
    this.lastQuery,
  });

  DeviceControlState copyWith({
    DeviceStateEntity? deviceState,
    DeviceControlResult? lastResult,
    bool? isLoading,
    String? lastQuery,
  }) {
    return DeviceControlState(
      deviceState: deviceState ?? this.deviceState,
      lastResult: lastResult ?? this.lastResult,
      isLoading: isLoading ?? this.isLoading,
      lastQuery: lastQuery ?? this.lastQuery,
    );
  }

  @override
  List<Object?> get props => [
        deviceState,
        lastResult,
        isLoading,
        lastQuery,
      ];
}
