import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:jarvis/features/nlp/presentation/widgets/nlp_diagnostics_card.dart';

void main() {
  group('NlpDiagnosticsCard Widget Tests', () {
    testWidgets('NlpDiagnosticsCard renders correctly with metrics', (WidgetTester tester) async {
      await tester.pumpWidget(
        const ProviderScope(
          child: MaterialApp(
            home: Scaffold(
              body: NlpDiagnosticsCard(),
            ),
          ),
        ),
      );
      await tester.pump();

      expect(find.text('Rule-Based NLP Engine'), findsOneWidget);
      expect(find.text('Son Intent'), findsOneWidget);
      expect(find.text('Confidence'), findsOneWidget);
      expect(find.text('Normalize Edilmiş Komut'), findsOneWidget);
      expect(find.text('İşlem Süresi'), findsOneWidget);
    });
  });
}
