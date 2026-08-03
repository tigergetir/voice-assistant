import 'package:flutter/material.dart';
import '../../../../core/theme/tokens/app_spacing.dart';
import '../controllers/automation_state.dart';

class AutomationDiagnosticsCard extends StatelessWidget {
  final AutomationState state;

  const AutomationDiagnosticsCard({
    super.key,
    required this.state,
  });

  @override
  Widget build(BuildContext context) {
    final totalCount = state.automations.length;
    final lastResult = state.lastResult;
    final lastExecuted = state.lastExecutedMacro;
    final executionMs = lastResult?.executionTime.inMilliseconds ?? 0;
    final isSuccess = lastResult?.success ?? true;

    return Container(
      padding: AppSpacing.paddingMd,
      decoration: BoxDecoration(
        color: const Color(0xFF141419),
        borderRadius: BorderRadius.circular(16),
        border: Border.all(
          color: Colors.indigoAccent.withOpacity(0.3),
          width: 1,
        ),
        boxShadow: [
          BoxShadow(
            color: Colors.indigoAccent.withOpacity(0.05),
            blurRadius: 10,
            spreadRadius: 2,
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Header
          Row(
            children: [
              Container(
                padding: const EdgeInsets.all(6),
                decoration: BoxDecoration(
                  color: Colors.indigo.withOpacity(0.2),
                  shape: BoxShape.circle,
                ),
                child: const Icon(
                  Icons.auto_mode_rounded,
                  size: 16,
                  color: Colors.indigoAccent,
                ),
              ),
              const SizedBox(width: 8),
              const Text(
                'Otomasyon Motoru (Automation Engine)',
                style: TextStyle(
                  fontSize: 14,
                  fontWeight: FontWeight.bold,
                  color: Colors.white,
                ),
              ),
              const Spacer(),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                decoration: BoxDecoration(
                  color: Colors.indigo.withOpacity(0.2),
                  borderRadius: BorderRadius.circular(8),
                  border: Border.all(
                    color: Colors.indigoAccent,
                    width: 1,
                  ),
                ),
                child: Text(
                  '$totalCount Otomasyon',
                  style: const TextStyle(
                    fontSize: 10,
                    fontWeight: FontWeight.bold,
                    color: Colors.indigoAccent,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),

          // Metrics Grid
          Row(
            children: [
              Expanded(
                child: _buildMetricTile(
                  title: 'Toplam Otomasyon',
                  value: '$totalCount Adet Presets',
                  icon: Icons.alt_route_rounded,
                  accentColor: Colors.indigoAccent,
                ),
              ),
              const SizedBox(width: 8),
              Expanded(
                child: _buildMetricTile(
                  title: 'Son Çalıştırılan',
                  value: lastExecuted?.name ?? (lastResult != null ? 'Çalıştırıldı' : 'Yok'),
                  icon: Icons.play_circle_fill_rounded,
                  accentColor: Colors.cyanAccent,
                ),
              ),
            ],
          ),

          const SizedBox(height: 8),

          Row(
            children: [
              Expanded(
                child: _buildMetricTile(
                  title: 'Çalışma Süresi',
                  value: '${executionMs}ms',
                  icon: Icons.timer_outlined,
                  accentColor: Colors.tealAccent,
                ),
              ),
              const SizedBox(width: 8),
              Expanded(
                child: _buildMetricTile(
                  title: 'Başarı Oranı',
                  value: isSuccess ? '%100 Başarılı' : '%0 Hata',
                  icon: Icons.verified_rounded,
                  accentColor: isSuccess ? Colors.greenAccent : Colors.redAccent,
                ),
              ),
            ],
          ),

          if (lastResult != null) ...[
            const SizedBox(height: 12),
            const Divider(color: Colors.white10, height: 1),
            const SizedBox(height: 8),

            Container(
              padding: const EdgeInsets.all(8),
              decoration: BoxDecoration(
                color: Colors.black26,
                borderRadius: BorderRadius.circular(8),
                border: Border.all(color: Colors.white.withOpacity(0.05)),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Icon(
                        lastResult.success ? Icons.check_circle_outline : Icons.error_outline_rounded,
                        size: 16,
                        color: lastResult.success ? Colors.indigoAccent : Colors.redAccent,
                      ),
                      const SizedBox(width: 8),
                      Text(
                        'Çalıştırılan Adım: ${lastResult.executedSteps} / ${lastResult.executedSteps + lastResult.failedSteps}',
                        style: TextStyle(
                          fontSize: 11,
                          fontWeight: FontWeight.w600,
                          color: lastResult.success ? Colors.white : Colors.redAccent,
                        ),
                      ),
                    ],
                  ),
                  if (lastResult.logs.isNotEmpty) ...[
                    const SizedBox(height: 4),
                    Text(
                      lastResult.logs.first,
                      style: const TextStyle(fontSize: 10, color: Colors.white60),
                    ),
                  ],
                ],
              ),
            ),
          ],
        ],
      ),
    );
  }

  Widget _buildMetricTile({
    required String title,
    required String value,
    required IconData icon,
    required Color accentColor,
  }) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 8),
      decoration: BoxDecoration(
        color: Colors.white.withOpacity(0.03),
        borderRadius: BorderRadius.circular(8),
        border: Border.all(color: Colors.white10),
      ),
      child: Row(
        children: [
          Icon(icon, size: 16, color: accentColor),
          const SizedBox(width: 8),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  title,
                  style: const TextStyle(fontSize: 10, color: Colors.white38),
                ),
                Text(
                  value,
                  style: const TextStyle(
                    fontSize: 11,
                    fontWeight: FontWeight.w600,
                    color: Colors.white,
                  ),
                  overflow: TextOverflow.ellipsis,
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
