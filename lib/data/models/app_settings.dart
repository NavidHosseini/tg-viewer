enum ThemePreference { system, light, dark }

enum AppLanguage { en, fa }

enum FetchStrategy { auto, direct, translate }

enum CalendarPreference { automatic, jalali, gregorian }

class AppSettings {
  const AppSettings({
    required this.theme,
    required this.language,
    required this.fetchStrategy,
    required this.refreshIntervalMinutes,
    required this.calendar,
  });

  static const AppSettings defaults = AppSettings(
    theme: ThemePreference.system,
    language: AppLanguage.en,
    fetchStrategy: FetchStrategy.auto,
    refreshIntervalMinutes: 30,
    calendar: CalendarPreference.automatic,
  );

  final ThemePreference theme;
  final AppLanguage language;
  final FetchStrategy fetchStrategy;
  final int refreshIntervalMinutes;
  final CalendarPreference calendar;

  String get languageCode => language == AppLanguage.fa ? 'fa' : 'en';

  AppSettings copyWith({
    ThemePreference? theme,
    AppLanguage? language,
    FetchStrategy? fetchStrategy,
    int? refreshIntervalMinutes,
    CalendarPreference? calendar,
  }) {
    return AppSettings(
      theme: theme ?? this.theme,
      language: language ?? this.language,
      fetchStrategy: fetchStrategy ?? this.fetchStrategy,
      refreshIntervalMinutes:
          refreshIntervalMinutes ?? this.refreshIntervalMinutes,
      calendar: calendar ?? this.calendar,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'theme': theme.name,
      'language': language.name,
      'fetchStrategy': fetchStrategy.name,
      'refreshIntervalMinutes': refreshIntervalMinutes,
      'calendar': calendar.name,
    };
  }

  factory AppSettings.fromJson(Map<String, dynamic> json) {
    return AppSettings(
      theme: _enumByName(ThemePreference.values, json['theme'] as String?),
      language: _enumByName(AppLanguage.values, json['language'] as String?),
      fetchStrategy: _enumByName(
        FetchStrategy.values,
        json['fetchStrategy'] as String?,
      ),
      refreshIntervalMinutes:
          (json['refreshIntervalMinutes'] as num?)?.toInt() ?? 30,
      calendar: _enumByName(
        CalendarPreference.values,
        json['calendar'] as String?,
      ),
    );
  }
}

T _enumByName<T extends Enum>(List<T> values, String? name) {
  for (final value in values) {
    if (value.name == name) return value;
  }
  return values.first;
}

class StorageInfo {
  const StorageInfo({
    required this.channelCount,
    required this.messageCount,
    required this.cacheBytes,
  });

  static const StorageInfo empty = StorageInfo(
    channelCount: 0,
    messageCount: 0,
    cacheBytes: 0,
  );

  final int channelCount;
  final int messageCount;
  final int cacheBytes;
}
