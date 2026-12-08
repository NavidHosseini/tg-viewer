import 'package:flutter_test/flutter_test.dart';
import 'package:serverless_telegram/data/models/app_settings.dart';
import 'package:serverless_telegram/data/repositories/settings_repository.dart';

import 'support/memory_stores.dart';

void main() {
  test('persists theme, language, and connection settings', () async {
    final store = MemorySettingsStore();
    final repository = SettingsRepository(store);
    expect((await repository.current()).theme, ThemePreference.system);

    await repository.save(
      AppSettings.defaults.copyWith(
        theme: ThemePreference.dark,
        language: AppLanguage.fa,
        fetchStrategy: FetchStrategy.translate,
        calendar: CalendarPreference.jalali,
        refreshIntervalMinutes: 15,
      ),
    );

    final restored = SettingsRepository(store);
    final settings = await restored.current();
    expect(settings.theme, ThemePreference.dark);
    expect(settings.language, AppLanguage.fa);
    expect(settings.fetchStrategy, FetchStrategy.translate);
    expect(settings.calendar, CalendarPreference.jalali);
    expect(settings.refreshIntervalMinutes, 15);
    expect(settings.languageCode, 'fa');
  });
}
