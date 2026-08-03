import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:jarvis/features/workflow/presentation/widgets/workflow_diagnostics_card.dart';

void main() {
  group('WorkflowDiagnosticsCard Widget Tests', () {
    testWidgets('WorkflowDiagnosticsCard renders correctly with metrics', (WidgetTester tester) async {
      await tester.pumpWidget(
        const ProviderScope(
          child: MaterialApp(
            home: Scaffold(
              body: WorkflowDiagnosticsCard(),
            ),
          ),
        ),
      );

      expect(find.text('Workflow & Routine Engine'), findsOneWidget);
      expect(find.text('Toplam Workflow'), findsOneWidget);
      expect(find.text('Son Çalıştırılan Workflow'), findsOneWidget);
      expect(find.text('Çalışma Süresi'), findsOneWidget);
      expect(find.text('Başarı Oranı'), findsOneWidget);
      expect(find.text('Son Hata'), findsOneWidget);
    });
  });
}
