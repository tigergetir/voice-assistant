import '../entities/call_result.dart';

abstract class PhoneRepository {
  Future<void> logCallResult(CallResult result);
  Future<List<CallResult>> getCallHistory();
  Future<CallResult?> getLastCallResult();
  Future<void> clearHistory();
}
