import 'package:flutter/material.dart';
import '../../../../core/theme/tokens/app_spacing.dart';
import '../controllers/device_control_state.dart';

class DeviceControlDiagnosticsCard extends StatelessWidget {
  final DeviceControlState state;

  const DeviceControlDiagnosticsCard({
    super.key,
    required this.state,
  });

  @override
  Widget build(BuildContext context) {
    final deviceState = state.deviceState;
    final lastResult = state.lastResult;
    final isCharging = deviceState?.isCharging ?? false;
    final flashlightOn = deviceState?.flashlightEnabled ?? false;

    return Container(
      padding: AppSpacing.paddingMd,
      decoration: BoxDecoration(
        color: const Color(0xFF141419),
        borderRadius: BorderRadius.circular(16),
        border: Border.all(
          color: Colors.orangeAccent.withOpacity(0.3),
          width: 1,
        ),
        boxShadow: [
          BoxShadow(
            color: Colors.orangeAccent.withOpacity(0.05),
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
                  color: Colors.orange.withOpacity(0.2),
                  shape: BoxShape.circle,
                ),
                child: const Icon(
                  Icons.developer_board_rounded,
                  size: 16,
                  color: Colors.orangeAccent,
                ),
              ),
              const SizedBox(width: 8),
              const Text(
                'Cihaz Kontrol Motoru (Device Control)',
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
                  color: isCharging ? Colors.green.withOpacity(0.2) : Colors.orange.withOpacity(0.2),
                  borderRadius: BorderRadius.circular(8),
                  border: Border.all(
                    color: isCharging ? Colors.greenAccent : Colors.orangeAccent,
                    width: 1,
                  ),
                ),
                child: Text(
                  isCharging ? 'Şarj Ediliyor' : 'Pil: %${deviceState?.batteryLevel ?? 85}',
                  style: TextStyle(
                    fontSize: 10,
                    fontWeight: FontWeight.bold,
                    color: isCharging ? Colors.greenAccent : Colors.orangeAccent,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),

          // Metrics Grid Row 1
          Row(
            children: [
              Expanded(
                child: _buildMetricTile(
                  title: 'Pil / Şarj',
                  value: '%${deviceState?.batteryLevel ?? 85} (${isCharging ? "Şarjda" : "Pilde"})',
                  icon: isCharging ? Icons.battery_charging_full_rounded : Icons.battery_full_rounded,
                  accentColor: isCharging ? Colors.greenAccent : Colors.amberAccent,
                ),
              ),
              const SizedBox(width: 8),
              Expanded(
                child: _buildMetricTile(
                  title: 'Ağ Bağlantısı',
                  value: deviceState?.networkType ?? 'Wi-Fi',
                  icon: Icons.wifi_rounded,
                  accentColor: Colors.cyanAccent,
                ),
              ),
            ],
          ),

          const SizedBox(height: 8),

          // Metrics Grid Row 2
          Row(
            children: [
              Expanded(
                child: _buildMetricTile(
                  title: 'Wi-Fi / BT Status',
                  value: 'Wi-Fi: ${(deviceState?.wifiEnabled ?? true) ? "Açık" : "Kapalı"} • BT: ${(deviceState?.bluetoothEnabled ?? true) ? "Açık" : "Kapalı"}',
                  icon: Icons.bluetooth_audio_rounded,
                  accentColor: Colors.blueAccent,
                ),
              ),
              const SizedBox(width: 8),
              Expanded(
                child: _buildMetricTile(
                  title: 'El Feneri',
                  value: flashlightOn ? 'Açık' : 'Kapalı',
                  icon: flashlightOn ? Icons.flashlight_on_rounded : Icons.flashlight_off_rounded,
                  accentColor: flashlightOn ? Colors.yellowAccent : Colors.white54,
                ),
              ),
            ],
          ),

          const SizedBox(height: 8),

          // Metrics Grid Row 3
          Row(
            children: [
              Expanded(
                child: _buildMetricTile(
                  title: 'Ses Düzeyleri',
                  value: 'Medya: %${deviceState?.mediaVolume ?? 50} • Zil: %${deviceState?.ringerVolume ?? 70} • Bildirim: %${deviceState?.notificationVolume ?? 70}',
                  icon: Icons.volume_up_rounded,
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
                    color: lastResult.success ? Colors.orangeAccent : Colors.redAccent,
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
