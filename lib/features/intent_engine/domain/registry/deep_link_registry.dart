import '../entities/intent_type.dart';

class DeepLinkConfig {
  final String scheme;
  final String host;
  final String fallbackWebUrl;

  const DeepLinkConfig({
    required this.scheme,
    required this.host,
    required this.fallbackWebUrl,
  });
}

class DeepLinkRegistry {
  final Map<String, Map<IntentType, String Function(Map<String, dynamic> params)>> _deepLinkBuilders = {};

  DeepLinkRegistry() {
    _registerDefaultDeepLinks();
  }

  void _registerDefaultDeepLinks() {
    // Spotify
    registerDeepLink('com.spotify.music', IntentType.media, (params) {
      final query = params['query'] as String? ?? '';
      if (query.isNotEmpty) {
        return 'spotify:search:${Uri.encodeComponent(query)}';
      }
      return 'spotify:';
    });

    // YouTube
    registerDeepLink('com.google.android.youtube', IntentType.voiceSearch, (params) {
      final query = params['query'] as String? ?? '';
      if (query.isNotEmpty) {
        return 'https://www.youtube.com/results?search_query=${Uri.encodeComponent(query)}';
      }
      return 'https://www.youtube.com';
    });

    // WhatsApp
    registerDeepLink('com.whatsapp', IntentType.sms, (params) {
      final phone = params['phone'] as String? ?? '';
      final text = params['text'] as String? ?? '';
      return 'whatsapp://send?phone=$phone&text=${Uri.encodeComponent(text)}';
    });

    // Telegram
    registerDeepLink('org.telegram.messenger', IntentType.sms, (params) {
      final text = params['text'] as String? ?? '';
      return 'tg://msg?text=${Uri.encodeComponent(text)}';
    });

    // Google Maps
    registerDeepLink('com.google.android.apps.maps', IntentType.navigation, (params) {
      final destination = params['destination'] as String? ?? '';
      return 'google.navigation:q=${Uri.encodeComponent(destination)}';
    });

    // Opera / Chrome / Web
    registerDeepLink('com.opera.browser', IntentType.openUrl, (params) {
      final url = params['url'] as String? ?? 'https://www.google.com';
      return url.startsWith('http') ? url : 'https://$url';
    });
    registerDeepLink('com.android.chrome', IntentType.openUrl, (params) {
      final url = params['url'] as String? ?? 'https://www.google.com';
      return url.startsWith('http') ? url : 'https://$url';
    });

    // Gmail
    registerDeepLink('com.google.android.gm', IntentType.email, (params) {
      final to = params['to'] as String? ?? '';
      final subject = params['subject'] as String? ?? '';
      return 'mailto:$to?subject=${Uri.encodeComponent(subject)}';
    });

    // Instagram
    registerDeepLink('com.instagram.android', IntentType.launchApplication, (params) {
      final username = params['username'] as String? ?? '';
      if (username.isNotEmpty) {
        return 'instagram://user?username=$username';
      }
      return 'instagram://app';
    });

    // Google Drive
    registerDeepLink('com.google.android.apps.docs', IntentType.openFolder, (params) {
      return 'googledrive://';
    });
  }

  void registerDeepLink(
    String packageName,
    IntentType type,
    String Function(Map<String, dynamic> params) builder,
  ) {
    _deepLinkBuilders.putIfAbsent(packageName, () => {})[type] = builder;
  }

  String? buildDeepLink(String packageName, IntentType type, Map<String, dynamic> params) {
    final appMap = _deepLinkBuilders[packageName];
    if (appMap != null && appMap.containsKey(type)) {
      return appMap[type]!(params);
    }
    return null;
  }
}
