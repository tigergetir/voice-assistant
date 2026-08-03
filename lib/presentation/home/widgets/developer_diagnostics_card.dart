import 'package:flutter/material.dart';
import '../../../core/diagnostics/diagnostics_service.dart';
import '../../../core/theme/tokens/app_radius.dart';
import '../../../core/theme/tokens/app_spacing.dart';
import '../../../core/utils/extensions/context_extensions.dart';
import '../../../core/widgets/app_card.dart';

class DeveloperDiagnosticsCard extends StatelessWidget {
  final SystemDiagnosticsModel diagnostics;

  const DeveloperDiagnosticsCard({
    super.key,
    required this.diagnostics,
  });

  @override
  Widget build(BuildContext context) {
    return AppCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Row(
                children: [
                  const Icon(Icons.developer_mode_rounded, color: Colors.amber, size: 20),
                  AppSpacing.gapSm,
                  Text(
                    'Geliştirici Teşhis Paneli (Kernel)',
                    style: context.textTheme.titleMedium?.copyWith(
                      color: Colors.amber,
                      fontWeight: FontWeight.bold,
                      fontSize: 13,
                    ),
                  ),
                ],
              ),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
                decoration: BoxDecoration(
                  color: Colors.amber.withValues(alpha: 0.15),
                  borderRadius: BorderRadius.circular(AppRadius.circular),
                  border: Border.all(color: Colors.amber.withValues(alpha: 0.4)),
                ),
                child: Text(
                  diagnostics.appVersion,
                  style: const TextStyle(color: Colors.amber, fontSize: 10, fontWeight: FontWeight.bold),
                ),
              ),
            ],
          ),
          const SizedBox(height: 10),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                'Çalışan Motorlar (${diagnostics.runningEnginesCount}):',
                style: const TextStyle(color: Colors.white70, fontSize: 12),
              ),
              Text(
                'Sağlık: ${diagnostics.overallHealth.label}',
                style: TextStyle(
                  color: diagnostics.overallHealth.code == 'HEALTHY'
                      ? Colors.greenAccent
                      : Colors.orangeAccent,
                  fontSize: 12,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ],
          ),
          const SizedBox(height: 6),
          Wrap(
            spacing: 6,
            runSpacing: 6,
            children: diagnostics.engineStates.entries.map((entry) {
              return Container(
                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                decoration: BoxDecoration(
                  color: const Color(0xFF1C1C1E),
                  borderRadius: BorderRadius.circular(AppRadius.sm),
                  border: Border.all(color: Colors.white12),
                ),
                child: Text(
                  '${entry.key}: ${entry.value}',
                  style: const TextStyle(color: Colors.white, fontSize: 11),
                ),
              );
            }).toList(),
          ),
          const Divider(color: Colors.white12, height: 16),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                'Toplam Olay Sayısı: ${diagnostics.totalEventsCount}',
                style: const TextStyle(color: Colors.white54, fontSize: 11),
              ),
              Expanded(
                child: Text(
                  'Son Olay: ${diagnostics.lastEventSummary}',
                  textAlign: TextAlign.end,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(color: Colors.white54, fontSize: 11),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}
