import 'package:jarvis/features/app_integration/domain/platform/platform_intent_launcher.dart';
import '../base_telegram_handler.dart';
import '../../entities/telegram_result.dart';

class OpenChannelHandler implements BaseTelegramHandler {
  final PlatformIntentLauncher _launcher;

  OpenChannelHandler([PlatformIntentLauncher? launcher])
      : _launcher = launcher ?? const PlatformIntentLauncher();

  @override
  String get name => 'OpenChannelHandler';

  @override
  Future<TelegramResult> execute(Map<String, dynamic> params) async {
    final channel = params['channelName'] as String? ?? 'telegram';
    final uri = 'tg://resolve?domain=$channel';
    final fallback = 'https://t.me/$channel';

    final success = await _launcher.launchUri(uri, fallbackUrl: fallback);

    if (success) {
      return TelegramResult(
        success: true,
        actionName: name,
        message: '$channel Telegram kanalı açıldı.',
        targetChannelOrContact: channel,
        deepLinkUri: uri,
      );
    } else {
      return TelegramResult.failure(
        actionName: name,
        error: '$channel Telegram kanalı açılamadı.',
      );
    }
  }
}
