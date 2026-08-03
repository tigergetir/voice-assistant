import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:jarvis/features/integrations/telegram/presentation/widgets/telegram_diagnostics_card.dart';

void main() {
  group('TelegramDiagnosticsCard Widget Tests', () {
    testWidgets('TelegramDiagnosticsCard renders correctly with metrics', (WidgetTester tester) async {
      await tester.pumpWidget(
        const ProviderScope(
          child: MaterialApp(
            home: Scaffold(
              body: TelegramDiagnosticsCard(),
            ),
          ),
        ),
      );

      expect(find.text('Telegram Integration Pack'), findsOneWidget);
      expect(find.text('Telegram Durumu'), findsOneWidget);
      expect(find.text('Sürüm'), findsOneWidget);
      expect(find.text('Son Açılış'), findsOneWidget);
      expect(find.text('Son Paylaşım'), findsOneWidget);
      expect(find.text('Desteklenen Özellikler'), findsOneWidget);
    });
  });
}
