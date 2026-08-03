import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../core/theme/tokens/app_spacing.dart';
import '../../../core/widgets/app_card.dart';
import '../presentation/controllers/performance_optimization_controller.dart';
import '../presentation/views/performance_dashboard_view.dart';

class PerformanceOptimizationCard extends ConsumerWidget {
  const PerformanceOptimizationCard({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final state = ref.watch(performanceOptimizationControllerProvider);
    final metrics = state.metrics;

    return AppCard(
      child: Padding(
        padding: const EdgeInsets.all(AppSpacing.md),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Expanded(
                  child: Row(
                    children: [
                      const Icon(Icons.speed, color: Colors.blue),
                      const SizedBox(width: AppSpacing.xs),
                      Expanded(
                        child: Text(
                          'Performance & Battery Optimization',
                          overflow: TextOverflow.ellipsis,
                          style: Theme.of(context).textTheme.titleMedium?.copyWith(
                                fontWeight: FontWeight.bold,
                              ),
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(width: 8),
                _buildStatusBadge('OPTIMIZED', Colors.blue),
              ],
            ),
            const Divider(),
            _buildMetricRow(
              context,
              'CPU Kullanımı',
              '${metrics.cpuUsagePercent.toStringAsFixed(1)}%',
              metrics.cpuUsagePercent > 50 ? Colors.orange : Colors.green,
            ),
            const SizedBox(height: 6),
            _buildMetricRow(
              context,
              'RAM Kullanımı',
              '${metrics.ramUsageMb.toStringAsFixed(1)} MB',
              metrics.ramUsageMb > 200 ? Colors.orange : Colors.green,
            ),
            const SizedBox(height: 6),
            _buildMetricRow(
              context,
              'Pil Durumu',
              '%${metrics.batteryLevel} ${metrics.isCharging ? "(Şarj Oluyor)" : ""}',
              metrics.batteryLevel <= 20 ? Colors.red : Colors.green,
            ),
            const SizedBox(height: 6),
            _buildMetricRow(
              context,
              'Aktif Görevler & Servisler',
              '${metrics.activeServiceCount} Servis Etkin',
              Colors.purple,
            ),
            const SizedBox(height: 12),
            SizedBox(
              width: double.infinity,
              child: OutlinedButton.icon(
                onPressed: () {
                  Navigator.push(
                    context,
                    MaterialPageRoute(builder: (_) => const PerformanceDashboardView()),
                  );
                },
                icon: const Icon(Icons.analytics, size: 18),
                label: const Text('Performans & Pil Paneline Git'),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildMetricRow(
    BuildContext context,
    String label,
    String value,
    Color statusColor,
  ) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Text(
          label,
          style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                fontWeight: FontWeight.w500,
              ),
        ),
        Text(
          value,
          style: Theme.of(context).textTheme.bodySmall?.copyWith(
                color: statusColor,
                fontWeight: FontWeight.bold,
              ),
        ),
      ],
    );
  }

  Widget _buildStatusBadge(String text, Color color) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
      decoration: BoxDecoration(
        color: color.withOpacity(0.15),
        border: Border.all(color: color),
        borderRadius: BorderRadius.circular(4),
      ),
      child: Text(
        text,
        style: TextStyle(
          color: color,
          fontWeight: FontWeight.bold,
          fontSize: 12,
        ),
      ),
    );
  }
}
