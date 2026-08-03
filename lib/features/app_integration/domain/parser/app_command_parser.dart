import '../entities/app_integration_action.dart';

class AppCommandMatch {
  final String packageName;
  final String appName;
  final AppIntegrationAction action;
  final Map<String, dynamic> params;
  final double confidence;

  const AppCommandMatch({
    required this.packageName,
    required this.appName,
    required this.action,
    required this.params,
    required this.confidence,
  });
}

class AppCommandParser {
  static AppCommandMatch? parse(String rawInput) {
    if (rawInput.trim().isEmpty) return null;

    final text = rawInput.trim();
    final lower = text.toLowerCase();

    // Map of keywords to packageName & appName
    final appKeywords = <String, Map<String, String>>{
      'whatsapp': {'pkg': 'com.whatsapp', 'name': 'WhatsApp'},
      'telegram': {'pkg': 'org.telegram.messenger', 'name': 'Telegram'},
      'discord': {'pkg': 'com.discord', 'name': 'Discord'},
      'spotify': {'pkg': 'com.spotify.music', 'name': 'Spotify'},
      'youtube': {'pkg': 'com.google.android.youtube', 'name': 'YouTube'},
      'opera': {'pkg': 'com.opera.browser', 'name': 'Opera'},
      'tarayıcı': {'pkg': 'com.opera.browser', 'name': 'Opera'},
      'browser': {'pkg': 'com.opera.browser', 'name': 'Opera'},
      'chrome': {'pkg': 'com.android.chrome', 'name': 'Google Chrome'},
      'maps': {'pkg': 'com.google.android.apps.maps', 'name': 'Google Maps'},
      'harita': {'pkg': 'com.google.android.apps.maps', 'name': 'Google Maps'},
      'gmail': {'pkg': 'com.google.android.gm', 'name': 'Gmail'},
      'eposta': {'pkg': 'com.google.android.gm', 'name': 'Gmail'},
      'drive': {'pkg': 'com.google.android.apps.docs', 'name': 'Google Drive'},
      'photos': {'pkg': 'com.google.android.apps.photos', 'name': 'Google Photos'},
      'fotoğraflar': {'pkg': 'com.google.android.apps.photos', 'name': 'Google Photos'},
      'instagram': {'pkg': 'com.instagram.android', 'name': 'Instagram'},
      'twitter': {'pkg': 'com.twitter.android', 'name': 'X (Twitter)'},
      'facebook': {'pkg': 'com.facebook.katana', 'name': 'Facebook'},
      'dosyalar': {'pkg': 'com.google.android.documentsui', 'name': 'Dosyalar'},
      'telefon': {'pkg': 'com.google.android.dialer', 'name': 'Telefon'},
      'mesajlar': {'pkg': 'com.google.android.apps.messaging', 'name': 'Mesajlar'},
      'kamera': {'pkg': 'com.android.camera', 'name': 'Kamera'},
      'galeri': {'pkg': 'com.sec.android.gallery3d', 'name': 'Galeri'},
      'hesap makinesi': {'pkg': 'com.google.android.calculator', 'name': 'Hesap Makinesi'},
      'saat': {'pkg': 'com.google.android.deskclock', 'name': 'Saat'},
      'takvim': {'pkg': 'com.google.android.calendar', 'name': 'Takvim'},
      'notlar': {'pkg': 'com.google.android.keep', 'name': 'Notlar'},
    };

    String? matchedPkg;
    String? matchedName;

    for (final entry in appKeywords.entries) {
      if (lower.contains(entry.key)) {
        matchedPkg = entry.value['pkg'];
        matchedName = entry.value['name'];
        break;
      }
    }

    if (matchedPkg == null || matchedName == null) {
      return null;
    }

    AppIntegrationAction action = AppIntegrationAction.launchApp;
    final params = <String, dynamic>{};

    // Action matching rules
    if (lower.contains('ara') || lower.contains('arama')) {
      action = AppIntegrationAction.search;
      final regex = RegExp(r"(?:'da|'de|'ta|'te)\s+(.*?)\s+(?:ara|arama)", caseSensitive: false);
      final match = regex.firstMatch(text);
      if (match != null && match.group(1) != null && match.group(1)!.trim().isNotEmpty) {
        params['query'] = match.group(1)!.trim();
      } else {
        params['query'] = text;
      }
    } else if (lower.contains('sohbet') || lower.contains('mesaj')) {
      action = AppIntegrationAction.openChat;
      final regex = RegExp(r"([A-ZÇĞİÖŞÜa-zçğıöşü]+)\s+ile\s+sohbet", caseSensitive: false);
      final match = regex.firstMatch(text);
      if (match != null && match.group(1) != null) {
        params['target'] = match.group(1)!.trim();
      }
    } else if (lower.contains('git') || lower.contains('navigasyon') || lower.contains('rotası')) {
      action = AppIntegrationAction.openLocation;
      final regex = RegExp(r"(?:'te|'ta|'de|'da)\s+(.*?)\s+(?:git|navigasyon|rotası)", caseSensitive: false);
      final match = regex.firstMatch(text);
      if (match != null && match.group(1) != null) {
        params['destination'] = match.group(1)!.trim();
      }
    } else if (lower.contains('paylaş')) {
      action = AppIntegrationAction.shareText;
      params['text'] = text;
    } else if (lower.contains('aç')) {
      action = AppIntegrationAction.launchApp;
    }

    return AppCommandMatch(
      packageName: matchedPkg,
      appName: matchedName,
      action: action,
      params: params,
      confidence: 0.95,
    );
  }
}
