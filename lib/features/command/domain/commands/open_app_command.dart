import '../../entities/command_entity.dart';
import '../../entities/command_intent.dart';
import 'base_command.dart';

class OpenAppCommand extends BaseCommand {
  OpenAppCommand()
      : super(
          CommandEntity(
            id: 'cmd_open_app',
            name: 'OpenAppCommand',
            description: 'Uygulama veya servis başlatma komutu.',
            keywords: const ['ac', 'calistir', 'baslat', 'gir', 'cal', 'dinlet', 'dinle'],
            aliases: const [
              'uygulamasini ac',
              'uygulamasini calistir',
              'muzik uygulamasini ac',
              'spotify dan sarkı ac',
              'spotify cal',
            ],
            intent: CommandIntent.openApp,
            priority: 10,
          ),
        );

  /// Residual text left after stripping the "spotify"/launch-verb noise words.
  /// A non-empty residual means the user named a song/artist (e.g. "spotify -
  /// Tarkan - Kuzu Kuzu" or "spotify'dan kuzu kuzu çal"), so this is really a
  /// playback request that ControlMediaCommand should own — not a bare
  /// "open the app" request.
  String _spotifyResidual(String normalizedInput) {
    return normalizedInput
        .replaceAll('spotify dan', '')
        .replaceAll('spotify den', '')
        .replaceAll('spotify da', '')
        .replaceAll('spotify de', '')
        .replaceAll('spotify i', '')
        .replaceAll('spotify u', '')
        .replaceAll('spotify', '')
        .replaceAll('uygulamasini', '')
        .replaceAll('uygulamasi', '')
        .replaceAll('calistir', '')
        .replaceAll('baslat', '')
        .replaceAll('sarkisini', '')
        .replaceAll('sarkisi', '')
        .replaceAll('parcasini', '')
        .replaceAll('parcasi', '')
        .replaceAll('muzigini', '')
        .replaceAll('muzik', '')
        .replaceAll('gir', '')
        .replaceAll('cal', '')
        .replaceAll('dinlet', '')
        .replaceAll('dinle', '')
        .replaceAll('ac', '')
        .trim();
  }

  @override
  double calculateMatchScore(String normalizedInput) {
    // Exclude flashlight or camera explicit commands
    if (normalizedInput.contains('fener') ||
        normalizedInput.contains('isik') ||
        normalizedInput.contains('kamera') ||
        normalizedInput.contains('fotograf')) {
      return 0.0;
    }

    if (normalizedInput.contains('spotify')) {
      // A bare "spotify aç/çalıştır" (no song named) is a real open-app
      // request. Anything with leftover text (a song/artist) is a playback
      // request — yield to ControlMediaCommand for that.
      return _spotifyResidual(normalizedInput).isEmpty ? 0.95 : 0.4;
    }

    // "Tarkan'ın Kuzu Kuzu şarkısını çal" never says "spotify" — real speech
    // usually doesn't — but naming a song/track/album/playlist together with
    // a play verb is unambiguously a playback request, not "open an app
    // named 'Tarkan'ın Kuzu Kuzu şarkısını'". Yield entirely so
    // ControlMediaCommand (which actually searches/plays) owns it, instead
    // of tying at the same score and winning on registration order.
    final mentionsMusicContent = normalizedInput.contains('sarki') ||
        normalizedInput.contains('parca') ||
        normalizedInput.contains('album') ||
        normalizedInput.contains('playlist');
    final hasPlayVerb = normalizedInput.contains('cal') ||
        normalizedInput.contains('oynat') ||
        normalizedInput.contains('dinlet') ||
        normalizedInput.contains('dinle');
    if (mentionsMusicContent && hasPlayVerb) {
      return 0.0;
    }

    if (normalizedInput.contains('ac') ||
        normalizedInput.contains('calistir') ||
        normalizedInput.contains('baslat') ||
        normalizedInput.contains('cal') ||
        normalizedInput.contains('dinlet')) {
      return 0.95;
    }
    return 0.0;
  }

  @override
  Map<String, dynamic> extractParameters(String normalizedInput) {
    String appName = 'Unknown';
    String query = '';

    if (normalizedInput.contains('spotify')) {
      appName = 'Spotify';
      final cleaned = _spotifyResidual(normalizedInput);

      if (cleaned.isNotEmpty) {
        query = cleaned;
      }
    } else if (normalizedInput.contains('youtube')) {
      appName = 'YouTube';
      String cleaned = normalizedInput
          .replaceAll('youtube dan', '')
          .replaceAll('youtube da', '')
          .replaceAll('youtube u', '')
          .replaceAll('youtube', '')
          .replaceAll('uygulamasini', '')
          .replaceAll('calistir', '')
          .replaceAll('baslat', '')
          .replaceAll('cal', '')
          .replaceAll('ac', '')
          .trim();

      if (cleaned.isNotEmpty) {
        query = cleaned;
      }
    } else if (normalizedInput.contains('opera')) {
      appName = 'Opera';
    } else if (normalizedInput.contains('chrome')) {
      appName = 'Chrome';
    } else if (normalizedInput.contains('tarayici') || normalizedInput.contains('browser')) {
      appName = 'Opera';
    } else if (normalizedInput.contains('whatsapp')) {
      appName = 'WhatsApp';
    } else if (normalizedInput.contains('instagram')) {
      appName = 'Instagram';
    } else if (normalizedInput.contains('muzik')) {
      appName = 'Müzik';
    } else if (normalizedInput.isNotEmpty) {
      String cleaned = normalizedInput
          .replaceAll('uygulamasini', '')
          .replaceAll('uygulamasi', '')
          .replaceAll('calistir', '')
          .replaceAll('baslat', '')
          .replaceAll('gir', '')
          .replaceAll('cal', '')
          .replaceAll('ac', '')
          .trim();

      if (cleaned.isNotEmpty) {
        appName = cleaned.replaceAll(RegExp(r"['\s]"), '');
      }
    }

    final params = <String, dynamic>{'app': appName};
    if (query.isNotEmpty) {
      params['query'] = query;
    }
    return params;
  }
}
