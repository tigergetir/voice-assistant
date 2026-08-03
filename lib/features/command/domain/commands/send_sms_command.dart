import '../../entities/command_entity.dart';
import '../../entities/command_intent.dart';
import 'base_command.dart';

class SendSmsCommand extends BaseCommand {
  SendSmsCommand()
      : super(
          CommandEntity(
            id: 'cmd_sms',
            name: 'SendSmsCommand',
            description: 'SMS veya kısa mesaj gönderme.',
            keywords: const ['mesaj', 'sms', 'yaz'],
            aliases: const ['mesaj at', 'mesaj gonder', 'sms gonder'],
            intent: CommandIntent.sendSms,
            priority: 9,
          ),
        );

  @override
  double calculateMatchScore(String normalizedInput) {
    if (normalizedInput.contains('mesaj') || normalizedInput.contains('sms')) {
      return 0.94;
    }
    return 0.0;
  }

  @override
  Map<String, dynamic> extractParameters(String normalizedInput) {
    return {'action': 'send_sms'};
  }
}
