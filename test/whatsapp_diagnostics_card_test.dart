import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:jarvis/features/integrations/whatsapp/presentation/widgets/whatsapp_diagnostics_card.dart';

void main() {
  group('WhatsAppDiagnosticsCard Widget Tests', () {
    testWidgets('WhatsAppDiagnosticsCard renders correctly with metrics', (WidgetTester tester) async {
      await tester.pumpWidget(
        const ProviderScope(
          child: MaterialApp(
            home: Scaffold(
              body: WhatsAppDiagnosticsCard(),
            ),
          ),
        ),
      );

      expect(find.text('WhatsApp Integration Pack'), findsOneWidget);
      expect(find.text('WhatsApp Durumu'), findsOneWidget);
      expect(find.text('Sürüm'), findsOneWidget);
      expect(find.text('Son Açılış'), findsOneWidget);
      expect(find.text('Son Paylaşım'), findsOneWidget);
    });
  });
}
