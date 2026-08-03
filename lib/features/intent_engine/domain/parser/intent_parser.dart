import '../entities/intent_type.dart';

class ParsedIntentCommand {
  final IntentType intentType;
  final String? packageName;
  final String? appName;
  final Map<String, dynamic> params;
  final String? fallbackWebUrl;

  const ParsedIntentCommand({
    required this.intentType,
    this.packageName,
    this.appName,
    this.params = const {},
    this.fallbackWebUrl,
  });
}

class IntentParser {
  static ParsedIntentCommand? parse(String rawInput) {
    if (rawInput.trim().isEmpty) return null;

    final text = rawInput.trim();
    final lower = text.toLowerCase();

    // 1. Bluetooth / Settings
    if (lower.contains('bluetooth') && lower.contains('ayar')) {
      return const ParsedIntentCommand(
        intentType: IntentType.bluetooth,
        appName: 'Bluetooth Ayarları',
        params: {'action': 'android.settings.BLUETOOTH_SETTINGS'},
      );
    }
    if (lower.contains('wi-fi') || lower.contains('wifi')) {
      return const ParsedIntentCommand(
        intentType: IntentType.wifiSettings,
        appName: 'Wi-Fi Ayarları',
        params: {'action': 'android.settings.WIFI_SETTINGS'},
      );
    }
    if (lower.contains('ayar')) {
      return const ParsedIntentCommand(
        intentType: IntentType.settings,
        appName: 'Ayarlar',
        params: {'action': 'android.settings.SETTINGS'},
      );
    }

    // 2. Spotify media/search
    if (lower.contains('spotify')) {
      final searchRegex = RegExp(r"(?:spotify'da|spotifyda|spotify)\s+(.*?)\s+(?:aç|dinle|çal|ara)", caseSensitive: false);
      final match = searchRegex.firstMatch(text);
      final query = (match != null && match.group(1) != null) ? match.group(1)!.trim() : '';
      return ParsedIntentCommand(
        intentType: IntentType.media,
        packageName: 'com.spotify.music',
        appName: 'Spotify',
        params: {'query': query},
        fallbackWebUrl: query.isNotEmpty ? 'https://open.spotify.com/search/${Uri.encodeComponent(query)}' : 'https://open.spotify.com',
      );
    }

    // 3. YouTube search
    if (lower.contains('youtube')) {
      final searchRegex = RegExp(r"(?:youtube'da|youtubeda|youtube)\s+(.*?)\s+(?:ara|aç|izle)", caseSensitive: false);
      final match = searchRegex.firstMatch(text);
      final query = (match != null && match.group(1) != null) ? match.group(1)!.trim() : '';
      return ParsedIntentCommand(
        intentType: IntentType.voiceSearch,
        packageName: 'com.google.android.youtube',
        appName: 'YouTube',
        params: {'query': query},
        fallbackWebUrl: query.isNotEmpty ? 'https://www.youtube.com/results?search_query=${Uri.encodeComponent(query)}' : 'https://www.youtube.com',
      );
    }

    // 4. WhatsApp chat / message
    if (lower.contains('whatsapp')) {
      final chatRegex = RegExp(r"(?:whatsapp'ta|whatsappta|whatsapp)\s+([A-ZÇĞİÖŞÜa-zçğıöşü]+)\s+ile", caseSensitive: false);
      final match = chatRegex.firstMatch(text);
      final target = (match != null && match.group(1) != null) ? match.group(1)!.trim() : '';
      return ParsedIntentCommand(
        intentType: IntentType.sms,
        packageName: 'com.whatsapp',
        appName: 'WhatsApp',
        params: {'target': target},
        fallbackWebUrl: 'https://web.whatsapp.com',
      );
    }

    // 5. Google Maps navigation
    if (lower.contains('maps') || lower.contains('harita')) {
      final navRegex = RegExp(r"(?:maps'te|mapste|haritada|harita'da)\s+(.*?)\s+(?:git|navigasyon|rotası)", caseSensitive: false);
      final match = navRegex.firstMatch(text);
      final destination = (match != null && match.group(1) != null) ? match.group(1)!.trim() : '';
      return ParsedIntentCommand(
        intentType: IntentType.navigation,
        packageName: 'com.google.android.apps.maps',
        appName: 'Google Maps',
        params: {'destination': destination},
        fallbackWebUrl: destination.isNotEmpty ? 'https://www.google.com/maps/search/${Uri.encodeComponent(destination)}' : 'https://maps.google.com',
      );
    }

    // 6. Opera / Chrome / Open URL
    if (lower.contains('opera') || lower.contains('tarayıcı') || lower.contains('chrome')) {
      final isOpera = lower.contains('opera') || lower.contains('tarayıcı');
      final appName = isOpera ? 'Opera' : 'Google Chrome';
      final packageName = isOpera ? 'com.opera.browser' : 'com.android.chrome';

      final urlRegex = RegExp(r"(?:opera'da|operada|chrome'da|chromeda|tarayıcıda|opera|chrome|tarayıcı)\s+(.*?)\s+(?:aç|ara)", caseSensitive: false);
      final match = urlRegex.firstMatch(text);
      final targetUrl = (match != null && match.group(1) != null) ? match.group(1)!.trim() : '';
      final formattedUrl = targetUrl.contains('.') ? targetUrl : (targetUrl.isNotEmpty ? '$targetUrl.com' : 'https://www.google.com');

      return ParsedIntentCommand(
        intentType: IntentType.openUrl,
        packageName: packageName,
        appName: appName,
        params: {'url': formattedUrl},
        fallbackWebUrl: formattedUrl.startsWith('http') ? formattedUrl : 'https://$formattedUrl',
      );
    }

    // 7. Gmail email compose
    if (lower.contains('gmail') || lower.contains('e-posta') || lower.contains('eposta')) {
      return const ParsedIntentCommand(
        intentType: IntentType.email,
        packageName: 'com.google.android.gm',
        appName: 'Gmail',
        params: {'action': 'compose'},
        fallbackWebUrl: 'https://mail.google.com',
      );
    }

    // 8. Generic launch / search app
    return ParsedIntentCommand(
      intentType: IntentType.launchApplication,
      params: {'rawText': text},
    );
  }
}
