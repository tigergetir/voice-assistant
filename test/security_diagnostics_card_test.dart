import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:jarvis/features/security/widgets/security_diagnostics_card.dart';

void main() {
  testWidgets('SecurityDiagnosticsCard renders properly with default state',
      (WidgetTester tester) async {
    await tester.pumpWidget(
      const ProviderScope(
        child: MaterialApp(
          home: Scaffold(
            body: SecurityDiagnosticsCard(),
          ),
        ),
      ),
    );

    expect(find.text('Security & Privacy Platform'), findsOneWidget);
    expect(find.text('Security Status'), findsOneWidget);
    expect(find.text('Privacy Status'), findsOneWidget);
    expect(find.text('Permission Summary'), findsOneWidget);
    expect(find.text('Audit Log Count'), findsOneWidget);
    expect(find.text('ENCRYPTED'), findsOneWidget);
  });
}
