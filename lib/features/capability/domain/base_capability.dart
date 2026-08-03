import '../models/capability_model.dart';
import '../models/capability_result_model.dart';

abstract class BaseCapability {
  CapabilityModel get model;

  Future<void> initialize() async {}

  Future<bool> isAvailable() async => true;

  Future<bool> checkPermission() async => true;

  Future<CapabilityResultModel> execute(Map<String, dynamic> params);

  Future<void> cancel() async {}

  Future<void> dispose() async {}
}
