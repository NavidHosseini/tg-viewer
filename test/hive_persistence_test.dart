import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:hive/hive.dart';
import 'package:serverless_telegram/data/local/hive_stores.dart';
import 'package:serverless_telegram/data/models/channel.dart';
import 'package:serverless_telegram/data/models/channel_message.dart';

void main() {
  late Directory directory;

  setUpAll(() async {
    directory = await Directory.systemTemp.createTemp(
      'serverless_telegram_hive',
    );
    Hive.init(directory.path);
  });

  tearDownAll(() async {
    await Hive.close();
    if (directory.existsSync()) {
      await directory.delete(recursive: true);
    }
  });

  test('stores channels and messages across box reopen', () async {
    final channels = await Hive.openBox<String>('channels_test');
    final messages = await Hive.openBox<String>('messages_test');
    final channelStore = HiveChannelStore(channels);
    final messageStore = HiveMessageStore(messages);
    final now = DateTime.utc(2026, 3, 21, 12);
    await channelStore.write(
      Channel(
        id: 'telegram',
        username: 'telegram',
        title: 'Telegram',
        description: 'News',
        avatarPath: null,
        subscriberCount: '10',
        lastMessage: 'Hello',
        lastMessageType: 'text',
        lastMessageDate: now,
        lastReadMessageId: 4,
        readingMessageId: 5,
        unreadCount: 1,
        isPinned: true,
        sortOrder: 2,
        createdAt: now,
        updatedAt: now,
      ),
    );
    await messageStore.write(
      ChannelMessage(
        id: 'telegram:5',
        channelId: 'telegram',
        messageId: 5,
        text: 'Hello',
        date: now,
        mediaType: 'text',
        mediaUrl: null,
        localMediaPath: null,
        views: '3',
        reactions: const [],
        isForwarded: false,
        forwardedFrom: null,
        isEdited: false,
        reply: null,
        media: const [],
        textRuns: const [],
        poll: null,
        rawMetadata: const {},
      ),
    );
    await channels.close();
    await messages.close();

    final reopenedChannels = HiveChannelStore(
      await Hive.openBox<String>('channels_test'),
    );
    final reopenedMessages = HiveMessageStore(
      await Hive.openBox<String>('messages_test'),
    );
    final stored = await reopenedChannels.find('telegram');
    expect(stored?.title, 'Telegram');
    expect(stored?.readingMessageId, 5);
    expect(
      (await reopenedMessages.readChannel('telegram')).single.text,
      'Hello',
    );
  });
}
