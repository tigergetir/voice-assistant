import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../contact/presentation/controllers/contact_controller.dart';
import '../../../permission/presentation/controllers/permission_controller.dart';
import '../../data/repository/phone_repository_impl.dart';
import '../../domain/entities/call_result.dart';
import '../../domain/repository/phone_repository.dart';
import '../../domain/services/phone_engine.dart';
import '../../domain/services/phone_engine_service.dart';
import 'phone_state.dart';

final phoneRepositoryProvider = Provider<PhoneRepository>((ref) {
  return PhoneRepositoryImpl();
});

final phoneEngineServiceProvider = Provider<PhoneEngineService>((ref) {
  final contactEngineService = ref.watch(contactEngineServiceProvider);
  final permissionEngine = ref.watch(permissionEngineProvider);
  final repository = ref.watch(phoneRepositoryProvider);

  return PhoneEngineService(
    contactEngineService: contactEngineService,
    permissionEngine: permissionEngine,
    repository: repository,
  );
});

final phoneEngineProvider = Provider<PhoneEngine>((ref) {
  final service = ref.watch(phoneEngineServiceProvider);
  return PhoneEngine(service);
});

class PhoneController extends StateNotifier<PhoneState> {
  final PhoneEngineService _service;

  PhoneController(this._service) : super(const PhoneState()) {
    _loadHistory();
  }

  Future<void> _loadHistory() async {
    final history = await _service.getCallHistory();
    final last = await _service.getLastCallResult();
    state = state.copyWith(
      callHistory: history,
      lastCallResult: last,
    );
  }

  Future<CallResult> makeCallFromCommand(String commandText) async {
    state = state.copyWith(isCalling: true, lastQuery: commandText);
    final result = await _service.makeCallFromCommand(commandText);
    final history = await _service.getCallHistory();

    state = state.copyWith(
      isCalling: false,
      lastCallResult: result,
      callHistory: history,
    );

    return result;
  }

  Future<CallResult> makeCallToNumber(String phoneNumber, {String? contactName}) async {
    state = state.copyWith(isCalling: true, lastQuery: phoneNumber);
    final result = await _service.makeCallToNumber(phoneNumber, contactName: contactName);
    final history = await _service.getCallHistory();

    state = state.copyWith(
      isCalling: false,
      lastCallResult: result,
      callHistory: history,
    );

    return result;
  }
}

final phoneControllerProvider =
    StateNotifierProvider<PhoneController, PhoneState>((ref) {
  final service = ref.watch(phoneEngineServiceProvider);
  return PhoneController(service);
});
