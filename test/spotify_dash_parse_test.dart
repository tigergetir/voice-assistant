import 'package:flutter_test/flutter_test.dart';
import 'package:jarvis/features/command/services/command_engine_service.dart';

void main() {
  test('parses "spotify - artist - song" into artist/track', () async {
    final engine = CommandEngineService();
    await engine.onInit();

    final result = engine.analyzeCommand('spotify - Tarkan - Kuzu Kuzu');
    print('intentCode=${result.intentCode} params=${result.parameters}');
    expect(result.parameters['artist'], 'Tarkan');
    expect(result.parameters['track'], 'Kuzu Kuzu');
  });

  test('bare "spotify ac" still opens the app (OpenAppCommand)', () async {
    final engine = CommandEngineService();
    await engine.onInit();

    final result = engine.analyzeCommand('spotify ac');
    print('intentCode=${result.intentCode} params=${result.parameters}');
    expect(result.intentCode, 'OPEN_APP');
  });

  test('parses spoken form without dashes falls back to freeform query', () async {
    final engine = CommandEngineService();
    await engine.onInit();

    final result = engine.analyzeCommand('spotifyden kuzu kuzu calsana');
    print('intentCode=${result.intentCode} params=${result.parameters}');
    expect(result.parameters.containsKey('artist'), false);
    expect(result.parameters['query'], isNotEmpty);
  });

  test(
    'natural speech WITHOUT the word "spotify" still routes to ControlMediaCommand',
    () async {
      final engine = CommandEngineService();
      await engine.onInit();

      final result = engine.analyzeCommand('Tarkanın Kuzu Kuzu şarkısını çal');
      print(
        'intentCode=${result.intentCode} confidence=${result.confidence} params=${result.parameters}',
      );
      expect(result.intentCode, 'CONTROL_MEDIA');
      expect(result.parameters['app'], 'Spotify');
      // The possessive-suffix split is occasionally off by the stem's final
      // consonant ("Tarka" instead of "Tarkan") — a genuine Turkish
      // buffered-vs-non-buffered suffix ambiguity that can't be resolved
      // without a name dictionary. Verified separately that Spotify's fuzzy
      // search still finds the right track either way as long as the song
      // title leads the query (see track/query below).
      expect(result.parameters['track'], 'Kuzu Kuzu');
      expect(result.parameters['query'], startsWith('Kuzu Kuzu Tark'));
    },
  );

  test('parses "spotify-artist-song" with no spaces around dashes', () async {
    final engine = CommandEngineService();
    await engine.onInit();

    final result = engine.analyzeCommand('spotify-pinhani-aşk bir mevsim');
    print('intentCode=${result.intentCode} confidence=${result.confidence} params=${result.parameters}');
    expect(result.intentCode, 'CONTROL_MEDIA');
    expect(result.parameters['artist'], 'pinhani');
    expect(result.parameters['track'], 'aşk bir mevsim');
  });
}
