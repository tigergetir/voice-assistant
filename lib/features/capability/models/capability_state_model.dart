import 'package:equatable/equatable.dart';
import 'capability_model.dart';
import 'capability_result_model.dart';
import 'capability_status.dart';

class CapabilityStateModel extends Equatable {
  final Map<String, CapabilityModel> capabilities;
  final Map<String, CapabilityStatus> statusMap;
  final CapabilityResultModel? lastResult;
  final bool isProcessing;

  const CapabilityStateModel({
    this.capabilities = const {},
    this.statusMap = const {},
    this.lastResult,
    this.isProcessing = false,
  });

  int get totalCount => capabilities.length;
  int get activeCount => capabilities.values.where((c) => c.enabled).length;
  int get disabledCount => capabilities.values.where((c) => !c.enabled).length;

  CapabilityStateModel copyWith({
    Map<String, CapabilityModel>? capabilities,
    Map<String, CapabilityStatus>? statusMap,
    CapabilityResultModel? lastResult,
    bool? isProcessing,
  }) {
    return CapabilityStateModel(
      capabilities: capabilities ?? this.capabilities,
      statusMap: statusMap ?? this.statusMap,
      lastResult: lastResult ?? this.lastResult,
      isProcessing: isProcessing ?? this.isProcessing,
    );
  }

  @override
  List<Object?> get props => [
        capabilities,
        statusMap,
        lastResult,
        isProcessing,
      ];
}
