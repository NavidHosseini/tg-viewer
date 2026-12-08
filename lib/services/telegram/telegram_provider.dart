import '../../core/network/allowed_hosts.dart';
import '../../core/network/app_exceptions.dart';
import '../../core/network/app_http.dart';
import '../../core/utils/channel_username.dart';
import '../../data/models/app_settings.dart';
import '../../data/repositories/settings_repository.dart';

abstract class TelegramPageProvider {
  Future<String> fetchChannelPage({
    required String username,
    int? beforeMessageId,
  });
}

class DirectTelegramPageProvider implements TelegramPageProvider {
  DirectTelegramPageProvider({required this.http, required this.host});

  final AppHttp http;
  final String host;

  @override
  Future<String> fetchChannelPage({
    required String username,
    int? beforeMessageId,
  }) {
    return _fetch(
      http: http,
      host: host,
      username: username,
      beforeMessageId: beforeMessageId,
      allowHost: isDirectPageHost,
      extraQuery: const {},
    );
  }
}

class GoogleTranslatePageProvider implements TelegramPageProvider {
  GoogleTranslatePageProvider({required this.http, required this.host});

  final AppHttp http;
  final String host;

  @override
  Future<String> fetchChannelPage({
    required String username,
    int? beforeMessageId,
  }) {
    return _fetch(
      http: http,
      host: host,
      username: username,
      beforeMessageId: beforeMessageId,
      allowHost: isTranslatePageHost,
      extraQuery: const {
        '_x_tr_sl': 'el',
        '_x_tr_tl': 'en',
        '_x_tr_hl': 'en',
        '_x_tr_pto': 'wapp',
      },
    );
  }
}

class ConfigurableTelegramPageProvider implements TelegramPageProvider {
  ConfigurableTelegramPageProvider({
    required this.settings,
    required this.direct,
    required this.translate,
  });

  final SettingsRepository settings;
  final TelegramPageProvider direct;
  final TelegramPageProvider translate;

  @override
  Future<String> fetchChannelPage({
    required String username,
    int? beforeMessageId,
  }) async {
    final strategy = (await settings.current()).fetchStrategy;
    switch (strategy) {
      case FetchStrategy.direct:
        return direct.fetchChannelPage(
          username: username,
          beforeMessageId: beforeMessageId,
        );
      case FetchStrategy.translate:
        return translate.fetchChannelPage(
          username: username,
          beforeMessageId: beforeMessageId,
        );
      case FetchStrategy.auto:
        try {
          return await direct.fetchChannelPage(
            username: username,
            beforeMessageId: beforeMessageId,
          );
        } on AppException {
          return translate.fetchChannelPage(
            username: username,
            beforeMessageId: beforeMessageId,
          );
        }
    }
  }
}

Future<String> _fetch({
  required AppHttp http,
  required String host,
  required String username,
  required int? beforeMessageId,
  required bool Function(String host) allowHost,
  required Map<String, String> extraQuery,
}) {
  final normalized = ChannelUsername.normalize(username);
  if (normalized == null) throw const InvalidUsernameException();
  if (!allowHost(host.toLowerCase())) throw const DisallowedUrlException();
  final query = <String, String>{
    ...extraQuery,
    if (beforeMessageId != null) 'before': '$beforeMessageId',
  };
  final uri = Uri.https(host, '/s/$normalized', query.isEmpty ? null : query);
  return http.getHtml(uri, allowHost: (value) => value == host.toLowerCase());
}
