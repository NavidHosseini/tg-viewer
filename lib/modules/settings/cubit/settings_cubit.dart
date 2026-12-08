import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../data/models/app_settings.dart';
import '../../../data/repositories/channel_content_repository.dart';
import '../../../data/repositories/settings_repository.dart';
import 'settings_state.dart';

class SettingsCubit extends Cubit<SettingsState> {
  SettingsCubit({
    required SettingsRepository settings,
    required ChannelContentRepository content,
  }) : _settings = settings,
       _content = content,
       super(const SettingsState());

  final SettingsRepository _settings;
  final ChannelContentRepository _content;

  Future<void> load() async {
    final current = await _settings.current();
    final storage = await _content.storageInfo();
    _emit(
      state.copyWith(settings: current, storage: storage, isLoading: false),
    );
  }

  Future<void> setTheme(ThemePreference theme) =>
      _update(state.settings.copyWith(theme: theme));

  Future<void> setLanguage(AppLanguage language) =>
      _update(state.settings.copyWith(language: language));

  Future<void> setFetchStrategy(FetchStrategy strategy) =>
      _update(state.settings.copyWith(fetchStrategy: strategy));

  Future<void> setRefreshInterval(int minutes) =>
      _update(state.settings.copyWith(refreshIntervalMinutes: minutes));

  Future<void> setCalendar(CalendarPreference calendar) =>
      _update(state.settings.copyWith(calendar: calendar));

  Future<void> clearCache() async {
    await _content.clearCache();
    await load();
  }

  ThemeMode get themeMode {
    return switch (state.settings.theme) {
      ThemePreference.light => ThemeMode.light,
      ThemePreference.dark => ThemeMode.dark,
      ThemePreference.system => ThemeMode.system,
    };
  }

  Future<void> _update(AppSettings settings) async {
    await _settings.save(settings);
    _emit(state.copyWith(settings: settings));
  }

  void _emit(SettingsState next) {
    if (!isClosed) emit(next);
  }
}
