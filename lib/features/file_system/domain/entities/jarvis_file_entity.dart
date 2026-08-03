import 'package:equatable/equatable.dart';
import 'file_category.dart';

class JarvisFileEntity extends Equatable {
  final String id;
  final String displayName;
  final String mimeType;
  final int size; // bytes
  final String? path;
  final String uri;
  final DateTime lastModified;
  final DateTime createdAt;
  final bool isDirectory;
  final FileCategory category;

  const JarvisFileEntity({
    required this.id,
    required this.displayName,
    required this.mimeType,
    required this.size,
    this.path,
    required this.uri,
    required this.lastModified,
    required this.createdAt,
    this.isDirectory = false,
    this.category = FileCategory.all,
  });

  JarvisFileEntity copyWith({
    String? id,
    String? displayName,
    String? mimeType,
    int? size,
    String? path,
    String? uri,
    DateTime? lastModified,
    DateTime? createdAt,
    bool? isDirectory,
    FileCategory? category,
  }) {
    return JarvisFileEntity(
      id: id ?? this.id,
      displayName: displayName ?? this.displayName,
      mimeType: mimeType ?? this.mimeType,
      size: size ?? this.size,
      path: path ?? this.path,
      uri: uri ?? this.uri,
      lastModified: lastModified ?? this.lastModified,
      createdAt: createdAt ?? this.createdAt,
      isDirectory: isDirectory ?? this.isDirectory,
      category: category ?? this.category,
    );
  }

  @override
  List<Object?> get props => [
        id,
        displayName,
        mimeType,
        size,
        path,
        uri,
        lastModified,
        createdAt,
        isDirectory,
        category,
      ];
}
