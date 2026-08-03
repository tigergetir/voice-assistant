class TelegramInfoModel {
  final bool installed;
  final String version;
  final String packageName;
  final bool supportsShare;
  final bool supportsDeepLink;
  final DateTime? lastLaunch;
  final DateTime? lastShare;

  const TelegramInfoModel({
    this.installed = true,
    this.version = '10.9.1',
    this.packageName = 'org.telegram.messenger',
    this.supportsShare = true,
    this.supportsDeepLink = true,
    this.lastLaunch,
    this.lastShare,
  });

  TelegramInfoModel copyWith({
    bool? installed,
    String? version,
    String? packageName,
    bool? supportsShare,
    bool? supportsDeepLink,
    DateTime? lastLaunch,
    DateTime? lastShare,
  }) {
    return TelegramInfoModel(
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
