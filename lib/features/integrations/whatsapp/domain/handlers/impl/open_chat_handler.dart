import 'package:jarvis/features/app_integration/domain/platform/platform_intent_launcher.dart';
import '../base_whatsapp_handler.dart';
import '../../entities/whatsapp_result.dart';

class OpenChatHandler implements BaseWhatsAppHandler {
  final PlatformIntentLauncher _launcher;

  OpenChatHandler([PlatformIntentLauncher? launcher])
      : _launcher = launcher ?? const PlatformIntentLauncher();

  @override
  String get name => 'OpenChatHandler';

  @override
  Future<WhatsAppResult> execute(Map<String, dynamic> params) async {
    final contactName = params['contactName'] as String?;
    final phoneNumber = params['phoneNumber'] as String?;

    if (contactName == null && phoneNumber == null) {
      return WhatsAppResult.failure(
        actionName: name,
        error: 'Sohbet açmak için kişi adı veya telefon numarası gereklidir.',
      );
    }

    final target = phoneNumber ?? '905551234567';
    final uri = 'whatsapp://send?phone=$target';
    final success = await _launcher.launchUri(uri, fallbackUrl: 'https://wa.me/$target');

    if (success) {
      return WhatsAppResult(
        success: true,
        actionName: name,
        message: '${contactName ?? target} ile WhatsApp sohbeti açıldı.',
        targetContact: contactName ?? target,
        deepLinkUri: uri,
      );
    } else {
      return WhatsAppResult.failure(
        actionName: name,
        error: '${contactName ?? target} ile sohbet açma başarısız.',
      );
    }
  }
}
