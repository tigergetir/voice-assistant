import 'dart:convert';
import 'package:jarvis/core/utils/logger/app_logger.dart';

class SynonymDictionary {
  final Map<String, String> _synonymToCanonical = {};

  SynonymDictionary() {
    _loadDefaultSynonyms();
  }

  void _loadDefaultSynonyms() {
    const defaultJson = '''
    {
      "synonyms": {
        "launch": ["aç", "başlat", "çalıştır", "göster"],
        "stop": ["kapat", "durdur", "bitir", "sonlandır"],
        "call": ["ara", "telefon et", "çevir", "seslen"],
        "send": ["gönder", "yaz", "ilet", "yolla"],
        "play": ["oynat", "dinle", "çal", "başlat"],
        "pause": ["duraklat", "durdur", "kes", "dondur"],
        "next": ["sonraki", "geç", "ileri"],
        "previous": ["önceki", "geri", "dön"],
        "create": ["oluştur", "kur", "ekle", "ayarla"],
        "navigate": ["git", "yol tarifi", "rotala", "sür"],
        "search": ["bul", "arattır", "sorgula"]
      }
    }
    ''';

    loadFromJson(defaultJson);
  }

  void loadFromJson(String jsonString) {
    try {
      final Map<String, dynamic> data = jsonDecode(jsonString);
      final Map<String, dynamic> synonymsMap = data['synonyms'] ?? {};

      synonymsMap.forEach((canonical, variants) {
        if (variants is List) {
          for (final variant in variants) {
            _synonymToCanonical[variant.toString().toLowerCase()] = canonical;
          }
        }
      });
      AppLogger.info('Loaded ${_synonymToCanonical.length} synonym rules into SynonymDictionary');
    } catch (e) {
      AppLogger.error('Failed to parse SynonymDictionary JSON', e);
    }
  }

  String resolveWord(String word) {
    final lower = word.toLowerCase().trim();
    return _synonymToCanonical[lower] ?? lower;
  }

  String applySynonyms(String normalizedText) {
    if (normalizedText.trim().isEmpty) return '';
    final words = normalizedText.split(RegExp(r'\s+'));
    final resolvedWords = words.map((w) => resolveWord(w)).toList();
    return resolvedWords.join(' ');
  }
}
