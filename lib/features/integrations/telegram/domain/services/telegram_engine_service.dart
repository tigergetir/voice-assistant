import 'package:jarvis/core/bus/event_bus.dart';
import 'package:jarvis/core/events/jarvis_event.dart';
import 'package:jarvis/core/events/jarvis_event_type.dart';
import 'package:jarvis/core/utils/logger/app_logger.dart';
import 'package:jarvis/features/app_integration/domain/platform/platform_intent_launcher.dart';
import '../entities/telegram_result.dart';
import '../handlers/base_telegram_handler.dart';
import '../handlers/impl/launch_telegram_handler.dart';
import '../handlers/impl/open_channel_handler.dart';
import '../handlers/impl/open_chat_handler.dart';
import '../handlers/impl/share_file_handler.dart';
import '../handlers/impl/share_image_handler.dart';
import '../handlers/impl/share_text_handler.dart';
import '../models/telegram_info_model.dart';
import '../parser/telegram_command_parser.dart';

class TelegramEngineService {
  final EventBus _eventBus;
  final Map<String, BaseTelegramHandler> _handlers = {};
  TelegramInfoModel _infoModel = const TelegramInfoModel();

  TelegramEngineService([EventBus? eventBus, PlatformIntentLauncher? launcher])
      : _eventBus = eventBus ?? EventBus() {
    final pLauncher = launcher ?? const PlatformIntentLauncher();
    _registerHandler('launch', LaunchTelegramHandler(pLauncher));
    _registerHandler('openChat', OpenChatHandler(pLauncher));
    _registerHandler('openChannel', OpenChannelHandler(pLauncher));
    _registerHandler('shareText', ShareTextHandler(pLauncher));
    _registerHandler('shareImage', ShareImageHandler(pLauncher));
    _registerHandler('shareFile', ShareFileHandler(pLauncher));
  }

  TelegramInfoModel get infoModel => _infoModel;

  void _registerHandler(String key, BaseTelegramHandler handler) {
    _handlers[key] = handler;
  }

  Future<TelegramResult> processCommandText(String commandText) async {
    AppLogger.info('TelegramEngineService processing command: $commandText');
    final match = TelegramCommandParser.parse(commandText);

    if (match == null) {
      final res = TelegramResult.failure(
        actionName: 'ParseCommand',
        error: 'Telegram komutu anlaşılamadı.',
      );
      _eventBus.publish(JarvisEvent(
        eventType: JarvisEventType.chatOpenFailed,
        sourceEngine: 'TELEGRAM_ENGINE',
        payload: {'error': res.error},
      ));
      return res;
    }

    final handler = _handlers[match.action];
    if (handler == null) {
      final res = TelegramResult.failure(
        actionName: match.action,
        error: 'Handler bulunamadı.',
      );
      _eventBus.publish(JarvisEvent(
        eventType: JarvisEventType.chatOpenFailed,
        sourceEngine: 'TELEGRAM_ENGINE',
        payload: {'error': res.error},
      ));
      return res;
    }

    if (match.action.startsWith('share')) {
      _eventBus.publish(JarvisEvent(
        eventType: JarvisEventType.shareStarted,
        sourceEngine: 'TELEGRAM_ENGINE',
        payload: {'action': match.action},
      ));
    }

    final result = await handler.execute(match.params);
    final now = DateTime.now();

    if (result.success) {
      if (match.action == 'launch' || match.action == 'openChat' || match.action == 'openChannel') {
        _infoModel = _infoModel.copyWith(lastLaunch: now);
        _eventBus.publish(JarvisEvent(
          eventType: JarvisEventType.telegramOpened,
          sourceEngine: 'TELEGRAM_ENGINE',
          payload: {'action': match.action, 'target': result.targetChannelOrContact},
        ));
      } else {
        _infoModel = _infoModel.copyWith(lastShare: now);
        _eventBus.publish(JarvisEvent(
          eventType: JarvisEventType.shareCompleted,
          sourceEngine: 'TELEGRAM_ENGINE',
          payload: {'action': match.action},
        ));
      }
    } else {
      if (match.action == 'openChannel') {
        _eventBus.publish(JarvisEvent(
          eventType: JarvisEventType.channelOpenFailed,
          sourceEngine: 'TELEGRAM_ENGINE',
          payload: {'error': result.error},
        ));
      } else if (match.action.startsWith('share')) {
        _eventBus.publish(JarvisEvent(
          eventType: JarvisEventType.shareFailed,
          sourceEngine: 'TELEGRAM_ENGINE',
          payload: {'error': result.error},
        ));
      } else {
        _eventBus.publish(JarvisEvent(
          eventType: JarvisEventType.chatOpenFailed,
          sourceEngine: 'TELEGRAM_ENGINE',
          payload: {'error': result.error},
        ));
      }
    }

    return result;
  }
}
