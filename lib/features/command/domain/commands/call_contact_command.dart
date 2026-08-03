import '../../entities/command_entity.dart';
import '../../entities/command_intent.dart';
import 'base_command.dart';

class CallContactCommand extends BaseCommand {
  CallContactCommand()
      : super(
          CommandEntity(
            id: 'cmd_call',
            name: 'CallContactCommand',
            description: 'Kişi arama komutu.',
            keywords: const ['ara', 'arasana', 'telefon et'],
            aliases: const ['ahmeti ara', 'babami ara', 'telefonla ara'],
            intent: CommandIntent.callContact,
            priority: 9,
          ),
        );

  @override
  double calculateMatchScore(String normalizedInput) {
    if (normalizedInput.contains('spotify') ||
        normalizedInput.contains('youtube') ||
        normalizedInput.contains('google') ||
        normalizedInput.contains('browser') ||
        normalizedInput.contains('opera') ||
        normalizedInput.contains('chrome') ||
        normalizedInput.contains('uygulama') ||
        normalizedInput.contains('harita')) {
      return 0.0;
    }

    final hasCallKeyword = normalizedInput.contains('ara') ||
        normalizedInput.contains('arasana') ||
        normalizedInput.contains('telefon et') ||
        normalizedInput.contains('arama yap');

    if (hasCallKeyword) {
      return 0.95;
    }
    return 0.0;
  }

  @override
  Map<String, dynamic> extractParameters(String normalizedInput) {
    String contactName = normalizedInput
        .replaceAll('telefonla ara', '')
        .replaceAll('telefon et', '')
        .replaceAll('arama yap', '')
        .replaceAll('arasana', '')
        .replaceAll('ara', '')
        .trim();
    return {'contact': contactName.isNotEmpty ? contactName : 'Unknown'};
  }
}
