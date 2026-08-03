import '../../entities/command_entity.dart';
import '../../entities/command_intent.dart';
import 'base_command.dart';

class SetAlarmCommand extends BaseCommand {
  SetAlarmCommand()
      : super(
          CommandEntity(
            id: 'cmd_alarm',
            name: 'SetAlarmCommand',
            description: 'Alarm kurma, listeleme veya iptal etme.',
            keywords: const ['alarm', 'alarmlar', 'alarmları', 'alarmı'],
            aliases: const [
              'alarm kur',
              'alarm oluştur',
              'alarmı kur',
              'alarmları listele',
              'alarmı iptal et',
              'alarmı sil',
            ],
            intent: CommandIntent.setAlarm,
            priority: 9,
          ),
        );

  @override
  double calculateMatchScore(String normalizedInput) {
    if (normalizedInput.contains('alarm')) {
      return 0.95;
    }
    return 0.0;
  }

  @override
  Map<String, dynamic> extractParameters(String normalizedInput) {
    return {'action': 'set_alarm'};
  }
}
