import '../../../../core/utils/logger/app_logger.dart';
import '../../../../features/permission/models/jarvis_permission.dart';
import '../../../../features/permission/models/jarvis_permission_status.dart';
import '../../../../features/permission/services/permission_engine.dart';
import '../entities/file_category.dart';
import '../entities/file_query_payload.dart';
import '../entities/file_result.dart';
import '../entities/jarvis_file_entity.dart';
import '../parser/file_parser.dart';
import '../platform/file_platform_service.dart';
import '../repository/file_repository.dart';

class FileEngineService {
  final FileRepository repository;
  final FilePlatformService platformService;
  final PermissionEngine permissionEngine;

  FileEngineService({
    required this.repository,
    required this.platformService,
    required this.permissionEngine,
  });

  Future<void> init() async {
    AppLogger.info('FileEngineService initialized.');
  }

  /// Processes file management commands
  Future<FileResult> processFileCommand(String commandText) async {
    final stopwatch = Stopwatch()..start();

    // Check Storage permission
    final permissionStatus = await permissionEngine.checkPermission(JarvisPermission.storage);
    if (permissionStatus != JarvisPermissionStatus.granted) {
      stopwatch.stop();
      return FileResult.failure(
        responseMessage: 'Dosyalarınıza erişebilmek için depolama izni gereklidir.',
        errorMessage: 'Depolama izni reddedildi.',
        executionTime: stopwatch.elapsed,
        status: 'PERMISSION_DENIED',
      );
    }

    final payload = FileParser.parse(commandText);

    switch (payload.actionType) {
      case FileActionType.openFolder:
        return await openFolder(payload.category, payload.targetPath, stopwatch);
      case FileActionType.listCategory:
        return await listCategory(payload.category, stopwatch);
      case FileActionType.openLatest:
        return await openLatestFile(payload.category, stopwatch);
      case FileActionType.searchFiles:
        return await searchFiles(payload.searchTerm ?? '', payload.category, stopwatch);
      case FileActionType.unknown:
      default:
        stopwatch.stop();
        return FileResult.failure(
          responseMessage: 'Dosya komutu anlaşılamadı. Lütfen "İndirilenleri aç" veya "PDF dosyalarını göster" şeklinde belirtin.',
          errorMessage: 'Tanımlanamayan dosya komutu.',
          executionTime: stopwatch.elapsed,
        );
    }
  }

  Future<FileResult> openFolder(FileCategory category, String? targetPath, Stopwatch stopwatch) async {
    final path = targetPath ?? '/storage/emulated/0/Download';
    final success = await platformService.openFolderIntent(path);
    stopwatch.stop();

    if (!success) {
      return FileResult.failure(
        responseMessage: '${category.label} klasörü açılırken hata oluştu.',
        errorMessage: 'Klasör açılamadı.',
        executionTime: stopwatch.elapsed,
        status: 'APP_NOT_FOUND',
      );
    }

    final files = await repository.getFilesByCategory(category);
    if (files.isNotEmpty) {
      await repository.setLastOpenedFile(files.first);
    }

    return FileResult.successful(
      responseMessage: '${category.label} klasörü açılıyor.',
      executionTime: stopwatch.elapsed,
      foundFiles: files,
    );
  }

  Future<FileResult> listCategory(FileCategory category, Stopwatch stopwatch) async {
    final files = await repository.getFilesByCategory(category);
    stopwatch.stop();

    if (files.isEmpty) {
      return FileResult.successful(
        responseMessage: '${category.label} kategorisinde hiç dosya bulunamadı.',
        executionTime: stopwatch.elapsed,
        foundFiles: const [],
      );
    }

    final names = files.take(3).map((f) => f.displayName).join(', ');
    final response = '${files.length} adet ${category.label} bulundu: $names${files.length > 3 ? '...' : ''}';

    return FileResult.successful(
      responseMessage: response,
      executionTime: stopwatch.elapsed,
      foundFiles: files,
    );
  }

  Future<FileResult> openLatestFile(FileCategory category, Stopwatch stopwatch) async {
    final latest = await repository.getLatestFile(category);
    if (latest == null) {
      stopwatch.stop();
      return FileResult.failure(
        responseMessage: 'Açılacak son indirilen dosya bulunamadı.',
        errorMessage: 'Dosya bulunamadı.',
        executionTime: stopwatch.elapsed,
        status: 'FILE_NOT_FOUND',
      );
    }

    final success = await platformService.openFileIntent(latest.uri, latest.mimeType);
    stopwatch.stop();

    if (!success) {
      return FileResult.failure(
        responseMessage: '${latest.displayName} dosyasını açacak uygun uygulama bulunamadı.',
        errorMessage: 'Desteklenmeyen dosya veya uygulama yok.',
        executionTime: stopwatch.elapsed,
        status: 'UNSUPPORTED_MIME',
      );
    }

    await repository.setLastOpenedFile(latest);

    return FileResult.successful(
      responseMessage: 'Son indirilen dosya açılıyor: "${latest.displayName}"',
      executionTime: stopwatch.elapsed,
      foundFiles: [latest],
    );
  }

  Future<FileResult> searchFiles(String query, FileCategory category, Stopwatch stopwatch) async {
    final files = await repository.searchFiles(query, category: category);
    stopwatch.stop();

    if (files.isEmpty) {
      return FileResult.successful(
        responseMessage: '"$query" araması için dosya bulunamadı.',
        executionTime: stopwatch.elapsed,
        foundFiles: const [],
      );
    }

    return FileResult.successful(
      responseMessage: '"$query" araması sonucu ${files.length} dosya bulundu.',
      executionTime: stopwatch.elapsed,
      foundFiles: files,
    );
  }

  Future<JarvisFileEntity?> getLastOpenedFile() async {
    return await repository.getLastOpenedFile();
  }

  Future<void> dispose() async {}
}
