class MediaResult {
  final bool success;
  final String actionName;
  final String message;
  final DateTime executedAt;
  final String? activeApp;
  final String? playbackState;
  final String? deepLinkUri;
  final String? error;

  MediaResult({
    required this.success,
    required this.actionName,
    required this.message,
    DateTime? executedAt,
    this.activeApp,
    this.playbackState,
    this.deepLinkUri,
    this.error,
  }) : executedAt = executedAt ?? DateTime.now();

  factory MediaResult.failure({
    required String actionName,
    required String error,
  }) {
    return MediaResult(
      success: false,
      actionName: actionName,
      message: 'İşlem başarısız: $error',
      error: error,
    );
  }
}
