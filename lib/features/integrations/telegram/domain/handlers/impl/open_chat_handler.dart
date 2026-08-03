import 'package:jarvis/features/app_integration/domain/platform/platform_intent_launcher.dart';
import '../base_telegram_handler.dart';
import '../../entities/telegram_result.dart';

class OpenChatHandler implements BaseTelegramHandler {
  final PlatformIntentLauncher _launcher;

  OpenChatHandler([PlatformIntentLauncher? launcher])
      : _launcher = launcher ?? const PlatformIntentLauncher();

  @override
  String get name => 'OpenChatHandler';

  @override
  Future<TelegramResult> execute(Map<String, dynamic> params) async {
    final target = params['contactName'] as String? ?? 'user';
    final uri = 'tg://resolve?domain=$target';
    final fallback = 'https://t.me/$target';

    final success = await _launcher.launchUri(uri, fallbackUrl: fallback);

    if (success) {
      return TelegramResult(
        success: true,
        actionName: name,
        message: '$target ile Telegram sohbeti açıldı.',
        targetChannelOrContact: target,
        deepLinkUri: uri,
      );
    } else {
      return TelegramResult.failure(
        actionName: name,
        error: '$target ile Telegram sohbeti açılamadı.',
      );
    }
  }
}
