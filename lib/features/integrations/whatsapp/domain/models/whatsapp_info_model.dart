class WhatsAppInfoModel {
  final bool installed;
  final String version;
  final String packageName;
  final bool supportsShare;
  final bool supportsDeepLink;
  final DateTime? lastLaunch;
  final DateTime? lastShare;

  const WhatsAppInfoModel({
    this.installed = true,
    this.version = '2.24.12.78',
    this.packageName = 'com.whatsapp',
    this.supportsShare = true,
    this.supportsDeepLink = true,
    this.lastLaunch,
    this.lastShare,
  });

  WhatsAppInfoModel copyWith({
    bool? installed,
    String? version,
    String? packageName,
    bool? supportsShare,
    bool? supportsDeepLink,
    DateTime? lastLaunch,
    DateTime? lastShare,
  }) {
    return WhatsAppInfoModel(
      installed: installed ?? this.installed,
      version: version ?? this.version,
      packageName: packageName ?? this.packageName,
      supportsShare: supportsShare ?? this.supportsShare,
      supportsDeepLink: supportsDeepLink ?? this.supportsDeepLink,
      lastLaunch: lastLaunch ?? this.lastLaunch,
      lastShare: lastShare ?? this.lastShare,
    );
  }
}
