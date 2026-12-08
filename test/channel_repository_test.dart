import 'package:flutter_test/flutter_test.dart';
import 'package:serverless_telegram/core/network/app_exceptions.dart';
import 'package:serverless_telegram/data/models/channel.dart';
import 'package:serverless_telegram/data/repositories/channel_repository.dart';
import 'package:serverless_telegram/modules/channels/channel_ordering.dart';

import 'support/memory_stores.dart';

void main() {
  late ChannelRepository repository;

  setUp(() {
    repository = ChannelRepository(MemoryChannelStore());
  });

  Channel sample(String username, {int sortOrder = 0, bool pinned = false}) {
    final now = DateTime.utc(2026, 1, 1);
    return Channel(
      id: username,
      username: username,
      title: username,
      description: '',
      avatarPath: null,
      subscriberCount: null,
      lastMessage: '',
      lastMessageType: 'text',
      lastMessageDate: null,
      lastReadMessageId: null,
      unreadCount: 0,
      isPinned: pinned,
      sortOrder: sortOrder,
      createdAt: now,
      updatedAt: now,
    );
  }

  test('adds, finds, updates, and deletes a channel', () async {
    await repository.add(sample('telegram'));
    expect((await repository.find('telegram'))?.username, 'telegram');
    await repository.save(
      (await repository.find('telegram'))!.copyWith(title: 'Telegram'),
    );
    expect((await repository.find('telegram'))?.title, 'Telegram');
    await repository.delete('telegram');
    expect(await repository.find('telegram'), isNull);
  });

  test('rejects a duplicate username', () async {
    await repository.add(sample('telegram'));
    expect(
      () => repository.add(sample('telegram')),
      throwsA(isA<DuplicateChannelException>()),
    );
  });

  test('keeps pinned channels above the others', () async {
    await repository.add(sample('zeta', sortOrder: 0));
    await repository.add(sample('alpha', sortOrder: 1, pinned: true));
    final items = await repository.getAll();
    expect(items.map((item) => item.username), ['alpha', 'zeta']);
  });

  test('round-trips channel json', () {
    final channel = sample('telegram').copyWith(title: 'Telegram');
    final restored = Channel.fromJson(channel.toJson());
    expect(restored.username, channel.username);
    expect(restored.title, 'Telegram');
    expect(restored.isPinned, isFalse);
  });

  test('reorders inside the pinned and regular groups', () {
    final channels = [
      sample('a', sortOrder: 0, pinned: true),
      sample('b', sortOrder: 1, pinned: true),
      sample('c', sortOrder: 0),
      sample('d', sortOrder: 1),
    ];
    final moved = reorderChannels(channels, 3, 2);
    expect(moved.map((item) => item.username), ['a', 'b', 'd', 'c']);
    final blocked = reorderChannels(channels, 0, 4);
    expect(blocked.first.username, 'b');
    expect(blocked[1].username, 'a');
    expect(blocked.where((item) => item.isPinned).length, 2);
  });

  test('filters channels locally', () {
    final channels = [
      sample('telegram').copyWith(title: 'Telegram', lastMessage: 'Hello'),
      sample('durov').copyWith(title: 'Pavel'),
    ];
    expect(filterChannels(channels, 'pav').single.username, 'durov');
    expect(filterChannels(channels, 'HELLO').single.username, 'telegram');
    expect(filterChannels(channels, '').length, 2);
  });
}
