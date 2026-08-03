import '../../entities/command_entity.dart';
import '../../entities/command_intent.dart';
import 'base_command.dart';

class ControlDeviceCommand extends BaseCommand {
  ControlDeviceCommand()
      : super(
          CommandEntity(
            id: 'cmd_device',
            name: 'ControlDeviceCommand',
            description: 'Cihaz fener, pil, şarj, internet ve ayarlarını yönetme.',
            keywords: const ['fener', 'feneri', 'pil', 'şarj', 'bluetooth', 'wifi', 'wi-fi', 'bağlantı', 'bağlantımı', 'internet'],
            aliases: const [
              'feneri aç',
              'feneri kapat',
              'wi-fi ayarlarını aç',
              'bluetooth ayarlarını aç',
              'pil durumunu söyle',
              'şarj oluyor muyum',
              'güncel şarjım kaç',
              'internet bağlantımı kontrol et',
              'ses seviyesini göster',
            ],
            intent: CommandIntent.controlDevice,
            priority: 9,
          ),
        );

  @override
  double calculateMatchScore(String normalizedInput) {
    if (normalizedInput.contains('fener') ||
        normalizedInput.contains('pil') ||
        normalizedInput.contains('şarj') ||
        normalizedInput.contains('bluetooth') ||
        normalizedInput.contains('wifi') ||
        normalizedInput.contains('wi-fi') ||
        normalizedInput.contains('bağlantı') ||
        normalizedInput.contains('bağlantımı') ||
        normalizedInput.contains('internet')) {
      return 0.95;
    }
    return 0.0;
  }

  @override
  Map<String, dynamic> extractParameters(String normalizedInput) {
    return {'action': 'control_device'};
  }
}
