import '../../entities/command_entity.dart';
import '../../entities/command_intent.dart';
import 'base_command.dart';

class ManageFilesCommand extends BaseCommand {
  ManageFilesCommand()
      : super(
          CommandEntity(
            id: 'cmd_files',
            name: 'ManageFilesCommand',
            description: 'Dosyaları ve klasörleri listeleme, arama ve açma.',
            keywords: const ['indirilenler', 'indirilenleri', 'pdf', 'doküman', 'fotoğraf', 'resim', 'video', 'müzik', 'dosya', 'dosyayı', 'klasör'],
            aliases: const [
              'indirilenleri aç',
              'pdf dosyalarını göster',
              'son indirilen dosyayı aç',
              'fotoğrafları göster',
              'videoları listele',
              'müzikleri göster',
            ],
            intent: CommandIntent.manageFiles,
            priority: 9,
          ),
        );

  @override
  double calculateMatchScore(String normalizedInput) {
    if (normalizedInput.contains('indirilen') ||
        normalizedInput.contains('pdf') ||
        normalizedInput.contains('fotoğraf') ||
        normalizedInput.contains('resim') ||
        normalizedInput.contains('video') ||
        normalizedInput.contains('müzik') ||
        normalizedInput.contains('dosya') ||
        normalizedInput.contains('klasör')) {
      return 0.95;
    }
    return 0.0;
  }

  @override
  Map<String, dynamic> extractParameters(String normalizedInput) {
    return {'action': 'manage_files'};
  }
}
