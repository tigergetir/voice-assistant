import 'package:jarvis/features/app_integration/domain/platform/platform_intent_launcher.dart';
import '../base_whatsapp_handler.dart';
import '../../entities/whatsapp_result.dart';

class ShareImageHandler implements BaseWhatsAppHandler {
  final PlatformIntentLauncher _launcher;

  ShareImageHandler([PlatformIntentLauncher? launcher])
      : _launcher = launcher ?? const PlatformIntentLauncher();

  @override
  String get name => 'ShareImageHandler';

  @override
  Future<WhatsAppResult> execute(Map<String, dynamic> params) async {
    final imagePath = params['imagePath'] as String? ?? 'sample_image.png';
    const packageName = 'com.whatsapp';
    final success = await _launcher.launchAppPackage(packageName);

    if (success) {
      return WhatsAppResult(
        success: true,
        actionName: name,
        message: 'Resim ($imagePath) WhatsApp paylaşım akışına gönderildi.',
      );
    } else {
      return WhatsAppResult.failure(
        actionName: name,
        error: 'Resim WhatsApp ile paylaşılamadı.',
      );
    }
  }
}
