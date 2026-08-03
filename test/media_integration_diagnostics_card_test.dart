import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:jarvis/features/integrations/media/presentation/widgets/media_integration_diagnostics_card.dart';

void main() {
  group('MediaIntegrationDiagnosticsCard Widget Tests', () {
    testWidgets('MediaIntegrationDiagnosticsCard renders correctly with metrics', (WidgetTester tester) async {
      await tester.pumpWidget(
        const ProviderScope(
          child: MaterialApp(
            home: Scaffold(
              body: MediaIntegrationDiagnosticsCard(),
            ),
          ),
        ),
      );

      expect(find.text('Media Integration Engine'), findsOneWidget);
      expect(find.text('Varsayılan Medya Uygulaması'), findsOneWidget);
      expect(find.text('Aktif Medya Uygulaması'), findsOneWidget);
      expect(find.text('Son Açılan Medya Uygulaması'), findsOneWidget);
      expect(find.text('Oynatma Durumu'), findsOneWidget);
    });
  });
}
