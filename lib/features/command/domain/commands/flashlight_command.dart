import '../../entities/command_entity.dart';
import '../../entities/command_intent.dart';
import 'base_command.dart';

class FlashlightCommand extends BaseCommand {
  FlashlightCommand()
      : super(
          CommandEntity(
            id: 'cmd_flashlight',
            name: 'FlashlightCommand',
            description: 'El feneri ve ışık kontrolü.',
            keywords: const ['fener', 'feneri', 'isik', 'isigi'],
            aliases: const ['feneri ac', 'feneri kapat', 'isigi yak', 'isigi sondur'],
            intent: CommandIntent.flashlightOn,
            priority: 10,
          ),
        );

  @override
  double calculateMatchScore(String normalizedInput) {
    if (normalizedInput.contains('fener') || normalizedInput.contains('isik')) {
      return 0.98;
    }
    return 0.0;
  }

  @override
  Map<String, dynamic> extractParameters(String normalizedInput) {
    bool turnOn = !normalizedInput.contains('kapat') && !normalizedInput.contains('sondur');
    return {
      'state': turnOn ? 'ON' : 'OFF',
      'intent': turnOn ? CommandIntent.flashlightOn.code : CommandIntent.flashlightOff.code,
    };
  }
}
