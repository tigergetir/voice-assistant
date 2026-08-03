import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import '../../../../core/theme/tokens/app_spacing.dart';
import '../controllers/sms_state.dart';

class SMSDiagnosticsCard extends StatelessWidget {
  final SMSState state;

  const SMSDiagnosticsCard({
    super.key,
    required this.state,
  });

  @override
  Widget build(BuildContext context) {
    final dateFormat = DateFormat('HH:mm:ss');
    final lastResult = state.lastSmsResult;

    final statusColor = lastResult == null
        ? Colors.grey
        : (lastResult.success
            ? Colors.blueAccent
            : (lastResult.status.name.contains('cancel') ? Colors.amberAccent : Colors.redAccent));

    return Container(
      padding: AppSpacing.paddingMd,
      decoration: BoxDecoration(
        color: const Color(0xFF141419),
        borderRadius: BorderRadius.circular(16),
        border: Border.all(
          color: Colors.blue.withOpacity(0.3),
          width: 1,
        ),
        boxShadow: [
          BoxShadow(
            color: Colors.blue.withOpacity(0.05),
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
                  color: Colors.blue.withOpacity(0.2),
                  shape: BoxShape.circle,
                ),
                child: const Icon(
                  Icons.sms_rounded,
                  size: 16,
                  color: Colors.blueAccent,
                ),
              ),
              const SizedBox(width: 8),
              const Text(
                'SMS Motoru (SMS Engine)',
                style: TextStyle(
                  fontSize: 14,
                  fontWeight: FontWeight.bold,
                  color: Colors.white,
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),

          // Diagnostic Metrics Grid
          Row(
            children: [
              Expanded(
                child: _buildMetricTile(
                  title: 'Son SMS Girişimi',
                  value: state.lastQuery ?? (lastResult?.contactName ?? 'Yok'),
                  icon: Icons.mark_chat_read_rounded,
                  accentColor: Colors.blueAccent,
                ),
              ),
              const SizedBox(width: 8),
              Expanded(
                child: _buildMetricTile(
                  title: 'Alıcı',
                  value: lastResult?.contactName != null
                      ? '${lastResult!.contactName} (${lastResult.phoneNumber ?? ''})'
                      : 'Bilinmiyor',
                  icon: Icons.person_pin_circle_rounded,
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
                  title: 'Gönderim Durumu',
                  value: lastResult?.status.label ?? 'Boşta',
                  icon: Icons.info_outline_rounded,
                  accentColor: statusColor,
                ),
              ),
              const SizedBox(width: 8),
              Expanded(
                child: _buildMetricTile(
                  title: 'Mesaj İçeriği',
                  value: (lastResult?.messageBody?.isNotEmpty ?? false)
                      ? lastResult!.messageBody!
                      : 'İçerik yok',
                  icon: Icons.chat_bubble_outline_rounded,
                  accentColor: Colors.purpleAccent,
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
                    color: statusColor,
                  ),
                  const SizedBox(width: 8),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          lastResult.responseMessage ?? lastResult.status.label,
                          style: TextStyle(
                            fontSize: 11,
                            fontWeight: FontWeight.w600,
                            color: lastResult.success ? Colors.white : Colors.redAccent,
                          ),
                        ),
                        Text(
                          'Süre: ${lastResult.executionTime.inMilliseconds}ms • Zaman: ${dateFormat.format(lastResult.startedAt)}',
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
                    fontSize: 12,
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
