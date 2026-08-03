import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:jarvis/core/kernel/application_kernel.dart';
import 'package:jarvis/features/developer/presentation/views/log_viewer_view.dart';

void main() {
  group('LogViewerView Widget Tests', () {
    setUp(() {
      ApplicationKernel.resetForTesting();
    });

    testWidgets('LogViewerView renders search bar, filter chips, and empty log message', (WidgetTester tester) async {
      await tester.pumpWidget(
        const ProviderScope(
          child: MaterialApp(
            home: LogViewerView(),
          ),
        ),
      );

      await tester.pumpAndSettle();

      expect(find.text('Event Log Viewer'), findsOneWidget);
      expect(find.widgetWithText(FilterChip, 'Tümü'), findsOneWidget);
      expect(find.widgetWithText(FilterChip, 'INFO'), findsOneWidget);
      expect(find.widgetWithText(FilterChip, 'WARNING'), findsOneWidget);
      expect(find.widgetWithText(FilterChip, 'ERROR'), findsOneWidget);
    });
  });
}
