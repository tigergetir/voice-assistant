import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:jarvis/features/intent_engine/presentation/widgets/intent_diagnostics_card.dart';

void main() {
  group('IntentDiagnosticsCard Widget Tests', () {
    testWidgets('IntentDiagnosticsCard renders correctly with metrics', (WidgetTester tester) async {
      await tester.pumpWidget(
        const ProviderScope(
          child: MaterialApp(
            home: Scaffold(
              body: IntentDiagnosticsCard(),
            ),
          ),
        ),
      );

      expect(find.text('Intent Intelligence Engine'), findsOneWidget);
      expect(find.text('Toplam Intent'), findsOneWidget);
      expect(find.text('Başarılı Intent'), findsOneWidget);
      expect(find.text('Fallback Sayısı'), findsOneWidget);
      expect(find.text('Son Intent'), findsOneWidget);
    });
  });
}
