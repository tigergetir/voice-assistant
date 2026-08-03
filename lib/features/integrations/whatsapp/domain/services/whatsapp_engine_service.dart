import 'package:jarvis/core/bus/event_bus.dart';
import 'package:jarvis/core/events/jarvis_event.dart';
import 'package:jarvis/core/events/jarvis_event_type.dart';
import 'package:jarvis/core/utils/logger/app_logger.dart';
import 'package:jarvis/features/app_integration/domain/platform/platform_intent_launcher.dart';
import '../entities/whatsapp_result.dart';
import '../handlers/base_whatsapp_handler.dart';
import '../handlers/impl/launch_whatsapp_handler.dart';
import '../handlers/impl/open_chat_handler.dart';
import '../handlers/impl/open_number_handler.dart';
import '../handlers/impl/share_file_handler.dart';
import '../handlers/impl/share_image_handler.dart';
import '../handlers/impl/share_text_handler.dart';
import '../models/whatsapp_info_model.dart';
import '../parser/whatsapp_command_parser.dart';

class WhatsAppEngineService {
  final EventBus _eventBus;
  final Map<String, BaseWhatsAppHandler> _handlers = {};
  WhatsAppInfoModel _infoModel = const WhatsAppInfoModel();

  WhatsAppEngineService([EventBus? eventBus, PlatformIntentLauncher? launcher])
      : _eventBus = eventBus ?? EventBus() {
    final pLauncher = launcher ?? const PlatformIntentLauncher();
    _registerHandler('launch', LaunchWhatsAppHandler(pLauncher));
    _registerHandler('openChat', OpenChatHandler(pLauncher));
    _registerHandler('openNumber', OpenNumberHandler(pLauncher));
    _registerHandler('shareText', ShareTextHandler(pLauncher));
    _registerHandler('shareImage', ShareImageHandler(pLauncher));
    _registerHandler('shareFile', ShareFileHandler(pLauncher));
  }

  WhatsAppInfoModel get infoModel => _infoModel;

  void _registerHandler(String key, BaseWhatsAppHandler handler) {
    _handlers[key] = handler;
  }

  Future<WhatsAppResult> processCommandText(String commandText) async {
    AppLogger.info('WhatsAppEngineService processing command: $commandText');
    final match = WhatsAppCommandParser.parse(commandText);

    if (match == null) {
      final res = WhatsAppResult.failure(
        actionName: 'ParseCommand',
        error: 'WhatsApp komutu anlaşılamadı.',
      );
      _eventBus.publish(JarvisEvent(
        eventType: JarvisEventType.chatOpenFailed,
        sourceEngine: 'WHATSAPP_ENGINE',
        payload: {'error': res.error},
      ));
      return res;
    }

    final handler = _handlers[match.action];
    if (handler == null) {
      final res = WhatsAppResult.failure(
        actionName: match.action,
        error: 'Handler bulunamadı.',
      );
      _eventBus.publish(JarvisEvent(
        eventType: JarvisEventType.chatOpenFailed,
        sourceEngine: 'WHATSAPP_ENGINE',
        payload: {'error': res.error},
      ));
      return res;
    }

    if (match.action.startsWith('share')) {
      _eventBus.publish(JarvisEvent(
        eventType: JarvisEventType.shareStarted,
        sourceEngine: 'WHATSAPP_ENGINE',
        payload: {'action': match.action},
      ));
    }

    final result = await handler.execute(match.params);
    final now = DateTime.now();

    if (result.success) {
      if (match.action == 'launch' || match.action == 'openChat' || match.action == 'openNumber') {
        _infoModel = _infoModel.copyWith(lastLaunch: now);
        _eventBus.publish(JarvisEvent(
          eventType: JarvisEventType.whatsAppOpened,
          sourceEngine: 'WHATSAPP_ENGINE',
          payload: {'action': match.action, 'target': result.targetContact},
        ));
      } else {
        _infoModel = _infoModel.copyWith(lastShare: now);
        _eventBus.publish(JarvisEvent(
          eventType: JarvisEventType.shareCompleted,
          sourceEngine: 'WHATSAPP_ENGINE',
          payload: {'action': match.action},
        ));
      }
    } else {
      if (match.action.startsWith('share')) {
        _eventBus.publish(JarvisEvent(
          eventType: JarvisEventType.shareFailed,
          sourceEngine: 'WHATSAPP_ENGINE',
          payload: {'error': result.error},
        ));
      } else {
        _eventBus.publish(JarvisEvent(
          eventType: JarvisEventType.chatOpenFailed,
          sourceEngine: 'WHATSAPP_ENGINE',
          payload: {'error': result.error},
        ));
      }
    }

    return result;
  }
}
