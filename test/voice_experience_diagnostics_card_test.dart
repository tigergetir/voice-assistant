import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:jarvis/features/voice_experience/widgets/voice_experience_diagnostics_card.dart';

void main() {
  testWidgets('VoiceExperienceDiagnosticsCard renders properly with default state',
      (WidgetTester tester) async {
    await tester.pumpWidget(
      const ProviderScope(
        child: MaterialApp(
          home: Scaffold(
            body: VoiceExperienceDiagnosticsCard(),
          ),
        ),
      ),
    );

    expect(find.text('Voice Experience Engine'), findsOneWidget);
    expect(find.text('Dinleme Durumu'), findsOneWidget);
    expect(find.text('Son Algılanan Komut'), findsOneWidget);
    expect(find.text('Mikrofon Durumu'), findsOneWidget);
    expect(find.text('TTS Durumu'), findsOneWidget);
    expect(find.text('Accessibility Durumu'), findsOneWidget);
    expect(find.text('IDLE'), findsOneWidget);
  });
}
