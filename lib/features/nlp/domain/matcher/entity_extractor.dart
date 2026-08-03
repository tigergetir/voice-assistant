class EntityExtractor {
  static const Set<String> _knownApps = {
    'spotify',
    'youtube music',
    'youtube',
    'vlc',
    'whatsapp',
    'telegram',
    'maps',
    'harita',
    'takvim',
    'notlar',
    'keep',
    'chrome',
    'opera',
    'tarayıcı',
    'browser',
  };

  static const Set<String> _knownCities = {
    'istanbul',
    'ankara',
    'izmir',
    'bursa',
    'antalya',
    'adana',
    'konya',
    'gaziantep',
    'kocaeli',
    'eskişehir',
  };

  Map<String, String> extract(String rawText, String normalizedText) {
    final Map<String, String> entities = {};

    // 1. Phone number extraction (e.g. 05551234567 or 5551234567 or +905...)
    final phoneRegex = RegExp(r'(?:\+?90|0)?\s*([5][0-9]{9})');
    final phoneMatch = phoneRegex.firstMatch(rawText);
    if (phoneMatch != null) {
      entities['phone'] = phoneMatch.group(1)!;
    }

    // 2. Time extraction (e.g. 07:00 or saat 7 veya 7'de)
    final timeRegex = RegExp(r'([0-2]?[0-9][:\.][0-5][0-9])');
    final timeMatch = timeRegex.firstMatch(rawText);
    if (timeMatch != null) {
      entities['time'] = timeMatch.group(1)!;
    }

    // 3. App extraction
    for (final app in _knownApps) {
      if (normalizedText.contains(app)) {
        entities['app'] = app;
        break;
      }
    }

    // 4. City extraction
    for (final city in _knownCities) {
      if (normalizedText.contains(city)) {
        entities['city'] = city;
        break;
      }
    }

    // 5. Person extraction (e.g. Ahmet'i ara -> person: Ahmet)
    final personRegex = RegExp(r'([a-zA-zçğıöşüÇĞİÖŞÜ]+)\x27?(?:i|ı|u|ü|e|a)\s+(?:ara|telefon|mesaj|sohbet)');
    final personMatch = personRegex.firstMatch(rawText);
    if (personMatch != null) {
      final candidate = personMatch.group(1)!;
      if (!_knownApps.contains(candidate.toLowerCase())) {
        entities['person'] = candidate;
      }
    }

    // 6. File / Document extraction (e.g. PDF, resim, dosya)
    if (normalizedText.contains('pdf') || normalizedText.contains('dosya') || normalizedText.contains('resim')) {
      entities['file'] = normalizedText.contains('pdf') ? 'PDF' : 'media_file';
    }

    return entities;
  }
}
