import 'package:equatable/equatable.dart';
import '../../domain/entities/media_result.dart';
import '../../domain/entities/media_state_entity.dart';

class MediaState extends Equatable {
  final MediaStateEntity? mediaState;
  final MediaResult? lastResult;
  final bool isLoading;
  final String? lastQuery;

  const MediaState({
    this.mediaState,
    this.lastResult,
    this.isLoading = false,
    this.lastQuery,
  });

  MediaState copyWith({
    MediaStateEntity? mediaState,
    MediaResult? lastResult,
    bool? isLoading,
    String? lastQuery,
  }) {
    return MediaState(
      mediaState: mediaState ?? this.mediaState,
      lastResult: lastResult ?? this.lastResult,
      isLoading: isLoading ?? this.isLoading,
      lastQuery: lastQuery ?? this.lastQuery,
    );
  }

  @override
  List<Object?> get props => [
        mediaState,
        lastResult,
        isLoading,
        lastQuery,
      ];
}
