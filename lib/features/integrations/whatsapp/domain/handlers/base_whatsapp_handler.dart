import '../entities/whatsapp_result.dart';

abstract class BaseWhatsAppHandler {
  String get name;
  Future<WhatsAppResult> execute(Map<String, dynamic> params);
}
