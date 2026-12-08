import 'dart:typed_data';

import 'package:serverless_telegram/core/storage/settings_store.dart';
import 'package:serverless_telegram/data/local/stores.dart';
import 'package:serverless_telegram/data/models/channel.dart';
import 'package:serverless_telegram/data/models/channel_message.dart';
import 'package:serverless_telegram/services/cache/media_store.dart';

class MemorySettingsStore implements SettingsStore {
  final Map<String, String> values = {};

  @override
  Future<void> delete(String key) async => values.remove(key);

  @override
  Future<String?> read(String key) async => values[key];

  @override
  Future<void> write(String key, String value) async => values[key] = value;
}

class MemoryChannelStore implements ChannelStore {
  final Map<String, Channel> items = {};

  @override
  Future<void> delete(String username) async => items.remove(username);

  @override
  Future<Channel?> find(String username) async => items[username];

  @override
  Future<List<Channel>> readAll() async => items.values.toList();

  @override
  Future<void> write(Channel channel) async =>
      items[channel.username] = channel;
}

class MemoryMessageStore implements MessageStore {
  final Map<String, ChannelMessage> items = {};

  @override
  Future<int> byteSize() async {
    var total = 0;
    for (final message in items.values) {
      total += message.text.length;
    }
    return total;
  }

  @override
  Future<int> count() async => items.length;

  @override
  Future<void> deleteAll() async => items.clear();

  @override
  Future<void> deleteChannel(String channelId) async {
    items.removeWhere((key, _) => key.startsWith('$channelId:'));
  }

  @override
  Future<ChannelMessage?> find(String id) async => items[id];

  @override
  Future<List<ChannelMessage>> readChannel(String channelId) async {
    final messages = items.values
        .where((message) => message.channelId == channelId)
        .toList();
    messages.sort((a, b) => a.messageId.compareTo(b.messageId));
    return messages;
  }

  @override
  Future<void> write(ChannelMessage message) async =>
      items[message.id] = message;
}

class MemoryMediaStore implements MediaStore {
  final Map<String, Uint8List> items = {};

  @override
  Future<int> byteSize() async {
    var total = 0;
    for (final bytes in items.values) {
      total += bytes.length;
    }
    return total;
  }

  @override
  Future<void> clear() async => items.clear();

  @override
  Future<void> deleteKeys(Iterable<String> keys) async {
    for (final key in keys) {
      items.remove(key);
    }
  }

  @override
  Future<MediaRef?> read(String key) async {
    final bytes = items[key];
    if (bytes == null) return null;
    return MediaRef(key: key, bytes: bytes);
  }

  @override
  Future<MediaRef> write(String key, Uint8List bytes) async {
    items[key] = bytes;
    return MediaRef(key: key, bytes: bytes);
  }
}
