import 'package:equatable/equatable.dart';

class PrivacySettingsModel extends Equatable {
  final bool privacyFirstMode;
  final bool encryptLocalStorage;
  final bool autoDeleteVoiceLogs;
  final bool requireConfirmationForSensitiveActions;
  final DateTime? lastDataWipeDate;
  final int localDataUsageBytes;

  const PrivacySettingsModel({
    this.privacyFirstMode = true,
    this.encryptLocalStorage = true,
    this.autoDeleteVoiceLogs = true,
    this.requireConfirmationForSensitiveActions = true,
    this.lastDataWipeDate,
    this.localDataUsageBytes = 0,
  });

  PrivacySettingsModel copyWith({
    bool? privacyFirstMode,
    bool? encryptLocalStorage,
    bool? autoDeleteVoiceLogs,
    bool? requireConfirmationForSensitiveActions,
    DateTime? lastDataWipeDate,
    int? localDataUsageBytes,
  }) {
    return PrivacySettingsModel(
      privacyFirstMode: privacyFirstMode ?? this.privacyFirstMode,
      encryptLocalStorage: encryptLocalStorage ?? this.encryptLocalStorage,
      autoDeleteVoiceLogs: autoDeleteVoiceLogs ?? this.autoDeleteVoiceLogs,
      requireConfirmationForSensitiveActions:
          requireConfirmationForSensitiveActions ?? this.requireConfirmationForSensitiveActions,
      lastDataWipeDate: lastDataWipeDate ?? this.lastDataWipeDate,
      localDataUsageBytes: localDataUsageBytes ?? this.localDataUsageBytes,
    );
  }

  @override
  List<Object?> get props => [
        privacyFirstMode,
        encryptLocalStorage,
        autoDeleteVoiceLogs,
        requireConfirmationForSensitiveActions,
        lastDataWipeDate,
        localDataUsageBytes,
      ];
}
