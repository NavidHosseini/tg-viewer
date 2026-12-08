import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:serverless_telegram/core/network/app_exceptions.dart';
import 'package:serverless_telegram/core/network/app_http.dart';
import 'package:serverless_telegram/data/models/channel.dart';
import 'package:serverless_telegram/data/models/channel_message.dart';
import 'package:serverless_telegram/data/models/parsed_channel_page.dart';
import 'package:serverless_telegram/data/repositories/channel_content_repository.dart';
import 'package:serverless_telegram/data/repositories/channel_repository.dart';
import 'package:serverless_telegram/data/repositories/message_repository.dart';
import 'package:serverless_telegram/services/telegram/telegram_media_service.dart';
import 'package:serverless_telegram/services/telegram/telegram_service.dart';

import 'support/memory_stores.dart';

void main() {
  test('a failed refresh keeps previously cached messages', () async {
    final messageStore = MemoryMessageStore();
    final messages = MessageRepository(messageStore);
    await messages.upsertAll([_message(1), _message(2)]);
    final content = _content(
      messages: messages,
      gateway: _ThrowingGateway(const OfflineException()),
    );

    expect(
      () => content.refresh(_channel(), markRead: false),
      throwsA(isA<OfflineException>()),
    );
    expect(await messages.getByChannel('telegram'), hasLength(2));
  });

  test('a newer page does not remove older cached messages', () async {
    final messages = MessageRepository(MemoryMessageStore());
    await messages.upsertAll([_message(1)]);
    final content = _content(
      messages: messages,
      gateway: _PageGateway(
        ParsedChannelPage(
          ok: true,
          error: null,
          title: 'Telegram',
          description: 'desc',
          subscribers: '10',
          avatarUrl: null,
          beforeMessageId: 1,
          messages: [_message(2)],
        ),
      ),
    );

    final result = await content.refresh(_channel(), markRead: false);
    expect(result.messages.map((message) => message.messageId), [1, 2]);
    expect(result.channel.title, 'Telegram');
    expect(result.channel.unreadCount, 2);
  });

  test(
    'loading older messages prepends history and reports the next cursor',
    () async {
      final messages = MessageRepository(MemoryMessageStore());
      await messages.upsertAll([_message(10)]);
      final channels = ChannelRepository(MemoryChannelStore());
      await channels.save(_channel());
      final media = MemoryMediaStore();
      final content = ChannelContentRepository(
        channels: channels,
        messages: messages,
        gateway: _PageGateway(
          ParsedChannelPage(
            ok: true,
            error: null,
            title: 'Telegram',
            description: '',
            subscribers: null,
            avatarUrl: null,
            beforeMessageId: 4,
            messages: [_message(5)],
          ),
        ),
        media: TelegramMediaService(http: AppHttp(http.Client()), store: media),
        mediaStore: media,
      );

      final result = await content.loadOlder('telegram', 10);
      expect(result.messages.map((message) => message.messageId), [5, 10]);
      expect(result.beforeMessageId, 4);
      expect(result.added, 1);
    },
  );
}

ChannelContentRepository _content({
  required MessageRepository messages,
  required TelegramGateway gateway,
}) {
  final media = MemoryMediaStore();
  return ChannelContentRepository(
    channels: ChannelRepository(MemoryChannelStore()),
    messages: messages,
    gateway: gateway,
    media: TelegramMediaService(http: AppHttp(http.Client()), store: media),
    mediaStore: media,
  );
}

Channel _channel() {
  final now = DateTime.utc(2026, 1, 1);
  return Channel(
    id: 'telegram',
    username: 'telegram',
    title: 'telegram',
    description: '',
    avatarPath: null,
    subscriberCount: null,
    lastMessage: '',
    lastMessageType: 'text',
    lastMessageDate: null,
    lastReadMessageId: null,
    unreadCount: 0,
    isPinned: false,
    sortOrder: 0,
    createdAt: now,
    updatedAt: now,
  );
}

ChannelMessage _message(int id) {
  return ChannelMessage(
    id: 'telegram:$id',
    channelId: 'telegram',
    messageId: id,
    text: 'Message $id',
    date: DateTime.utc(2026, 1, id),
    mediaType: 'text',
    mediaUrl: null,
    localMediaPath: null,
    views: null,
    reactions: const [],
    isForwarded: false,
    forwardedFrom: null,
    isEdited: false,
    reply: null,
    media: const [],
    textRuns: const [],
    poll: null,
    rawMetadata: const {},
  );
}

class _ThrowingGateway implements TelegramGateway {
  _ThrowingGateway(this.error);

  final AppException error;

  @override
  Future<ParsedChannelPage> loadPage({
    required String username,
    int? beforeMessageId,
  }) async {
    throw error;
  }
}

class _PageGateway implements TelegramGateway {
  _PageGateway(this.page);

  final ParsedChannelPage page;

  @override
  Future<ParsedChannelPage> loadPage({
    required String username,
    int? beforeMessageId,
  }) async {
    return page;
  }
}
