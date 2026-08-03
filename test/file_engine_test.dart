import 'package:flutter_test/flutter_test.dart';
import 'package:jarvis/features/file_system/data/repository/file_repository_impl.dart';
import 'package:jarvis/features/file_system/domain/entities/file_category.dart';
import 'package:jarvis/features/file_system/domain/entities/file_query_payload.dart';
import 'package:jarvis/features/file_system/domain/parser/file_parser.dart';
import 'package:jarvis/features/file_system/domain/platform/file_platform_service.dart';
import 'package:jarvis/features/file_system/domain/services/file_engine_service.dart';
import 'package:jarvis/features/permission/handlers/base_permission_handler.dart';
import 'package:jarvis/features/permission/models/jarvis_permission.dart';
import 'package:jarvis/features/permission/models/jarvis_permission_status.dart';
import 'package:jarvis/features/permission/repository/permission_repository.dart';
import 'package:jarvis/features/permission/services/permission_engine.dart';

class TestFilePermissionHandler extends BasePermissionHandler {
  JarvisPermissionStatus mockStatus;

  TestFilePermissionHandler([this.mockStatus = JarvisPermissionStatus.granted]);

  @override
  JarvisPermission get permission => JarvisPermission.storage;

  @override
  Future<JarvisPermissionStatus> checkStatus() async => mockStatus;

  @override
  Future<JarvisPermissionStatus> requestPermission() async => mockStatus;
}

class TestFilePlatformService extends FilePlatformServiceImpl {
  final List<String> openedFileUris = [];
  final List<String> openedFolderPaths = [];

  @override
  Future<bool> openFileIntent(String uri, String mimeType) async {
    openedFileUris.add(uri);
    return true;
  }

  @override
  Future<bool> openFolderIntent(String folderPath) async {
    openedFolderPaths.add(folderPath);
    return true;
  }
}

void main() {
  late FileRepositoryImpl repository;
  late TestFilePlatformService platformService;
  late PermissionRepository permissionRepository;
  late PermissionEngine permissionEngine;
  late FileEngineService service;

  setUp(() async {
    TestWidgetsFlutterBinding.ensureInitialized();
    repository = FileRepositoryImpl();
    platformService = TestFilePlatformService();

    permissionRepository = PermissionRepository();
    permissionEngine = PermissionEngine(repository: permissionRepository);
    permissionEngine.registerHandler(TestFilePermissionHandler(JarvisPermissionStatus.granted));
    permissionRepository.updateStatus(JarvisPermission.storage, JarvisPermissionStatus.granted);
    await permissionEngine.initialize();

    service = FileEngineService(
      repository: repository,
      platformService: platformService,
      permissionEngine: permissionEngine,
    );
    await service.init();
  });

  group('Sprint 20 - File System Engine Unit Tests', () {
    test('1. FileParser extracts categories and action intents correctly', () {
      final p1 = FileParser.parse("İndirilenleri aç.");
      expect(p1.actionType, equals(FileActionType.openFolder));
      expect(p1.category, equals(FileCategory.downloads));

      final p2 = FileParser.parse("PDF dosyalarını göster.");
      expect(p2.actionType, equals(FileActionType.listCategory));
      expect(p2.category, equals(FileCategory.pdf));

      final p3 = FileParser.parse("Son indirilen dosyayı aç.");
      expect(p3.actionType, equals(FileActionType.openLatest));
      expect(p3.category, equals(FileCategory.downloads));

      final p4 = FileParser.parse("Fotoğrafları göster.");
      expect(p4.actionType, equals(FileActionType.listCategory));
      expect(p4.category, equals(FileCategory.images));

      final p5 = FileParser.parse("Videoları listele.");
      expect(p5.actionType, equals(FileActionType.listCategory));
      expect(p5.category, equals(FileCategory.videos));

      final p6 = FileParser.parse("Müzikleri göster.");
      expect(p6.actionType, equals(FileActionType.listCategory));
      expect(p6.category, equals(FileCategory.audio));
    });

    test('2. PDF file search ("PDF dosyalarını göster.")', () async {
      final result = await service.processFileCommand("PDF dosyalarını göster.");

      expect(result.success, isTrue);
      expect(result.foundFiles.length, greaterThanOrEqualTo(2));
      expect(result.responseMessage, contains('PDF'));
    });

    test('3. Image listing ("Fotoğrafları göster.")', () async {
      final result = await service.processFileCommand("Fotoğrafları göster.");

      expect(result.success, isTrue);
      expect(result.foundFiles.isNotEmpty, isTrue);
      expect(result.foundFiles.first.category, equals(FileCategory.images));
    });

    test('4. Downloads folder open ("İndirilenleri aç.")', () async {
      final result = await service.processFileCommand("İndirilenleri aç.");

      expect(result.success, isTrue);
      expect(platformService.openedFolderPaths, contains('/storage/emulated/0/Download'));
      expect(result.responseMessage, contains('açılıyor'));
    });

    test('5. Open latest downloaded file ("Son indirilen dosyayı aç.")', () async {
      final result = await service.processFileCommand("Son indirilen dosyayı aç.");

      expect(result.success, isTrue);
      expect(result.foundFiles.length, equals(1));
      expect(result.responseMessage, contains('Son_Indirilen_Belge.pdf'));
      expect(platformService.openedFileUris, contains('content://media/external/file/103'));
    });

    test('6. Empty folder scenario handling', () async {
      await repository.saveFileCache([]); // Clear all files
      final result = await service.processFileCommand("PDF dosyalarını göster.");

      expect(result.success, isTrue);
      expect(result.foundFiles, isEmpty);
      expect(result.responseMessage, contains('hiç dosya bulunamadı'));
    });

    test('7. Permission denied simulation', () async {
      permissionRepository.updateStatus(JarvisPermission.storage, JarvisPermissionStatus.denied);
      permissionEngine.registerHandler(TestFilePermissionHandler(JarvisPermissionStatus.denied));

      final result = await service.processFileCommand("PDF dosyalarını göster.");

      expect(result.success, isFalse);
      expect(result.status, equals('PERMISSION_DENIED'));
      expect(result.responseMessage, contains('depolama izni gereklidir'));

      // Reset back to granted
      permissionRepository.updateStatus(JarvisPermission.storage, JarvisPermissionStatus.granted);
      permissionEngine.registerHandler(TestFilePermissionHandler(JarvisPermissionStatus.granted));
    });

    test('8. File not found for openLatest on empty list', () async {
      await repository.saveFileCache([]);
      final result = await service.processFileCommand("Son indirilen dosyayı aç.");

      expect(result.success, isFalse);
      expect(result.status, equals('FILE_NOT_FOUND'));
      expect(result.responseMessage, contains('bulunamadı'));
    });
  });
}
