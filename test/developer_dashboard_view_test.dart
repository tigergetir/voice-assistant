import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:jarvis/core/kernel/application_kernel.dart';
import 'package:jarvis/features/developer/presentation/views/developer_dashboard_view.dart';

void main() {
  group('DeveloperDashboardView Widget Tests', () {
    setUp(() {
      ApplicationKernel.resetForTesting();
    });

    testWidgets('DeveloperDashboardView renders system info, performance and health cards', (WidgetTester tester) async {
      await tester.pumpWidget(
        const ProviderScope(
          child: MaterialApp(
            home: DeveloperDashboardView(),
          ),
        ),
      );

      await tester.pump();

      expect(find.text('Developer Dashboard'), findsOneWidget);
      expect(find.text('Sistem & Cihaz Bilgileri'), findsOneWidget);
      expect(find.text('Performance & Battery Optimization'), findsOneWidget);
      expect(find.text('Security & Privacy Platform'), findsOneWidget);
    });
  });
}
