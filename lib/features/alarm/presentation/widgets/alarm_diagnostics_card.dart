import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import '../../../../core/theme/tokens/app_spacing.dart';
import '../controllers/alarm_state.dart';

class AlarmDiagnosticsCard extends StatelessWidget {
  final AlarmState state;

  const AlarmDiagnosticsCard({
    super.key,
    required this.state,
  });

  @override
  Widget build(BuildContext context) {
    final dateFormat = DateFormat('dd.MM.yyyy HH:mm');
    final timeFormat = DateFormat('HH:mm');
    final latestAlarm = state.latestAlarm;
    final lastResult = state.lastResult;

    return Container(
      padding: AppSpacing.paddingMd,
      decoration: BoxDecoration(
        color: const Color(0xFF141419),
        borderRadius: BorderRadius.circular(16),
        border: Border.all(
          color: Colors.redAccent.withOpacity(0.3),
          width: 1,
        ),
        boxShadow: [
          BoxShadow(
            color: Colors.redAccent.withOpacity(0.05),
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
                  color: Colors.red.withOpacity(0.2),
                  shape: BoxShape.circle,
                ),
                child: const Icon(
                  Icons.alarm_on_rounded,
                  size: 16,
                  color: Colors.redAccent,
                ),
              ),
              const SizedBox(width: 8),
              const Text(
                'Alarm Motoru (Alarm Engine)',
                style: TextStyle(
                  fontSize: 14,
                  fontWeight: FontWeight.bold,
                  color: Colors.white,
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
                  title: 'Toplam Alarm',
                  value: '${state.totalCount} Adet',
                  icon: Icons.alarm_rounded,
                  accentColor: Colors.redAccent,
                ),
              ),
              const SizedBox(width: 8),
              Expanded(
                child: _buildMetricTile(
                  title: 'Aktif Alarm',
                  value: '${state.activeCount} Aktif',
                  icon: Icons.check_circle_outline_rounded,
                  accentColor: Colors.greenAccent,
                ),
              ),
            ],
          ),

          const SizedBox(height: 8),

          Row(
            children: [
              Expanded(
                child: _buildMetricTile(
                  title: 'Son Oluşturulan',
                  value: latestAlarm != null
                      ? '${timeFormat.format(latestAlarm.nextTriggerTime)} (${latestAlarm.repeatType.label})'
                      : 'Yok',
                  icon: Icons.add_alarm_rounded,
                  accentColor: Colors.orangeAccent,
                ),
              ),
              const SizedBox(width: 8),
              Expanded(
                child: _buildMetricTile(
                  title: 'Yaklaşan Tetiklenme',
                  value: latestAlarm != null
                      ? dateFormat.format(latestAlarm.nextTriggerTime)
                      : 'Kurulu Alarm Yok',
                  icon: Icons.timer_rounded,
                  accentColor: Colors.amberAccent,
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
              child: Row(
                children: [
                  Icon(
                    lastResult.success ? Icons.check_circle_outline : Icons.error_outline_rounded,
                    size: 16,
                    color: lastResult.success ? Colors.greenAccent : Colors.redAccent,
                  ),
                  const SizedBox(width: 8),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          lastResult.responseMessage,
                          style: TextStyle(
                            fontSize: 11,
                            fontWeight: FontWeight.w600,
                            color: lastResult.success ? Colors.white : Colors.redAccent,
                          ),
                        ),
                        Text(
                          'İşlem: ${lastResult.timestamp != null ? DateFormat('HH:mm:ss').format(lastResult.timestamp) : ''}',
                          style: const TextStyle(fontSize: 10, color: Colors.white38),
                        ),
                      ],
                    ),
                  ),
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
