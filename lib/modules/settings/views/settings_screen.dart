import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../core/constants/app_constants.dart';
import '../../../core/extensions/context_extensions.dart';
import '../../../core/localization/generated/app_localizations.dart';
import '../../../core/theme/app_text_styles.dart';
import '../../../data/models/app_settings.dart';
import '../cubit/settings_cubit.dart';
import '../cubit/settings_state.dart';

class SettingsScreen extends StatelessWidget {
  const SettingsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return BlocBuilder<SettingsCubit, SettingsState>(
      builder: (context, state) {
        final l10n = context.l10n;
        final cubit = context.read<SettingsCubit>();
        final settings = state.settings;
        return Scaffold(
          appBar: AppBar(title: Text(l10n.settings)),
          body: ListView(
            children: [
              _Section(l10n.appearance),
              ListTile(
                title: Text(l10n.theme),
                subtitle: Text(_themeLabel(l10n, settings.theme)),
              ),
              _ChoiceWrap(
                children: [
                  _Choice(
                    label: l10n.themeSystem,
                    selected: settings.theme == ThemePreference.system,
                    onSelected: () => cubit.setTheme(ThemePreference.system),
                  ),
                  _Choice(
                    label: l10n.themeLight,
                    selected: settings.theme == ThemePreference.light,
                    onSelected: () => cubit.setTheme(ThemePreference.light),
                  ),
                  _Choice(
                    label: l10n.themeDark,
                    selected: settings.theme == ThemePreference.dark,
                    onSelected: () => cubit.setTheme(ThemePreference.dark),
                  ),
                ],
              ),
              ListTile(title: Text(l10n.language)),
              _ChoiceWrap(
                children: [
                  _Choice(
                    label: l10n.languageEnglish,
                    selected: settings.language == AppLanguage.en,
                    onSelected: () => cubit.setLanguage(AppLanguage.en),
                  ),
                  _Choice(
                    label: l10n.languagePersian,
                    selected: settings.language == AppLanguage.fa,
                    onSelected: () => cubit.setLanguage(AppLanguage.fa),
                  ),
                ],
              ),
              const SizedBox(height: 12),
              _Section(l10n.reading),
              ListTile(title: Text(l10n.calendar)),
              _ChoiceWrap(
                children: [
                  _Choice(
                    label: l10n.calendarAuto,
                    selected: settings.calendar == CalendarPreference.automatic,
                    onSelected: () =>
                        cubit.setCalendar(CalendarPreference.automatic),
                  ),
                  _Choice(
                    label: l10n.calendarJalali,
                    selected: settings.calendar == CalendarPreference.jalali,
                    onSelected: () =>
                        cubit.setCalendar(CalendarPreference.jalali),
                  ),
                  _Choice(
                    label: l10n.calendarGregorian,
                    selected: settings.calendar == CalendarPreference.gregorian,
                    onSelected: () =>
                        cubit.setCalendar(CalendarPreference.gregorian),
                  ),
                ],
              ),
              const SizedBox(height: 8),
              ListTile(
                title: Text(l10n.refreshInterval),
                subtitle: Text(
                  _intervalLabel(l10n, settings.refreshIntervalMinutes),
                ),
              ),
              _ChoiceWrap(
                children: [
                  _Choice(
                    label: l10n.refreshManual,
                    selected:
                        _intervalValue(settings.refreshIntervalMinutes) == 0,
                    onSelected: () => cubit.setRefreshInterval(0),
                  ),
                  _Choice(
                    label: l10n.refresh15,
                    selected: settings.refreshIntervalMinutes == 15,
                    onSelected: () => cubit.setRefreshInterval(15),
                  ),
                  _Choice(
                    label: l10n.refresh30,
                    selected: settings.refreshIntervalMinutes == 30,
                    onSelected: () => cubit.setRefreshInterval(30),
                  ),
                  _Choice(
                    label: l10n.refresh60,
                    selected: settings.refreshIntervalMinutes == 60,
                    onSelected: () => cubit.setRefreshInterval(60),
                  ),
                ],
              ),
              const SizedBox(height: 12),
              _Section(l10n.connection),
              Padding(
                padding: const EdgeInsets.fromLTRB(16, 0, 16, 8),
                child: Text(
                  l10n.connectionHelp,
                  style: AppTextStyles.preview.copyWith(
                    color: context.palette.secondaryText,
                  ),
                ),
              ),
              _ChoiceWrap(
                children: [
                  _Choice(
                    label: l10n.connectionAuto,
                    selected: settings.fetchStrategy == FetchStrategy.auto,
                    onSelected: () =>
                        cubit.setFetchStrategy(FetchStrategy.auto),
                  ),
                  _Choice(
                    label: l10n.connectionDirect,
                    selected: settings.fetchStrategy == FetchStrategy.direct,
                    onSelected: () =>
                        cubit.setFetchStrategy(FetchStrategy.direct),
                  ),
                  _Choice(
                    label: l10n.connectionTranslate,
                    selected: settings.fetchStrategy == FetchStrategy.translate,
                    onSelected: () =>
                        cubit.setFetchStrategy(FetchStrategy.translate),
                  ),
                ],
              ),
              const SizedBox(height: 12),
              _Section(l10n.data),
              ListTile(
                title: Text(l10n.storage),
                subtitle: Text(
                  l10n.storageSummary(
                    '${state.storage.channelCount}',
                    '${state.storage.messageCount}',
                    _bytes(state.storage.cacheBytes),
                  ),
                ),
              ),
              ListTile(
                title: Text(l10n.clearCache),
                onTap: () => _confirmClear(context),
              ),
              _Section(l10n.about),
              ListTile(
                title: Text(l10n.appTitle),
                subtitle: Text(l10n.aboutBody),
              ),
              ListTile(title: Text(l10n.versionLabel(AppConstants.version))),
              ListTile(
                title: Text(l10n.licenses),
                onTap: () => showLicensePage(
                  context: context,
                  applicationName: l10n.appTitle,
                  applicationVersion: AppConstants.version,
                ),
              ),
            ],
          ),
        );
      },
    );
  }

  Future<void> _confirmClear(BuildContext context) async {
    final l10n = context.l10n;
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (dialogContext) {
        return AlertDialog(
          title: Text(l10n.clearCacheTitle),
          content: Text(l10n.clearCacheBody),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(dialogContext, false),
              child: Text(l10n.cancel),
            ),
            TextButton(
              onPressed: () => Navigator.pop(dialogContext, true),
              child: Text(l10n.clear),
            ),
          ],
        );
      },
    );
    if (confirmed != true || !context.mounted) return;
    await context.read<SettingsCubit>().clearCache();
    if (!context.mounted) return;
    ScaffoldMessenger.of(
      context,
    ).showSnackBar(SnackBar(content: Text(context.l10n.cacheCleared)));
  }
}

class _ChoiceWrap extends StatelessWidget {
  const _ChoiceWrap({required this.children});

  final List<Widget> children;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16),
      child: Wrap(spacing: 8, runSpacing: 8, children: children),
    );
  }
}

class _Choice extends StatelessWidget {
  const _Choice({
    required this.label,
    required this.selected,
    required this.onSelected,
  });

  final String label;
  final bool selected;
  final VoidCallback onSelected;

  @override
  Widget build(BuildContext context) {
    final palette = context.palette;
    return ChoiceChip(
      label: Text(label),
      selected: selected,
      onSelected: (_) => onSelected(),
      selectedColor: palette.accent,
      labelStyle: TextStyle(color: selected ? palette.onAccent : null),
    );
  }
}

class _Section extends StatelessWidget {
  const _Section(this.label);

  final String label;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 16, 16, 4),
      child: Text(
        label,
        style: AppTextStyles.section.copyWith(color: context.palette.accent),
      ),
    );
  }
}

String _themeLabel(AppLocalizations l10n, ThemePreference theme) {
  return switch (theme) {
    ThemePreference.system => l10n.themeSystem,
    ThemePreference.light => l10n.themeLight,
    ThemePreference.dark => l10n.themeDark,
  };
}

String _intervalLabel(AppLocalizations l10n, int minutes) {
  return switch (minutes) {
    15 => l10n.refresh15,
    30 => l10n.refresh30,
    60 => l10n.refresh60,
    _ => l10n.refreshManual,
  };
}

int _intervalValue(int minutes) {
  if (minutes == 15 || minutes == 30 || minutes == 60) return minutes;
  return 0;
}

String _bytes(int bytes) {
  if (bytes < 1024) return '$bytes B';
  if (bytes < 1024 * 1024) return '${(bytes / 1024).toStringAsFixed(1)} KB';
  return '${(bytes / (1024 * 1024)).toStringAsFixed(1)} MB';
}
