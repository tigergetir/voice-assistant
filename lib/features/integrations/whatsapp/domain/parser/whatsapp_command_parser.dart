class WhatsAppCommandMatch {
  final String action;
  final Map<String, dynamic> params;

  WhatsAppCommandMatch({
    required this.action,
    this.params = const {},
  });
}

class WhatsAppCommandParser {
  static WhatsAppCommandMatch? parse(String text) {
    final lower = text.toLowerCase().trim();

    if (!lower.contains('whatsapp')) {
      return null;
    }

    // 1. Launch WhatsApp
    if (lower == "whatsapp'ı aç." ||
        lower == "whatsapp'ı aç" ||
        lower == "whatsapp aç" ||
        lower == "whatsappı aç") {
      return WhatsAppCommandMatch(action: 'launch');
    }

    // 2. Open chat by phone number (e.g. 905xxxxxxxxx numarasıyla WhatsApp sohbeti aç)
    final numberRegex = RegExp(r'(\+?\d{10,13})\s+numarasıyla\s+whatsapp\s+sohbeti\s+aç');
    final numberMatch = numberRegex.firstMatch(lower);
    if (numberMatch != null) {
      final number = numberMatch.group(1)!;
      return WhatsAppCommandMatch(
        action: 'openNumber',
        params: {'phoneNumber': number},
      );
    }

    // Generic number regex fallback
    final genericNumRegex = RegExp(r'(\d{10,13})');
    if (lower.contains('numara') || lower.contains('numarasıyla')) {
      final genMatch = genericNumRegex.firstMatch(lower);
      if (genMatch != null) {
        return WhatsAppCommandMatch(
          action: 'openNumber',
          params: {'phoneNumber': genMatch.group(1)!},
        );
      }
    }

    // 3. Open chat with contact (e.g. Ahmet ile WhatsApp sohbetini aç)
    final contactRegex = RegExp(r'([a-zA-zçğıöşüÇĞİÖŞÜ]+)\s+ile\s+whatsapp\s+sohbetini\s+aç');
    final contactMatch = contactRegex.firstMatch(lower);
    if (contactMatch != null) {
      final contact = contactMatch.group(1)!;
      return WhatsAppCommandMatch(
        action: 'openChat',
        params: {'contactName': contact},
      );
    }

    // 4. Share image (e.g. Bu resmi WhatsApp'tan paylaş)
    if (lower.contains('resmi') || lower.contains('fotoğrafı') || lower.contains('görseli')) {
      return WhatsAppCommandMatch(
        action: 'shareImage',
        params: {'imagePath': 'shared_image.png'},
      );
    }

    // 5. Share PDF / File (e.g. Bu PDF'yi WhatsApp'ta paylaş)
    if (lower.contains('pdf') || lower.contains('dosya') || lower.contains('belge')) {
      final fileType = lower.contains('pdf') ? 'PDF' : 'Dosya';
      return WhatsAppCommandMatch(
        action: 'shareFile',
        params: {
          'filePath': 'document.pdf',
          'fileType': fileType,
        },
      );
    }

    // 6. Share text (e.g. Bu metni WhatsApp'ta paylaş)
    if (lower.contains('paylaş')) {
      return WhatsAppCommandMatch(
        action: 'shareText',
        params: {'text': text},
      );
    }

    // Default fallback to launch WhatsApp
    return WhatsAppCommandMatch(action: 'launch');
  }
}
