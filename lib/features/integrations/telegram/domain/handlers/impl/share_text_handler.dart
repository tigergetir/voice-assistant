import 'package:jarvis/features/app_integration/domain/platform/platform_intent_launcher.dart';
import '../base_telegram_handler.dart';
import '../../entities/telegram_result.dart';

class ShareTextHandler implements BaseTelegramHandler {
  final PlatformIntentLauncher _launcher;

  ShareTextHandler([PlatformIntentLauncher? launcher])
      : _launcher = launcher ?? const PlatformIntentLauncher();

  @override
  String get name => 'ShareTextHandler';

  @override
  Future<TelegramResult> execute(Map<String, dynamic> params) async {
    final text = params['text'] as String? ?? 'JARVIS üzerinden paylaşıldı.';
    final encodedText = Uri.encodeComponent(text);
    final uri = 'tg://msg?text=$encodedText';
    final fallback = 'https://t.me/share/url?url=$encodedText';

    final success = await _launcher.launchUri(uri, fallbackUrl: fallback);

    if (success) {
      return TelegramResult(
        success: true,
        actionName: name,
        message: 'Metin Telegram üzerinden başarıyla paylaşıldı.',
        deepLinkUri: uri,
      );
    } else {
      return TelegramResult.failure(
        actionName: name,
        error: 'Metin Telegram ile paylaşılamadı.',
      );
    }
  }
}
