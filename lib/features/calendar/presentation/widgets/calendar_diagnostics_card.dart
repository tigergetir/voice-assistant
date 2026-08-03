import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import '../../../../core/theme/tokens/app_spacing.dart';
import '../controllers/calendar_state.dart';

class CalendarDiagnosticsCard extends StatelessWidget {
  final CalendarState state;

  const CalendarDiagnosticsCard({
    super.key,
    required this.state,
  });

  @override
  Widget build(BuildContext context) {
    final dateFormat = DateFormat('dd.MM.yyyy HH:mm');
    final timeFormat = DateFormat('HH:mm');
    final latestEvent = state.latestEvent;
    final lastResult = state.lastResult;

    return Container(
      padding: AppSpacing.paddingMd,
      decoration: BoxDecoration(
        color: const Color(0xFF141419),
        borderRadius: BorderRadius.circular(16),
        border: Border.all(
          color: Colors.tealAccent.withOpacity(0.3),
          width: 1,
        ),
        boxShadow: [
          BoxShadow(
            color: Colors.tealAccent.withOpacity(0.05),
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
                  color: Colors.teal.withOpacity(0.2),
                  shape: BoxShape.circle,
                ),
                child: const Icon(
                  Icons.calendar_month_rounded,
                  size: 16,
                  color: Colors.tealAccent,
                ),
              ),
              const SizedBox(width: 8),
              const Text(
                'Takvim Motoru (Calendar Engine)',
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
                  title: 'Toplam Etkinlik',
                  value: '${state.totalCount} Etkinlik',
                  icon: Icons.event_note_rounded,
                  accentColor: Colors.tealAccent,
                ),
              ),
              const SizedBox(width: 8),
              Expanded(
                child: _buildMetricTile(
                  title: 'Bugünkü Etkinlik',
                  value: '${state.todayCount} Bugün',
                  icon: Icons.today_rounded,
                  accentColor: Colors.lightGreenAccent,
                ),
              ),
            ],
          ),

          const SizedBox(height: 8),

          Row(
            children: [
              Expanded(
                child: _buildMetricTile(
                  title: 'Yaklaşan Etkinlik',
                  value: '${state.upcomingCount} Yaklaşan',
                  icon: Icons.upcoming_rounded,
                  accentColor: Colors.cyanAccent,
                ),
              ),
              const SizedBox(width: 8),
              Expanded(
                child: _buildMetricTile(
                  title: 'Son Eklenen',
                  value: latestEvent != null
                      ? '${latestEvent.title} (${timeFormat.format(latestEvent.startTime)})'
                      : 'Etkinlik Yok',
                  icon: Icons.event_available_rounded,
                  accentColor: const Color(0xFF50E3C2),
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
                    color: lastResult.success ? Colors.tealAccent : Colors.redAccent,
                  ),
                  const SizedBox(width: 8),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          lastResult.message,
                          style: TextStyle(
                            fontSize: 11,
                            fontWeight: FontWeight.w600,
                            color: lastResult.success ? Colors.white : Colors.redAccent,
                          ),
                        ),
                        Text(
                          'Süre: ${lastResult.executionTime.inMilliseconds}ms • Durum: ${lastResult.status}',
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

extension ColorsExt on Colors {
  static const Color emeraldAccentColor = Color(0xFF50E3C2);
}
