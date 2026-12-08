import 'package:get_it/get_it.dart';
import 'package:hive_flutter/hive_flutter.dart';

import '../core/network/app_http.dart';
import '../core/network/app_http_client.dart';
import '../core/storage/secure_settings_store.dart';
import '../data/local/hive_stores.dart';
import '../data/repositories/channel_content_repository.dart';
import '../data/repositories/channel_repository.dart';
import '../data/repositories/message_repository.dart';
import '../data/repositories/settings_repository.dart';
import '../env/env.dart';
import '../modules/channels/cubit/channels_cubit.dart';
import '../modules/messages/cubit/messages_cubit.dart';
import '../modules/settings/cubit/settings_cubit.dart';
import '../services/cache/connectivity_probe.dart';
import '../services/cache/media_store.dart';
import '../services/telegram/telegram_media_service.dart';
import '../services/telegram/telegram_provider.dart';
import '../services/telegram/telegram_service.dart';

final GetIt getIt = GetIt.instance;

Future<void> configureDependencies() async {
  await Hive.initFlutter();
  final channelBox = await Hive.openBox<String>('channels');
  final messageBox = await Hive.openBox<String>('messages');
  final media = await openMediaStore();
  final http = AppHttp(createSecureHttpClient());
  final settings = SettingsRepository(SecureSettingsStore());
  final channels = ChannelRepository(HiveChannelStore(channelBox));
  final messages = MessageRepository(HiveMessageStore(messageBox));
  final provider = ConfigurableTelegramPageProvider(
    settings: settings,
    direct: DirectTelegramPageProvider(
      http: http,
      host: Env.telegramDirectHost,
    ),
    translate: GoogleTranslatePageProvider(
      http: http,
      host: Env.telegramTranslateHost,
    ),
  );
  final gateway = TelegramService(
    provider: provider,
    connectivity: PluginConnectivityProbe(),
  );
  final mediaService = TelegramMediaService(http: http, store: media);
  final content = ChannelContentRepository(
    channels: channels,
    messages: messages,
    gateway: gateway,
    media: mediaService,
    mediaStore: media,
  );

  getIt
    ..registerSingleton<MediaStore>(media)
    ..registerSingleton<SettingsRepository>(settings)
    ..registerSingleton<ChannelRepository>(channels)
    ..registerSingleton<MessageRepository>(messages)
    ..registerSingleton<ChannelContentRepository>(content)
    ..registerLazySingleton(
      () => SettingsCubit(settings: settings, content: content),
    )
    ..registerLazySingleton(
      () => ChannelsCubit(
        channels: channels,
        messages: messages,
        content: content,
        settings: settings,
      ),
    )
    ..registerFactory(
      () => MessagesCubit(
        channels: channels,
        messages: messages,
        content: content,
      ),
    );
}
