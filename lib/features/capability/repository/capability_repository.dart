import '../models/capability_model.dart';
import '../models/capability_status.dart';

class CapabilityRepository {
  final Map<String, CapabilityModel> _models = {};
  final Map<String, CapabilityStatus> _statuses = {};

  Map<String, CapabilityModel> get allModels => Map.unmodifiable(_models);
  Map<String, CapabilityStatus> get allStatuses => Map.unmodifiable(_statuses);

  void updateModel(CapabilityModel model) {
    _models[model.id] = model;
  }

  void updateStatus(String id, CapabilityStatus status) {
    _statuses[id] = status;
  }

  void updateAllStatuses(Map<String, CapabilityStatus> statuses) {
    _statuses.addAll(statuses);
  }
}
