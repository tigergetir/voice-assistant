import '../../entities/command_entity.dart';
import '../../entities/command_intent.dart';
import 'base_command.dart';

class ReadNotificationCommand extends BaseCommand {
  ReadNotificationCommand()
      : super(
          CommandEntity(
            id: 'cmd_notification',
            name: 'ReadNotificationCommand',
            description: 'Sistem bildirimlerini okuma veya göster.',
            keywords: const ['bildirim', 'bildirimler', 'bildirimi'],
            aliases: const [
              'bildirimleri oku',
              'bildirimleri göster',
              'son bildirimi oku',
              'okunmamış bildirimleri oku',
              'whatsapp bildirimlerini göster',
              'telegram bildirimlerini oku',
              'instagram bildirimlerini göster',
            ],
            intent: CommandIntent.readNotification,
            priority: 9,
          ),
        );

  @override
  double calculateMatchScore(String normalizedInput) {
    if (normalizedInput.contains('bildirim')) {
      return 0.95;
    }
    return 0.0;
  }

  @override
  Map<String, dynamic> extractParameters(String normalizedInput) {
    return {'action': 'read_notification'};
  }
}
