import 'package:jarvis/features/app_integration/domain/platform/platform_intent_launcher.dart';
import '../base_whatsapp_handler.dart';
import '../../entities/whatsapp_result.dart';

class OpenNumberHandler implements BaseWhatsAppHandler {
  final PlatformIntentLauncher _launcher;

  OpenNumberHandler([PlatformIntentLauncher? launcher])
      : _launcher = launcher ?? const PlatformIntentLauncher();

  @override
  String get name => 'OpenNumberHandler';

  @override
  Future<WhatsAppResult> execute(Map<String, dynamic> params) async {
    final phoneNumber = params['phoneNumber'] as String?;

    if (phoneNumber == null || phoneNumber.isEmpty) {
      return WhatsAppResult.failure(
        actionName: name,
        error: 'Geçerli bir telefon numarası belirtilmedi.',
      );
    }

    final cleanNumber = phoneNumber.replaceAll(RegExp(r'[^0-9]'), '');
    final uri = 'whatsapp://send?phone=$cleanNumber';
    final success = await _launcher.launchUri(uri, fallbackUrl: 'https://wa.me/$cleanNumber');

    if (success) {
      return WhatsAppResult(
        success: true,
        actionName: name,
        message: '$cleanNumber numarasıyla WhatsApp sohbeti başlatıldı.',
        targetContact: cleanNumber,
        deepLinkUri: uri,
      );
    } else {
      return WhatsAppResult.failure(
        actionName: name,
        error: '$cleanNumber numarasıyla sohbet başlatılamadı.',
      );
    }
  }
}
