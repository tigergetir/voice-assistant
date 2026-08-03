class MediaAppModel {
  final String applicationName;
  final String packageName;
  final bool installed;
  final bool supportsMediaSession;
  final bool supportsDeepLink;
  final bool supportsShare;
  final bool isDefaultPlayer;
  final DateTime? lastOpened;

  const MediaAppModel({
    required this.applicationName,
    required this.packageName,
    this.installed = true,
    this.supportsMediaSession = true,
    this.supportsDeepLink = true,
    this.supportsShare = true,
    this.isDefaultPlayer = false,
    this.lastOpened,
  });

  MediaAppModel copyWith({
    String? applicationName,
    String? packageName,
    bool? installed,
    bool? supportsMediaSession,
    bool? supportsDeepLink,
    bool? supportsShare,
    bool? isDefaultPlayer,
    DateTime? lastOpened,
  }) {
    return MediaAppModel(
      applicationName: applicationName ?? this.applicationName,
      packageName: packageName ?? this.packageName,
      installed: installed ?? this.installed,
      supportsMediaSession: supportsMediaSession ?? this.supportsMediaSession,
      supportsDeepLink: supportsDeepLink ?? this.supportsDeepLink,
      supportsShare: supportsShare ?? this.supportsShare,
      isDefaultPlayer: isDefaultPlayer ?? this.isDefaultPlayer,
      lastOpened: lastOpened ?? this.lastOpened,
    );
  }
}
