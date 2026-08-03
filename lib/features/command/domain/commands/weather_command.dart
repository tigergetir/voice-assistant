import '../../entities/command_entity.dart';
import '../../entities/command_intent.dart';
import 'base_command.dart';

class WeatherCommand extends BaseCommand {
  WeatherCommand()
      : super(
          CommandEntity(
            id: 'cmd_weather',
            name: 'WeatherCommand',
            description: 'Hava durumu sorgulama.',
            keywords: const ['hava', 'havadurumu'],
            aliases: const ['hava nasil', 'hava durumu nedir', 'hava kac derece'],
            intent: CommandIntent.getWeather,
            priority: 8,
          ),
        );

  @override
  double calculateMatchScore(String normalizedInput) {
    if (normalizedInput.contains('hava')) {
      return 0.95;
    }
    return 0.0;
  }

  @override
  Map<String, dynamic> extractParameters(String normalizedInput) {
    return {'query': 'weather'};
  }
}
