import '../../core/network/app_exceptions.dart';
import '../../data/models/parsed_channel_page.dart';
import '../cache/connectivity_probe.dart';
import 'telegram_html_parser.dart';
import 'telegram_provider.dart';

abstract class TelegramGateway {
  Future<ParsedChannelPage> loadPage({
    required String username,
    int? beforeMessageId,
  });
}

class TelegramService implements TelegramGateway {
  TelegramService({
    required TelegramPageProvider provider,
    required ConnectivityProbe connectivity,
  }) : _provider = provider,
       _connectivity = connectivity;

  final TelegramPageProvider _provider;
  final ConnectivityProbe _connectivity;

  @override
  Future<ParsedChannelPage> loadPage({
    required String username,
    int? beforeMessageId,
  }) async {
    if (!await _connectivity.isOnline) throw const OfflineException();
    final html = await _provider.fetchChannelPage(
      username: username,
      beforeMessageId: beforeMessageId,
    );
    final page = await parseChannelPage(html);
    if (!page.ok) {
      if (page.error == 'malformed') throw const MalformedPageException();
      throw const ChannelUnavailableException();
    }
    return page;
  }
}
