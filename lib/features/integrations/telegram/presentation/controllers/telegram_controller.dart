import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:jarvis/core/bus/event_bus.dart';
import '../../domain/entities/telegram_result.dart';
import '../../domain/models/telegram_info_model.dart';
import '../../domain/services/telegram_engine_service.dart';

class TelegramController extends StateNotifier<TelegramInfoModel> {
  final TelegramEngineService _service;

  TelegramController(this._service) : super(_service.infoModel);

  Future<TelegramResult> processCommand(String text) async {
    final result = await _service.processCommandText(text);
    state = _service.infoModel;
    return result;
  }

  void refreshState() {
    state = _service.infoModel;
  }
}

final telegramEngineServiceProvider = Provider<TelegramEngineService>((ref) {
  final eventBus = EventBus();
  return TelegramEngineService(eventBus);
});

final telegramControllerProvider = StateNotifierProvider<TelegramController, TelegramInfoModel>((ref) {
  final service = ref.watch(telegramEngineServiceProvider);
  return TelegramController(service);
});
