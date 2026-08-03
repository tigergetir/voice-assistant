import '../../domain/entities/sms_result.dart';
import '../../domain/repository/sms_repository.dart';
import '../../../../core/utils/logger/app_logger.dart';

class SMSRepositoryImpl implements SMSRepository {
  final List<SMSResult> _history = [];

  @override
  Future<void> logSmsResult(SMSResult result) async {
    _history.insert(0, result);
    final classification = result.success
        ? 'Başarılı'
        : (result.status.name.contains('cancel') ? 'İptal' : 'Başarısız');

    AppLogger.info(
      'SMS Attempt Logged [$classification]: Recipient="${result.contactName ?? 'Bilinmiyor'}", Phone="${result.phoneNumber ?? '-'}", Message="${result.messageBody ?? ''}", Status=${result.status.label}',
    );
  }

  @override
  Future<List<SMSResult>> getSmsHistory() async {
    return List.unmodifiable(_history);
  }

  @override
  Future<SMSResult?> getLastSmsResult() async {
    return _history.isNotEmpty ? _history.first : null;
  }

  @override
  Future<void> clearHistory() async {
    _history.clear();
  }
}
