import '../../entities/command_entity.dart';
import '../../entities/command_intent.dart';
import 'base_command.dart';

class ControlMediaCommand extends BaseCommand {
  ControlMediaCommand()
      : super(
          CommandEntity(
            id: 'cmd_media',
            name: 'ControlMediaCommand',
            description: 'Medya oynatımını ve ses seviyesini kontrol etme.',
            keywords: const ['müzik', 'müziği', 'ses', 'sesi', 'sesini', 'şarkı', 'şarkıyı', 'parça', 'parçayı', 'spotify', 'çal', 'dinlet', 'dinle', 'oynat'],
            aliases: const [
              'müziği durdur',
              'müziği oynat',
              'sonraki şarkıya geç',
              'önceki şarkıya dön',
              'sesi yüzde elli yap',
              'sesi kıs',
              'sesi aç',
              'spotify ı oynat',
            ],
            intent: CommandIntent.controlMedia,
            priority: 9,
          ),
        );

  @override
  double calculateMatchScore(String normalizedInput) {
    // 1. App launching commands ("spotify aç", "spotify uygulamasını aç") MUST let OpenAppCommand win
    if (normalizedInput.contains('ac') || normalizedInput.contains('baslat') || normalizedInput.contains('calistir')) {
      if (!normalizedInput.contains('muzik') && !normalizedInput.contains('sarki') && !normalizedInput.contains('parca')) {
        return 0.0;
      }
    }

    // 2. Explicit volume control commands
    if (normalizedInput.contains('sesi') || normalizedInput.contains('ses seviye')) {
      return 0.95;
    }

    // 3. Media playback controls (durdur, sonraki, önceki, devam et)
    if (normalizedInput.contains('durdur') ||
        normalizedInput.contains('dur') ||
        normalizedInput.contains('sonraki') ||
        normalizedInput.contains('onceki') ||
        normalizedInput.contains('pas gec')) {
      return 0.95;
    }

    // 4. Explicit music playback queries (must combine music nouns or explicit spotify search)
    final hasMusicNoun = normalizedInput.contains('spotify') ||
        normalizedInput.contains('sarki') ||
        normalizedInput.contains('muzik') ||
        normalizedInput.contains('parca') ||
        normalizedInput.contains('album') ||
        normalizedInput.contains('playlist');

    final hasPlayVerb = normalizedInput.contains('cal') ||
        normalizedInput.contains('oynat') ||
        normalizedInput.contains('dinlet');

    if (hasMusicNoun && (hasPlayVerb || normalizedInput.contains('spotify'))) {
      return 0.95;
    }

    // 5. Bare "<Artist> <Song> çal/oynat/dinle" with no music-noun and no
    // "spotify" mention at all (e.g. "Tarkan Kuzu Kuzu çal" said by voice).
    // "çal" specifically means "play" in Turkish — as opposed to "çalıştır"
    // (run/launch an app) — so a standalone "çal"/"oynat"/"dinle" alongside
    // 2+ other words is a strong signal this names a song, not an app to
    // open. Scored just above OpenAppCommand's generic 0.95 fallback so this
    // wins the tie outright instead of depending on registration order.
    if (!hasMusicNoun) {
      final words = normalizedInput.split(' ').where((w) => w.isNotEmpty).toList();
      final hasBarePlayVerb = words.contains('cal') || words.contains('oynat') || words.contains('dinle') || words.contains('dinlet');
      if (hasBarePlayVerb) {
        final residualWordCount = words
            .where((w) => w != 'cal' && w != 'oynat' && w != 'dinle' && w != 'dinlet')
            .length;
        if (residualWordCount >= 2) {
          return 0.96;
        }
      }
    }

    return 0.0;
  }

  @override
  Map<String, dynamic> extractParameters(String normalizedInput) {
    String query = '';
    String action = 'play';

    if (normalizedInput.contains('durdur') || normalizedInput.contains('dur')) {
      action = 'pause';
    } else if (normalizedInput.contains('sonraki') || normalizedInput.contains('ileri')) {
      action = 'next';
    } else if (normalizedInput.contains('onceki') || normalizedInput.contains('geri')) {
      action = 'previous';
    } else {
      String cleaned = normalizedInput
          .replaceAll('spotify dan', '')
          .replaceAll('spotify den', '')
          .replaceAll('spotify da', '')
          .replaceAll('spotify de', '')
          .replaceAll('spotify i', '')
          .replaceAll('spotify u', '')
          .replaceAll('spotify', '')
          .replaceAll('sarkisini', '')
          .replaceAll('sarkisi', '')
          .replaceAll('sarki', '')
          .replaceAll('parcasini', '')
          .replaceAll('parca', '')
          .replaceAll('muzigini', '')
          .replaceAll('muzik', '')
          .replaceAll('oynat', '')
          .replaceAll('dinlet', '')
          .replaceAll('dinle', '')
          .replaceAll('cal', '')
          .replaceAll('ac', '')
          .trim();

      if (cleaned.isNotEmpty) {
        query = cleaned;
      } else {
        query = normalizedInput.trim();
      }
    }

    final params = <String, dynamic>{
      'action': action,
      'app': 'Spotify',
    };

    if (query.isNotEmpty) {
      params['query'] = query;
      params['target'] = query;
    }

    return params;
  }
}
