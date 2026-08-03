class TelegramResult {
  final bool success;
  final String actionName;
  final String message;
  final DateTime executedAt;
  final String? targetChannelOrContact;
  final String? deepLinkUri;
  final String? error;

  TelegramResult({
    required this.success,
    required this.actionName,
    required this.message,
    DateTime? executedAt,
    this.targetChannelOrContact,
    this.deepLinkUri,
    this.error,
  }) : executedAt = executedAt ?? DateTime.now();

  factory TelegramResult.failure({
    required String actionName,
    required String error,
  }) {
    return TelegramResult(
      success: false,
      actionName: actionName,
      message: 'İşlem başarısız: $error',
      error: error,
    );
  }
}
