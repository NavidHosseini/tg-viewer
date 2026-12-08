import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import 'core/extensions/context_extensions.dart';
import 'core/localization/generated/app_localizations.dart';
import 'core/theme/app_theme.dart';
import 'data/models/app_settings.dart';
import 'di/injection.dart';
import 'modules/channels/cubit/channels_cubit.dart';
import 'modules/channels/views/home_shell.dart';
import 'modules/settings/cubit/settings_cubit.dart';
import 'modules/settings/cubit/settings_state.dart';
import 'services/cache/media_store.dart';

class ServerlessTelegramApp extends StatelessWidget {
  const ServerlessTelegramApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MultiRepositoryProvider(
      providers: [
        RepositoryProvider<MediaStore>.value(value: getIt<MediaStore>()),
      ],
      child: MultiBlocProvider(
        providers: [
          BlocProvider(
            create: (_) {
              final cubit = getIt<SettingsCubit>();
              cubit.load();
              return cubit;
            },
          ),
          BlocProvider(
            create: (_) {
              final cubit = getIt<ChannelsCubit>();
              cubit.load();
              return cubit;
            },
          ),
        ],
        child: BlocBuilder<SettingsCubit, SettingsState>(
          builder: (context, state) {
            return MaterialApp(
              onGenerateTitle: (context) => context.l10n.appTitle,
              debugShowCheckedModeBanner: false,
              theme: AppTheme.light,
              darkTheme: AppTheme.dark,
              themeMode: _themeMode(state.settings.theme),
              locale: Locale(state.settings.languageCode),
              supportedLocales: AppLocalizations.supportedLocales,
              localizationsDelegates: AppLocalizations.localizationsDelegates,
              home: const HomeShell(),
            );
          },
        ),
      ),
    );
  }
}

class StartupFailureApp extends StatelessWidget {
  const StartupFailureApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      theme: AppTheme.light,
      darkTheme: AppTheme.dark,
      localizationsDelegates: AppLocalizations.localizationsDelegates,
      supportedLocales: AppLocalizations.supportedLocales,
      home: Builder(
        builder: (context) {
          return Scaffold(
            body: Center(child: Text(context.l10n.startupFailed)),
          );
        },
      ),
    );
  }
}

ThemeMode _themeMode(ThemePreference preference) {
  return switch (preference) {
    ThemePreference.light => ThemeMode.light,
    ThemePreference.dark => ThemeMode.dark,
    ThemePreference.system => ThemeMode.system,
  };
}
