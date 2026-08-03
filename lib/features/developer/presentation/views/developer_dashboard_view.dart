import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:jarvis/core/theme/tokens/app_spacing.dart';
import 'package:jarvis/core/widgets/app_card.dart';
import '../../../performance/widgets/performance_optimization_card.dart';
import '../../../security/widgets/security_diagnostics_card.dart';
import '../../../voice_experience/widgets/voice_experience_diagnostics_card.dart';
import '../controllers/developer_controller.dart';
import '../widgets/engine_health_card.dart';
import '../widgets/performance_metrics_card.dart';
import 'log_viewer_view.dart';

class DeveloperDashboardView extends ConsumerWidget {
  const DeveloperDashboardView({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final state = ref.watch(developerControllerProvider);
    final controller = ref.read(developerControllerProvider.notifier);

    return Scaffold(
      appBar: AppBar(
        title: const Text('Developer Dashboard'),
        actions: [
          IconButton(
            icon: const Icon(Icons.refresh),
            onPressed: () => controller.refreshData(),
            tooltip: 'Yenile',
          ),
          IconButton(
            icon: const Icon(Icons.list_alt),
            onPressed: () {
              Navigator.push(
                context,
                MaterialPageRoute(builder: (_) => const LogViewerView()),
              );
            },
            tooltip: 'Log Viewer',
          ),
        ],
      ),
      body: SingleChildScrollView(
        padding: AppSpacing.paddingLg,
        child: Column(
          children: [
            // System Information Card
            AppCard(
              child: Padding(
                padding: const EdgeInsets.all(AppSpacing.md),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Sistem & Cihaz Bilgileri',
                      style: Theme.of(context).textTheme.titleMedium?.copyWith(
                            fontWeight: FontWeight.bold,
                          ),
                    ),
                    const Divider(),
                    _buildInfoRow(context, 'Uygulama Sürümü', '1.0.0+1'),
                    _buildInfoRow(context, 'İşletim Sistemi', 'Android 14 (API 34)'),
                    _buildInfoRow(context, 'Cihaz Modeli', 'Google Pixel 8 Pro'),
                    _buildInfoRow(context, 'Kayıtlı Motor Sayısı', '${state.healthCheckList.length}'),
                    _buildInfoRow(context, 'Toplam Kayıtlı Log', '${state.logs.length}'),
                  ],
                ),
              ),
            ),
            AppSpacing.gapMd,

            // Performance Optimization Card
            const PerformanceOptimizationCard(),
            AppSpacing.gapMd,

            // Performance Metrics Card
            PerformanceMetricsCard(snapshot: state.performanceSnapshot),
            AppSpacing.gapMd,

            // Security Diagnostics Card
            const SecurityDiagnosticsCard(),
            AppSpacing.gapMd,

            // Voice Experience Diagnostics Card
            const VoiceExperienceDiagnosticsCard(),
            AppSpacing.gapMd,

            // Engine Health Status Card
            EngineHealthCard(healthList: state.healthCheckList),
          ],
        ),
      ),
    );
  }

  Widget _buildInfoRow(BuildContext context, String label, String value) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 4.0),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(label, style: Theme.of(context).textTheme.bodyMedium),
          Text(
            value,
            style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                  fontWeight: FontWeight.bold,
                ),
          ),
        ],
      ),
    );
  }
}
