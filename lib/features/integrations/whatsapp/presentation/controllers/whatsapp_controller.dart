import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:jarvis/core/bus/event_bus.dart';
import '../../domain/entities/whatsapp_result.dart';
import '../../domain/models/whatsapp_info_model.dart';
import '../../domain/services/whatsapp_engine_service.dart';

class WhatsAppController extends StateNotifier<WhatsAppInfoModel> {
  final WhatsAppEngineService _service;

  WhatsAppController(this._service) : super(_service.infoModel);

  Future<WhatsAppResult> processCommand(String text) async {
    final result = await _service.processCommandText(text);
    state = _service.infoModel;
    return result;
  }

  void refreshState() {
    state = _service.infoModel;
  }
}

final whatsAppEngineServiceProvider = Provider<WhatsAppEngineService>((ref) {
  final eventBus = EventBus();
  return WhatsAppEngineService(eventBus);
});

final whatsAppControllerProvider = StateNotifierProvider<WhatsAppController, WhatsAppInfoModel>((ref) {
  final service = ref.watch(whatsAppEngineServiceProvider);
  return WhatsAppController(service);
});
