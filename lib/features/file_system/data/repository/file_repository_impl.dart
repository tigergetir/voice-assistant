import '../../domain/entities/file_category.dart';
import '../../domain/entities/jarvis_file_entity.dart';
import '../../domain/repository/file_repository.dart';
import '../../../../core/utils/logger/app_logger.dart';

class FileRepositoryImpl implements FileRepository {
  final List<JarvisFileEntity> _fileCache = [
    JarvisFileEntity(
      id: 'file_1',
      displayName: 'Rapor_2026.pdf',
      mimeType: 'application/pdf',
      size: 2450000,
      path: '/storage/emulated/0/Download/Rapor_2026.pdf',
      uri: 'content://media/external/file/101',
      lastModified: DateTime.now().subtract(const Duration(minutes: 10)),
      createdAt: DateTime.now().subtract(const Duration(days: 1)),
      category: FileCategory.pdf,
    ),
    JarvisFileEntity(
      id: 'file_2',
      displayName: 'Faturalar.pdf',
      mimeType: 'application/pdf',
      size: 1120000,
      path: '/storage/emulated/0/Download/Faturalar.pdf',
      uri: 'content://media/external/file/102',
      lastModified: DateTime.now().subtract(const Duration(hours: 3)),
      createdAt: DateTime.now().subtract(const Duration(days: 2)),
      category: FileCategory.pdf,
    ),
    JarvisFileEntity(
      id: 'file_3',
      displayName: 'Tatil_Fotografı.jpg',
      mimeType: 'image/jpeg',
      size: 3800000,
      path: '/storage/emulated/0/Pictures/Tatil_Fotografı.jpg',
      uri: 'content://media/external/images/media/501',
      lastModified: DateTime.now().subtract(const Duration(days: 1)),
      createdAt: DateTime.now().subtract(const Duration(days: 1)),
      category: FileCategory.images,
    ),
    JarvisFileEntity(
      id: 'file_4',
      displayName: 'Kamera_Ekran_Kaydi.mp4',
      mimeType: 'video/mp4',
      size: 45000000,
      path: '/storage/emulated/0/DCIM/Kamera_Ekran_Kaydi.mp4',
      uri: 'content://media/external/video/media/801',
      lastModified: DateTime.now().subtract(const Duration(hours: 12)),
      createdAt: DateTime.now().subtract(const Duration(hours: 12)),
      category: FileCategory.videos,
    ),
    JarvisFileEntity(
      id: 'file_5',
      displayName: 'Ses_Kaydı_1.mp3',
      mimeType: 'audio/mpeg',
      size: 5200000,
      path: '/storage/emulated/0/Music/Ses_Kaydı_1.mp3',
      uri: 'content://media/external/audio/media/301',
      lastModified: DateTime.now().subtract(const Duration(days: 3)),
      createdAt: DateTime.now().subtract(const Duration(days: 3)),
      category: FileCategory.audio,
    ),
    JarvisFileEntity(
      id: 'file_6',
      displayName: 'Son_Indirilen_Belge.pdf',
      mimeType: 'application/pdf',
      size: 1850000,
      path: '/storage/emulated/0/Download/Son_Indirilen_Belge.pdf',
      uri: 'content://media/external/file/103',
      lastModified: DateTime.now().subtract(const Duration(minutes: 2)),
      createdAt: DateTime.now().subtract(const Duration(minutes: 2)),
      category: FileCategory.downloads,
    ),
  ];

  JarvisFileEntity? _lastOpenedFile;

  @override
  Future<List<JarvisFileEntity>> getFilesByCategory(FileCategory category) async {
    if (category == FileCategory.all) return List.unmodifiable(_fileCache);
    if (category == FileCategory.downloads) {
      return _fileCache.where((f) => f.path?.contains('/Download/') == true || f.category == FileCategory.downloads).toList();
    }
    return _fileCache.where((f) => f.category == category).toList();
  }

  @override
  Future<List<JarvisFileEntity>> searchFiles(String query, {FileCategory category = FileCategory.all}) async {
    final lower = query.toLowerCase();
    final baseList = await getFilesByCategory(category);
    return baseList.where((f) => f.displayName.toLowerCase().contains(lower) || f.mimeType.toLowerCase().contains(lower)).toList();
  }

  @override
  Future<JarvisFileEntity?> getLatestFile(FileCategory category) async {
    final list = await getFilesByCategory(category);
    if (list.isEmpty) return null;

    final sorted = List<JarvisFileEntity>.from(list)
      ..sort((a, b) => b.lastModified.compareTo(a.lastModified));
    return sorted.first;
  }

  @override
  Future<void> saveFileCache(List<JarvisFileEntity> files) async {
    _fileCache.clear();
    _fileCache.addAll(files);
    AppLogger.info('File Repository cache updated with ${files.length} items.');
  }

  @override
  Future<void> setLastOpenedFile(JarvisFileEntity file) async {
    _lastOpenedFile = file;
    AppLogger.info('Last Opened File updated: "${file.displayName}" (${file.mimeType})');
  }

  @override
  Future<JarvisFileEntity?> getLastOpenedFile() async {
    return _lastOpenedFile ?? _fileCache.first;
  }
}
