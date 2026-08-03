import '../entities/sms_result.dart';

abstract class SMSRepository {
  Future<void> logSmsResult(SMSResult result);
  Future<List<SMSResult>> getSmsHistory();
  Future<SMSResult?> getLastSmsResult();
  Future<void> clearHistory();
}
