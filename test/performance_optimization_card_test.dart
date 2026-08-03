import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:jarvis/features/performance/widgets/performance_optimization_card.dart';

void main() {
  testWidgets('PerformanceOptimizationCard renders properly with default state',
      (WidgetTester tester) async {
    await tester.pumpWidget(
      const ProviderScope(
        child: MaterialApp(
          home: Scaffold(
            body: PerformanceOptimizationCard(),
          ),
        ),
      ),
    );

    expect(find.text('Performance & Battery Optimization'), findsOneWidget);
    expect(find.text('CPU Kullanımı'), findsOneWidget);
    expect(find.text('RAM Kullanımı'), findsOneWidget);
    expect(find.text('Pil Durumu'), findsOneWidget);
    expect(find.text('Aktif Görevler & Servisler'), findsOneWidget);
    expect(find.text('OPTIMIZED'), findsOneWidget);
  });
}
