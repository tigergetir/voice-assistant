class TelegramCommandMatch {
  final String action;
  final Map<String, dynamic> params;

  TelegramCommandMatch({
    required this.action,
    this.params = const {},
  });
}

class TelegramCommandParser {
  static TelegramCommandMatch? parse(String text) {
    final lower = text.toLowerCase().trim();

    if (!lower.contains('telegram')) {
      return null;
    }

    // 1. Launch Telegram
    if (lower == "telegram'ı aç." ||
        lower == "telegram'ı aç" ||
        lower == "telegram aç" ||
        lower == "telegramı aç") {
      return TelegramCommandMatch(action: 'launch');
    }

    // 2. Open Channel (e.g. Telegram kanalını aç)
    if (lower.contains('kanal') || lower.contains('kanalı')) {
      return TelegramCommandMatch(
        action: 'openChannel',
        params: {'channelName': 'telegram'},
      );
    }

    // 3. Open chat with contact (e.g. Telegram'da Ahmet ile sohbeti aç)
    final contactRegex = RegExp(r'telegram\x27?da\s+([a-zA-zçğıöşüÇĞİÖŞÜ]+)\s+ile\s+sohbeti\s+aç');
    final contactMatch = contactRegex.firstMatch(lower);
    if (contactMatch != null) {
      final contact = contactMatch.group(1)!;
      return TelegramCommandMatch(
        action: 'openChat',
        params: {'contactName': contact},
      );
    }

    // Generic contact regex fallback
    final genericContactRegex = RegExp(r'([a-zA-zçğıöşüÇĞİÖŞÜ]+)\s+ile\s+sohbet');
    final genMatch = genericContactRegex.firstMatch(lower);
    if (genMatch != null) {
      return TelegramCommandMatch(
        action: 'openChat',
        params: {'contactName': genMatch.group(1)!},
      );
    }

    // 4. Share image (e.g. Bu resmi Telegram'da paylaş)
    if (lower.contains('resmi') || lower.contains('fotoğrafı') || lower.contains('görseli')) {
      return TelegramCommandMatch(
        action: 'shareImage',
        params: {'imagePath': 'shared_image.png'},
      );
    }

    // 5. Share PDF / File (e.g. Bu PDF'yi Telegram'da paylaş)
    if (lower.contains('pdf') || lower.contains('dosya') || lower.contains('belge')) {
      final fileType = lower.contains('pdf') ? 'PDF' : 'Dosya';
      return TelegramCommandMatch(
        action: 'shareFile',
        params: {
          'filePath': 'document.pdf',
          'fileType': fileType,
        },
      );
    }

    // 6. Share text (e.g. Bu metni Telegram'da paylaş)
    if (lower.contains('paylaş')) {
      return TelegramCommandMatch(
        action: 'shareText',
        params: {'text': text},
      );
    }

    // Default fallback to launch Telegram
    return TelegramCommandMatch(action: 'launch');
  }
}
