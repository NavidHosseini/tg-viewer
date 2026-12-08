import '../../core/network/app_exceptions.dart';
import '../../core/utils/unread_count.dart';
import '../../services/cache/media_store.dart';
import '../../services/telegram/telegram_media_service.dart';
import '../../services/telegram/telegram_service.dart';
import '../models/channel.dart';
import '../models/channel_message.dart';
import '../models/app_settings.dart';
import 'channel_repository.dart';
import 'message_repository.dart';

class ChannelPreviewData {
  const ChannelPreviewData({
    required this.username,
    required this.title,
    required this.description,
    required this.subscribers,
    required this.avatarPath,
  });

  final String username;
  final String title;
  final String description;
  final String? subscribers;
  final String? avatarPath;
}

class ChannelRefreshResult {
  const ChannelRefreshResult({
    required this.channel,
    required this.messages,
    required this.beforeMessageId,
    required this.added,
  });

  final Channel channel;
  final List<ChannelMessage> messages;
  final int? beforeMessageId;
  final int added;
}

class ChannelContentRepository {
  ChannelContentRepository({
    required ChannelRepository channels,
    required MessageRepository messages,
    required TelegramGateway gateway,
    required TelegramMediaService media,
    required MediaStore mediaStore,
  }) : _channels = channels,
       _messages = messages,
       _gateway = gateway,
       _media = media,
       _mediaStore = mediaStore;

  final ChannelRepository _channels;
  final MessageRepository _messages;
  final TelegramGateway _gateway;
  final TelegramMediaService _media;
  final MediaStore _mediaStore;

  Future<ChannelPreviewData> preview(String username) async {
    final page = await _gateway.loadPage(username: username);
    final avatar = await _media.cacheUrl(page.avatarUrl);
    return ChannelPreviewData(
      username: username,
      title: page.title.isEmpty ? username : page.title,
      description: page.description,
      subscribers: page.subscribers,
      avatarPath: avatar,
    );
  }

  Future<ChannelRefreshResult> refresh(
    Channel channel, {
    required bool markRead,
  }) async {
    final page = await _gateway.loadPage(username: channel.username);
    final bound = _bind(channel.username, page.messages);
    final enriched = await _cacheMedia(bound);
    final beforeCount = (await _messages.getByChannel(channel.username)).length;
    await _messages.upsertAll(enriched);
    final stored = await _messages.getByChannel(channel.username);
    final updated = await _applyPage(
      channel: channel,
      stored: stored,
      title: page.title,
      description: page.description,
      subscribers: page.subscribers,
      avatarUrl: page.avatarUrl,
      markRead: markRead,
    );
    return ChannelRefreshResult(
      channel: updated,
      messages: stored,
      beforeMessageId: page.beforeMessageId,
      added: stored.length - beforeCount,
    );
  }

  Future<ChannelRefreshResult> loadOlder(String username, int before) async {
    final channel = await _channels.find(username);
    if (channel == null) throw const ChannelUnavailableException();
    final beforeCount = (await _messages.getByChannel(username)).length;
    final page = await _gateway.loadPage(
      username: username,
      beforeMessageId: before,
    );
    final enriched = await _cacheMedia(_bind(username, page.messages));
    await _messages.upsertAll(enriched);
    final stored = await _messages.getByChannel(username);
    return ChannelRefreshResult(
      channel: channel,
      messages: stored,
      beforeMessageId: page.beforeMessageId,
      added: stored.length - beforeCount,
    );
  }

  Future<void> deleteChannelData(
    String username, {
    required bool deleteMessages,
  }) async {
    if (deleteMessages) {
      final stored = await _messages.getByChannel(username);
      final channel = await _channels.find(username);
      final keys = <String>{
        if (channel?.avatarPath != null) channel!.avatarPath!,
        for (final message in stored) ...[
          if (message.localMediaPath != null) message.localMediaPath!,
          for (final item in message.media)
            if (item.localPath != null) item.localPath!,
        ],
      };
      await _mediaStore.deleteKeys(keys);
      await _messages.deleteByChannel(username);
    }
    await _channels.delete(username);
  }

  Future<StorageInfo> storageInfo() async {
    final channels = await _channels.getAll();
    final messageBytes = await _messages.byteSize();
    final mediaBytes = await _mediaStore.byteSize();
    return StorageInfo(
      channelCount: channels.length,
      messageCount: await _messages.count(),
      cacheBytes: messageBytes + mediaBytes,
    );
  }

  Future<void> clearCache() async {
    await _messages.deleteAll();
    await _mediaStore.clear();
    final channels = await _channels.getAll();
    for (final channel in channels) {
      await _channels.save(channel.copyWith(avatarPath: null));
    }
  }

  Future<void> migrateMessages(String from, String to) async {
    final stored = await _messages.getByChannel(from);
    if (stored.isEmpty) {
      await _messages.deleteByChannel(from);
      return;
    }
    final moved = stored
        .map(
          (message) =>
              message.copyWith(id: '$to:${message.messageId}', channelId: to),
        )
        .toList();
    await _messages.deleteByChannel(from);
    await _messages.upsertAll(moved);
  }

  List<ChannelMessage> _bind(String username, List<ChannelMessage> messages) {
    return messages
        .map(
          (message) => message.copyWith(
            id: '$username:${message.messageId}',
            channelId: username,
          ),
        )
        .toList();
  }

  Future<List<ChannelMessage>> _cacheMedia(
    List<ChannelMessage> messages,
  ) async {
    final enriched = <ChannelMessage>[];
    for (final message in messages) {
      final media = <MessageMedia>[];
      for (final item in message.media) {
        final source = item.type == 'video'
            ? item.thumbUrl ?? item.url
            : item.url;
        if (item.type == 'video' || item.type == 'image') {
          final key = await _media.cacheUrl(source);
          media.add(key == null ? item : item.copyWith(localPath: key));
        } else {
          media.add(item);
        }
      }
      final firstPath = media.cast<MessageMedia?>().firstWhere(
        (item) => item?.localPath != null,
        orElse: () => null,
      );
      enriched.add(
        message.copyWith(media: media, localMediaPath: firstPath?.localPath),
      );
    }
    return enriched;
  }

  Future<Channel> _applyPage({
    required Channel channel,
    required List<ChannelMessage> stored,
    required String title,
    required String description,
    required String? subscribers,
    required String? avatarUrl,
    required bool markRead,
  }) async {
    final current = await _channels.find(channel.username) ?? channel;
    final latest = stored.isEmpty ? null : stored.last;
    final preview = latest == null
        ? current.lastMessage
        : latest.text.replaceAll(RegExp(r'\s+'), ' ').trim();
    final avatar = await _media.cacheUrl(avatarUrl);
    final newest = newestMessageId(stored);
    final lastRead = markRead ? newest : current.lastReadMessageId;
    final updated = current.copyWith(
      title: title.isEmpty ? current.title : title,
      description: description,
      subscriberCount: subscribers ?? current.subscriberCount,
      avatarPath: avatar ?? current.avatarPath,
      lastMessage: preview,
      lastMessageType: latest?.mediaType ?? current.lastMessageType,
      lastMessageDate: latest?.date ?? current.lastMessageDate,
      lastReadMessageId: lastRead,
      unreadCount: markRead ? 0 : unreadCountFor(stored, lastRead),
      updatedAt: DateTime.now().toUtc(),
    );
    await _channels.save(updated);
    return updated;
  }
}
