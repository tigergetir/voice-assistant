import 'package:flutter/material.dart';
import 'package:jarvis/core/theme/tokens/app_spacing.dart';
import 'package:jarvis/core/widgets/app_card.dart';
import 'package:jarvis/features/developer/data/models/performance_snapshot_model.dart';

class PerformanceMetricsCard extends StatelessWidget {
  final PerformanceSnapshotModel? snapshot;

  const PerformanceMetricsCard({super.key, this.snapshot});

  @override
  Widget build(BuildContext context) {
    if (snapshot == null) return const SizedBox.shrink();

    final snap = snapshot!;
    final uptimeSec = (snap.appUptimeMs / 1000).toStringAsFixed(0);

    return AppCard(
      child: Padding(
        padding: const EdgeInsets.all(AppSpacing.md),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'Performans Metrikleri',
              style: Theme.of(context).textTheme.titleMedium?.copyWith(
                    fontWeight: FontWeight.bold,
                  ),
            ),
            const Divider(),
            _buildMetricRow(context, 'Uygulama Çalışma Süresi', '$uptimeSec sn'),
            _buildMetricRow(context, 'Tahmini Bellek Kullanımı', '${snap.memoryUsageMb} MB'),
            _buildMetricRow(context, 'CPU Yükü', '%${snap.cpuLoadPercentage}'),
            _buildMetricRow(context, 'Komut İşleme Gecikmesi', '${snap.commandLatencyMs} ms'),
            _buildMetricRow(context, 'Intent Çözümleme Süresi', '${snap.intentResolutionMs} ms'),
            _buildMetricRow(context, 'Workflow Çalışma Süresi', '${snap.workflowLatencyMs} ms'),
            _buildMetricRow(context, 'Platform Channel Gecikmesi', '${snap.platformChannelLatencyMs} ms'),
          ],
        ),
      ),
    );
  }

  Widget _buildMetricRow(BuildContext context, String label, String value) {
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
                  color: Theme.of(context).colorScheme.primary,
                ),
          ),
        ],
      ),
    );
  }
}
