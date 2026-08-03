import '../../../core/base/base_service.dart';
import '../../../core/utils/logger/app_logger.dart';
import '../entities/command_analysis_result.dart';
import '../domain/commands/base_command.dart';
import '../domain/commands/call_contact_command.dart';
import '../domain/commands/date_command.dart';
import '../domain/commands/flashlight_command.dart';
import '../domain/commands/open_app_command.dart';
import '../domain/commands/open_camera_command.dart';
import '../domain/commands/control_device_command.dart';
import '../domain/commands/control_media_command.dart';
import '../domain/commands/manage_calendar_command.dart';
import '../domain/commands/manage_files_command.dart';
import '../domain/commands/read_notification_command.dart';
import '../domain/commands/run_automation_command.dart';
import '../domain/commands/send_sms_command.dart';
import '../domain/commands/set_alarm_command.dart';
import '../domain/commands/time_command.dart';
import '../domain/commands/unknown_command.dart';
import '../domain/commands/weather_command.dart';
import '../matcher/command_matcher.dart';
import '../parser/command_parser.dart';

class CommandEngineService extends BaseService {
  final List<BaseCommand> _registeredCommands = [];

  List<BaseCommand> get registeredCommands => List.unmodifiable(_registeredCommands);

  @override
  Future<void> onInit() async {
    _registerDefaultCommands();
    AppLogger.info('CommandEngineService initialized with ${_registeredCommands.length} commands.');
  }

  void registerCommand(BaseCommand command) {
    _registeredCommands.removeWhere((c) => c.id == command.id);
    _registeredCommands.add(command);
  }

  void _registerDefaultCommands() {
    registerCommand(TimeCommand());
    registerCommand(DateCommand());
    registerCommand(FlashlightCommand());
    registerCommand(OpenCameraCommand());
    registerCommand(OpenAppCommand());
    registerCommand(WeatherCommand());
    registerCommand(CallContactCommand());
    registerCommand(SendSmsCommand());
    registerCommand(ReadNotificationCommand());
    registerCommand(SetAlarmCommand());
    registerCommand(ManageCalendarCommand());
    registerCommand(ControlMediaCommand());
    registerCommand(ManageFilesCommand());
    registerCommand(ControlDeviceCommand());
    registerCommand(RunAutomationCommand());
  }

  CommandAnalysisResult analyzeCommand(String rawInput) {
    final stopwatch = Stopwatch()..start();
    final normalized = CommandParser.normalize(rawInput);

    if (normalized.isEmpty) {
      stopwatch.stop();
      return CommandAnalysisResult.unknown(
        originalText: rawInput,
        normalizedText: '',
        executionTime: stopwatch.elapsed,
      );
    }

    BaseCommand? bestCommand;
    double maxConfidence = 0.0;

    for (final command in _registeredCommands) {
      if (!command.entity.enabled) continue;

      final confidence = CommandMatcher.evaluateConfidence(command, normalized);
      if (confidence > maxConfidence) {
        maxConfidence = confidence;
        bestCommand = command;
      }
    }

    stopwatch.stop();

    // If highest confidence is below threshold (0.45), classify as UNKNOWN or explicit Spotify search
    if (bestCommand == null || maxConfidence < 0.45) {
      final isExplicitMusicSearch = normalized.contains('spotify') ||
          normalized.contains('sarki') ||
          normalized.contains('parca') ||
          normalized.contains('muzik') ||
          normalized.contains('album') ||
          normalized.contains('playlist');

      if (isExplicitMusicSearch && normalized.isNotEmpty) {
        AppLogger.info('Command Engine: Routing "$rawInput" as Spotify music search.');
        return CommandAnalysisResult(
          intentCode: 'CONTROL_MEDIA',
          intentLabel: 'Medya Kontrolü',
          commandName: 'SpotifySearchFallback',
          confidence: 0.70,
          originalText: rawInput,
          normalizedText: normalized,
          parameters: {'app': 'Spotify', 'action': 'play', 'query': rawInput.trim()},
          executionTime: stopwatch.elapsed,
        );
      }

      final unknownCmd = UnknownCommand();
      return CommandAnalysisResult(
        intentCode: unknownCmd.intent.code,
        intentLabel: unknownCmd.intent.label,
        commandName: unknownCmd.name,
        confidence: maxConfidence > 0 ? maxConfidence * 0.5 : 0.0,
        originalText: rawInput,
        normalizedText: normalized,
        parameters: const {},
        executionTime: stopwatch.elapsed,
      );
    }

    final parameters = bestCommand.extractParameters(normalized)
      ..putIfAbsent('_rawInput', () => rawInput);

    // Always use the original raw input as Spotify query to preserve Turkish characters.
    // (normalized text strips 'ş'→'s', 'ı'→'i' etc. which hurts search quality)
    if (bestCommand is ControlMediaCommand) {
      final existingQuery = parameters['query']?.toString() ?? '';
      if (existingQuery.isEmpty || existingQuery == normalized.trim()) {
        parameters['query'] = rawInput.trim();
        parameters['target'] = rawInput.trim();
      } else {
        // Spoken/typed possessive form: "Tarkan'ın Kuzu Kuzu şarkısını çal".
        // Voice commands can't contain a literal dash, and speech-to-text
        // rarely inserts the apostrophe Turkish orthography calls for before
        // a possessive suffix on a proper noun ("Tarkanın", not "Tarkan'ın")
        // — so the apostrophe is optional here. This is the equivalent of
        // the "artist - track" split for natural speech. Checked on a
        // version of rawInput with only "spotify" removed, so the
        // "şarkısını/çal" words are still present to anchor the split.
        final afterSpotify = rawInput
            .replaceAll(RegExp(r"spotify(dan|den|da|de|i|u|'da|'de|'dan|'den|'i|'u)?", caseSensitive: false), '')
            .replaceAll(RegExp(r'\s+'), ' ')
            .trim();
        final possessiveMatch = RegExp(
          r"^(.+?)'?(?:nın|nin|nun|nün|ın|in|un|ün)\s+(.+?)\s*(?:şarkısını|şarkısı|parçasını|parçası|müziğini)\b",
          caseSensitive: false,
        ).firstMatch(afterSpotify);

        String? possessiveArtist;
        String? possessiveTrack;
        if (possessiveMatch != null) {
          final artist = possessiveMatch.group(1)!.trim();
          final track = possessiveMatch.group(2)!.trim();
          if (artist.isNotEmpty && track.isNotEmpty) {
            possessiveArtist = artist;
            possessiveTrack = track;
          }
        }

        // Remove common Spotify/music keywords from rawInput to get clean song title
        final rawCleaned = rawInput
            .replaceAll(RegExp(r"spotify(dan|den|da|de|i|u|'da|'de|'dan|'den|'i|'u)?", caseSensitive: false), '')
            .replaceAll(RegExp(r'(şarkısını|şarkısı|şarkı|parçasını|parçası|parça|müziğini|müzik)', caseSensitive: false), '')
            .replaceAll(RegExp(r'(oynat|dinlet|dinle|çal|aç|çalıştır|başlat)', caseSensitive: false), '')
            .replaceAll(RegExp(r'\s+'), ' ')
            .trim();

        if (possessiveArtist != null && possessiveTrack != null) {
          parameters['artist'] = possessiveArtist;
          parameters['track'] = possessiveTrack;
          parameters['query'] = '$possessiveTrack $possessiveArtist';
          parameters['target'] = parameters['query'];
        } else if (rawCleaned.isNotEmpty) {
          // Structured "spotify - şarkıcı - şarkı" format: split on the dash
          // separator to get an exact artist/track pair for precise search,
          // instead of a single freeform blob.
          final dashParts = rawCleaned
              .split(RegExp(r'\s*-\s*'))
              .map((s) => s.trim())
              .where((s) => s.isNotEmpty)
              .toList();
          if (dashParts.length == 2) {
            final artist = dashParts[0];
            final track = dashParts[1];
            parameters['artist'] = artist;
            parameters['track'] = track;
            parameters['query'] = '$track $artist';
            parameters['target'] = parameters['query'];
          } else {
            parameters['query'] = rawCleaned;
            parameters['target'] = rawCleaned;
          }
        } else {
          parameters['query'] = rawInput.trim();
          parameters['target'] = rawInput.trim();
        }
      }
    }



    AppLogger.info(
      'Command Engine Matched: ${bestCommand.name} (Intent: ${bestCommand.intent.code}, Score: ${(maxConfidence * 100).toStringAsFixed(1)}%)',
    );

    final overrideIntent = parameters['intent'] as String?;

    return CommandAnalysisResult(
      intentCode: overrideIntent ?? bestCommand.intent.code,
      intentLabel: bestCommand.intent.label,
      commandName: bestCommand.name,
      confidence: maxConfidence,
      originalText: rawInput,
      normalizedText: normalized,
      parameters: parameters,
      executionTime: stopwatch.elapsed,
    );
  }

  /// Returns true if the input resembles a known system command category.
  /// Used to avoid routing real commands (time, alarm, call) to Spotify search.
  bool _looksLikeSystemCommand(String normalized) {
    const systemKeywords = [
      'saat', 'tarih', 'alarm', 'fener', 'isik', 'kamera', 'fotograf',
      'ayar', 'hesap', 'mesaj', 'ara', 'hava', 'arama', 'takvim', 'hatirlatici',
      'bildirim', 'dosya', 'wifi', 'bluetooth', 'pil', 'mod', 'otomasyon',
      'makro', 'cihaz', 'ekran', 'sms', 'rehber', 'ac', 'baslat', 'calistir',
      'uygulama', 'chrome', 'opera', 'browser', 'tarayici', 'whatsapp', 'instagram',
    ];
    for (final kw in systemKeywords) {
      if (normalized.contains(kw)) return true;
    }
    return false;
  }
}
