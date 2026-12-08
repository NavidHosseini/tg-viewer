import '../../../data/models/app_settings.dart';

class SettingsState {
  const SettingsState({
    this.settings = AppSettings.defaults,
    this.storage = StorageInfo.empty,
    this.isLoading = true,
  });

  final AppSettings settings;
  final StorageInfo storage;
  final bool isLoading;

  SettingsState copyWith({
    AppSettings? settings,
    StorageInfo? storage,
    bool? isLoading,
  }) {
    return SettingsState(
      settings: settings ?? this.settings,
      storage: storage ?? this.storage,
      isLoading: isLoading ?? this.isLoading,
    );
  }
}
