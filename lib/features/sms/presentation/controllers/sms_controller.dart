import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../contact/presentation/controllers/contact_controller.dart';
import '../../../permission/presentation/controllers/permission_controller.dart';
import '../../data/repository/sms_repository_impl.dart';
import '../../domain/entities/sms_result.dart';
import '../../domain/repository/sms_repository.dart';
import '../../domain/services/sms_engine.dart';
import '../../domain/services/sms_engine_service.dart';
import 'sms_state.dart';

final smsRepositoryProvider = Provider<SMSRepository>((ref) {
  return SMSRepositoryImpl();
});

final smsEngineServiceProvider = Provider<SMSEngineService>((ref) {
  final contactEngineService = ref.watch(contactEngineServiceProvider);
  final permissionEngine = ref.watch(permissionEngineProvider);
  final repository = ref.watch(smsRepositoryProvider);

  return SMSEngineService(
    contactEngineService: contactEngineService,
    permissionEngine: permissionEngine,
    repository: repository,
  );
});

final smsEngineProvider = Provider<SMSEngine>((ref) {
  final service = ref.watch(smsEngineServiceProvider);
  return SMSEngine(service);
});

class SMSController extends StateNotifier<SMSState> {
  final SMSEngineService _service;

  SMSController(this._service) : super(const SMSState()) {
    _loadHistory();
  }

  Future<void> _loadHistory() async {
    final history = await _service.getSmsHistory();
    final last = await _service.getLastSmsResult();
    state = state.copyWith(
      smsHistory: history,
      lastSmsResult: last,
    );
  }

  Future<SMSResult> sendSmsFromCommand(String commandText) async {
    state = state.copyWith(isSending: true, lastQuery: commandText);
    final result = await _service.sendSmsFromCommand(commandText);
    final history = await _service.getSmsHistory();

    state = state.copyWith(
      isSending: false,
      lastSmsResult: result,
      smsHistory: history,
    );

    return result;
  }

  Future<SMSResult> sendSmsToNumber(
    String phoneNumber,
    String messageBody, {
    String? contactName,
  }) async {
    state = state.copyWith(isSending: true, lastQuery: phoneNumber);
    final result = await _service.sendSmsToNumber(
      phoneNumber,
      messageBody,
      contactName: contactName,
    );
    final history = await _service.getSmsHistory();

    state = state.copyWith(
      isSending: false,
      lastSmsResult: result,
      smsHistory: history,
    );

    return result;
  }
}

final smsControllerProvider =
    StateNotifierProvider<SMSController, SMSState>((ref) {
  final service = ref.watch(smsEngineServiceProvider);
  return SMSController(service);
});
