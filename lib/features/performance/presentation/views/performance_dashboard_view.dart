import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../../core/theme/tokens/app_spacing.dart';
import '../../../../core/widgets/app_card.dart';
import '../controllers/performance_optimization_controller.dart';

class PerformanceDashboardView extends ConsumerWidget {
  const PerformanceDashboardView({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final state = ref.watch(performanceOptimizationControllerProvider);
    final controller = ref.read(performanceOptimizationControllerProvider.notifier);
    final metrics = state.metrics;

    return Scaffold(
      appBar: AppBar(
        title: const Text('Performans ve Pil Paneli'),
        actions: [
          IconButton(
            icon: const Icon(Icons.refresh),
            onPressed: () => controller.refreshMetrics(),
            tooltip: 'Yenile',
          ),
          IconButton(
            icon: const Icon(Icons.cleaning_services),
            onPressed: () {
              controller.trimMemoryCache();
              ScaffoldMessenger.of(context).showSnackBar(
                const SnackBar(content: Text('Bellek önbelleği temizlendi.')),
              );
            },
            tooltip: 'Önbellek Temizle',
          ),
        ],
      ),
      body: SingleChildScrollView(
        padding: AppSpacing.paddingLg,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Performance Overview
            AppCard(
              child: Padding(
                padding: const EdgeInsets.all(AppSpacing.md),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Canlı Sistem Metrikleri',
                      style: Theme.of(context).textTheme.titleMedium?.copyWith(
                            fontWeight: FontWeight.bold,
                          ),
                    ),
                    const Divider(),
                    _buildRow(context, 'CPU Kullanımı', '${metrics.cpuUsagePercent.toStringAsFixed(1)}%'),
                    _buildRow(context, 'RAM Kullanımı', '${metrics.ramUsageMb.toStringAsFixed(1)} MB'),
                    _buildRow(context, 'Pil Kullanımı', '%${metrics.batteryLevel}'),
                    _buildRow(context, 'Son Komut İşleme Süresi', '${metrics.lastCommandDurationMs} ms'),
                    _buildRow(context, 'Workflow Çalışma Süresi', '${metrics.lastWorkflowDurationMs} ms'),
                    _buildRow(context, 'Aktif Servis Sayısı', '${metrics.activeServiceCount} Servis'),
                  ],
                ),
              ),
            ),
            AppSpacing.gapMd,

            // Battery Optimization Guidance Card
            AppCard(
              child: Padding(
                padding: const EdgeInsets.all(AppSpacing.md),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Pil ve Güç Tasarrufu Önerileri',
                      style: Theme.of(context).textTheme.titleMedium?.copyWith(
                            fontWeight: FontWeight.bold,
                          ),
                    ),
                    const Divider(),
                    if (state.suggestions.isEmpty)
                      const Text('Tüm sistemler optimum pil performansı sunuyor.')
                    else
                      ...state.suggestions.map((s) => Padding(
                            padding: const EdgeInsets.symmetric(vertical: 4.0),
                            child: Row(
                              children: [
                                const Icon(Icons.check_circle, color: Colors.green, size: 18),
                                const SizedBox(width: 8),
                                Expanded(child: Text(s)),
                              ],
                            ),
                          )),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildRow(BuildContext context, String label, String value) {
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
