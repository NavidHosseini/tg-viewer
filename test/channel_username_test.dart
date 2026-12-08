import 'package:flutter_test/flutter_test.dart';
import 'package:serverless_telegram/core/utils/channel_username.dart';

void main() {
  test('normalizes the supported public channel formats', () {
    expect(ChannelUsername.normalize('telegram'), 'telegram');
    expect(ChannelUsername.normalize('@Telegram'), 'telegram');
    expect(ChannelUsername.normalize('https://t.me/telegram'), 'telegram');
    expect(ChannelUsername.normalize('https://t.me/s/telegram'), 'telegram');
    expect(ChannelUsername.normalize('https://t.me/telegram/123'), 'telegram');
    expect(ChannelUsername.normalize('t.me/s/Telegram/'), 'telegram');
    expect(
      ChannelUsername.normalize('https://telegram.me/s/telegram'),
      'telegram',
    );
  });

  test('rejects private links, other hosts, and invalid names', () {
    expect(ChannelUsername.normalize(''), isNull);
    expect(ChannelUsername.normalize('@ab'), isNull);
    expect(ChannelUsername.normalize('https://example.com/telegram'), isNull);
    expect(ChannelUsername.normalize('https://t.me/joinchat/AAAA'), isNull);
    expect(ChannelUsername.normalize('https://t.me/+private'), isNull);
    expect(ChannelUsername.normalize('https://t.me/s/'), isNull);
  });
}
