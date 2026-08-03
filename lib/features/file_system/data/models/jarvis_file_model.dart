import '../../domain/entities/file_category.dart';
import '../../domain/entities/jarvis_file_entity.dart';

class JarvisFileModel {
  final String id;
  final String displayName;
  final String mimeType;
  final int size;
  final String? path;
  final String uri;
  final String lastModifiedIso;
  final String createdAtIso;
  final bool isDirectory;
  final String categoryName;

  const JarvisFileModel({
    required this.id,
    required this.displayName,
    required this.mimeType,
    required this.size,
    this.path,
    required this.uri,
    required this.lastModifiedIso,
    required this.createdAtIso,
    required this.isDirectory,
    required this.categoryName,
  });

  factory JarvisFileModel.fromEntity(JarvisFileEntity entity) {
    return JarvisFileModel(
      id: entity.id,
      displayName: entity.displayName,
      mimeType: entity.mimeType,
      size: entity.size,
      path: entity.path,
      uri: entity.uri,
      lastModifiedIso: entity.lastModified.toIso8601String(),
      createdAtIso: entity.createdAt.toIso8601String(),
      isDirectory: entity.isDirectory,
      categoryName: entity.category.name,
    );
  }

  JarvisFileEntity toEntity() {
    final cat = FileCategory.values.firstWhere(
      (c) => c.name == categoryName,
      orElse: () => FileCategory.all,
    );

    return JarvisFileEntity(
      id: id,
      displayName: displayName,
      mimeType: mimeType,
      size: size,
      path: path,
      uri: uri,
      lastModified: DateTime.tryParse(lastModifiedIso) ?? DateTime.now(),
      createdAt: DateTime.tryParse(createdAtIso) ?? DateTime.now(),
      isDirectory: isDirectory,
      category: cat,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'displayName': displayName,
      'mimeType': mimeType,
      'size': size,
      'path': path,
      'uri': uri,
      'lastModifiedIso': lastModifiedIso,
      'createdAtIso': createdAtIso,
      'isDirectory': isDirectory,
      'categoryName': categoryName,
    };
  }

  factory JarvisFileModel.fromJson(Map<String, dynamic> json) {
    return JarvisFileModel(
      id: json['id'] as String? ?? 'file_0',
      displayName: json['displayName'] as String? ?? 'Adsız Dosya',
      mimeType: json['mimeType'] as String? ?? '*/*',
      size: json['size'] as int? ?? 0,
      path: json['path'] as String?,
      uri: json['uri'] as String? ?? 'content://media/external/file/0',
      lastModifiedIso: json['lastModifiedIso'] as String? ?? DateTime.now().toIso8601String(),
      createdAtIso: json['createdAtIso'] as String? ?? DateTime.now().toIso8601String(),
      isDirectory: json['isDirectory'] as bool? ?? false,
      categoryName: json['categoryName'] as String? ?? 'all',
    );
  }
}
