import '../../domain/entities/call_result.dart';
import '../../domain/repository/phone_repository.dart';
import '../../../../core/utils/logger/app_logger.dart';

class PhoneRepositoryImpl implements PhoneRepository {
  final List<CallResult> _history = [];

  @override
  Future<void> logCallResult(CallResult result) async {
    _history.insert(0, result);
    final classification = result.success
        ? 'Başarılı'
        : (result.status.name.contains('cancel') ? 'İptal' : 'Başarısız');

    AppLogger.info(
      'Phone Call Logged [$classification]: Target="${result.contactName ?? 'Bilinmiyor'}", Phone="${result.phoneNumber ?? '-'}", Status=${result.status.label}',
    );
  }

  @override
  Future<List<CallResult>> getCallHistory() async {
    return List.unmodifiable(_history);
  }

  @override
  Future<CallResult?> getLastCallResult() async {
    return _history.isNotEmpty ? _history.first : null;
  }

  @override
  Future<void> clearHistory() async {
    _history.clear();
  }
}
