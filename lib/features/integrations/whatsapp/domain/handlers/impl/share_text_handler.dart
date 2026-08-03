import 'package:jarvis/features/app_integration/domain/platform/platform_intent_launcher.dart';
import '../base_whatsapp_handler.dart';
import '../../entities/whatsapp_result.dart';

class ShareTextHandler implements BaseWhatsAppHandler {
  final PlatformIntentLauncher _launcher;

  ShareTextHandler([PlatformIntentLauncher? launcher])
      : _launcher = launcher ?? const PlatformIntentLauncher();

  @override
  String get name => 'ShareTextHandler';

  @override
  Future<WhatsAppResult> execute(Map<String, dynamic> params) async {
    final text = params['text'] as String? ?? 'JARVIS üzerinden paylaşıldı.';
    final encodedText = Uri.encodeComponent(text);
    final uri = 'whatsapp://send?text=$encodedText';

    final success = await _launcher.launchUri(uri, fallbackUrl: 'https://api.whatsapp.com/send?text=$encodedText');

    if (success) {
      return WhatsAppResult(
        success: true,
        actionName: name,
        message: 'Metin WhatsApp üzerinden başarıyla paylaşıldı.',
        deepLinkUri: uri,
      );
    } else {
      return WhatsAppResult.failure(
        actionName: name,
        error: 'Metin WhatsApp ile paylaşılamadı.',
      );
    }
  }
}
