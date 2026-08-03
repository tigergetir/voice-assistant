import 'package:flutter_test/flutter_test.dart';
import 'package:jarvis/features/command/services/command_engine_service.dart';

void main() {
  test('possessive pattern: "Tarkan\'ın Kuzu Kuzu şarkısını çal"', () async {
    final engine = CommandEngineService();
    await engine.onInit();
    final result = engine.analyzeCommand("Spotify'da Tarkan'ın Kuzu Kuzu şarkısını çal");
    print('RESULT: intentCode=${result.intentCode} params=${result.parameters}');
    expect(result.intentCode, 'CONTROL_MEDIA');
    expect(result.parameters['artist'], 'Tarkan');
    expect(result.parameters['track'], 'Kuzu Kuzu');
  });

  test('possessive pattern with multi-word artist: "Sezen Aksu\'nun ... şarkısını çal"', () async {
    final engine = CommandEngineService();
    await engine.onInit();
    final result = engine.analyzeCommand("Sezen Aksu'nun Unutamadım şarkısını Spotify'da çal");
    print('RESULT2: intentCode=${result.intentCode} params=${result.parameters}');
    expect(result.parameters['artist'], 'Sezen Aksu');
    expect(result.parameters['track'], 'Unutamadım');
  });

  test('freeform (no possessive, no dash) still works as before', () async {
    final engine = CommandEngineService();
    await engine.onInit();
    final result = engine.analyzeCommand('Tarkan Kuzu Kuzu çal');
    print('RESULT3: intentCode=${result.intentCode} params=${result.parameters}');
    expect(result.intentCode, 'CONTROL_MEDIA');
  });
}
