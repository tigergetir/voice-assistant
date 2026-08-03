import '../entities/sms_command_payload.dart';

abstract final class SMSParser {
  /// Parses raw command string into contactTarget and messageBody
  static SMSCommandPayload parse(String rawCommand) {
    if (rawCommand.trim().isEmpty) {
      return const SMSCommandPayload(contactTarget: '', messageBody: '');
    }

    String text = rawCommand.replaceAll('’', "'").trim();

    // Action patterns to strip at the end or start
    final actionPatterns = [
      RegExp(r'\s+mesaj\s+gönder(sana|sin|yin)?$', caseSensitive: false),
      RegExp(r'\s+mesaj\s+gonder(sana|sin|yin)?$', caseSensitive: false),
      RegExp(r'\s+mesaj\s+at(sana|sin|yin)?$', caseSensitive: false),
      RegExp(r'\s+sms\s+gönder(sana|sin|yin)?$', caseSensitive: false),
      RegExp(r'\s+sms\s+at(sana|sin|yin)?$', caseSensitive: false),
      RegExp(r'\s+mesaj\s+yaz$', caseSensitive: false),
      RegExp(r'\s+sms\s+yaz$', caseSensitive: false),
    ];

    for (final pattern in actionPatterns) {
      text = text.replaceAll(pattern, '').trim();
    }

    if (text.isEmpty) {
      return const SMSCommandPayload(contactTarget: '', messageBody: '');
    }

    // Split first word (recipient name with dative suffix) from the rest of message
    final spaceIndex = text.indexOf(' ');
    String firstWord;
    String restMessage = '';

    if (spaceIndex != -1) {
      firstWord = text.substring(0, spaceIndex).trim();
      restMessage = text.substring(spaceIndex + 1).trim();
    } else {
      firstWord = text.trim();
    }

    String recipientTarget = _stripDativeSuffix(firstWord);

    return SMSCommandPayload(
      contactTarget: recipientTarget,
      messageBody: restMessage,
    );
  }

  static String _stripDativeSuffix(String input) {
    final lower = input.toLowerCase();

    // Specific Turkish relational dative forms
    if (lower == 'anneme' || lower == 'anneyi' || lower == 'annem') {
      return 'Anne';
    }
    if (lower == 'babama' || lower == 'babayi' || lower == 'babam') {
      return 'Baba';
    }
    if (lower == 'kardeşime' || lower == 'kardesime' || lower == 'kardeşim') {
      return 'Kardeş';
    }
    if (lower == 'patrona' || lower == 'patronum') {
      return 'Patron';
    }

    // Apostrophe-based dative suffixes (Ali'ye -> Ali, Mehmet'e -> Mehmet, Ayşe'ye -> Ayşe)
    if (input.contains("'")) {
      final parts = input.split("'");
      if (parts.isNotEmpty && parts[0].trim().isNotEmpty) {
        return parts[0].trim();
      }
    }

    // Non-apostrophe dative suffixes (-ye, -ya, -e, -a)
    final dativeRegexp = RegExp(r'(ye|ya|e|a)$', caseSensitive: false);
    if (input.length > 3 && dativeRegexp.hasMatch(input)) {
      final candidate = input.replaceFirst(dativeRegexp, '');
      if (candidate.length >= 3) {
        return candidate;
      }
    }

    return input;
  }
}
