class WhatsAppResult {
  final bool success;
  final String actionName;
  final String message;
  final DateTime executedAt;
  final String? targetContact;
  final String? deepLinkUri;
  final String? error;

  WhatsAppResult({
    required this.success,
    required this.actionName,
    required this.message,
    DateTime? executedAt,
    this.targetContact,
    this.deepLinkUri,
    this.error,
  }) : executedAt = executedAt ?? DateTime.now();

  factory WhatsAppResult.failure({
    required String actionName,
    required String error,
  }) {
    return WhatsAppResult(
      success: false,
      actionName: actionName,
      message: 'İşlem başarısız: $error',
      error: error,
    );
  }
}
