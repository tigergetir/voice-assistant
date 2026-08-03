import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:jarvis/features/app_integration/presentation/controllers/app_integration_controller.dart';
import 'package:jarvis/features/app_integration/presentation/widgets/app_integration_diagnostics_card.dart';

void main() {
  testWidgets('AppIntegrationDiagnosticsCard renders correctly in developer mode', (tester) async {
    const state = AppIntegrationState(
      installedAppsCount: 22,
      supportedIntegrationsCount: 22,
      lastOpenedAppName: 'WhatsApp',
      failedIntegrationCount: 0,
    );

    await tester.pumpWidget(
      const MaterialApp(
        home: Scaffold(
          body: AppIntegrationDiagnosticsCard(state: state),
        ),
      ),
    );

    expect(find.text('Uygulama Entegrasyon Platformu (Sprint 23)'), findsOneWidget);
    expect(find.text('Kurulu Uygulamalar'), findsOneWidget);
    expect(find.text('22'), findsNWidgets(2)); // Installed count and supported count
    expect(find.text('WhatsApp'), findsOneWidget);
    expect(find.text('Son Açılan Uygulama'), findsOneWidget);
    expect(find.text('Başarısız Entegrasyon'), findsOneWidget);
  });
}
