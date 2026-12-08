import 'dart:convert';

import 'package:hive/hive.dart';

import '../models/channel.dart';
import '../models/channel_message.dart';
import 'stores.dart';

class HiveChannelStore implements ChannelStore {
  HiveChannelStore(this._box);

  final Box<String> _box;

  @override
  Future<List<Channel>> readAll() async {
    return _box.values
        .map((raw) => Channel.fromJson(jsonDecode(raw) as Map<String, dynamic>))
        .toList();
  }

  @override
  Future<Channel?> find(String username) async {
    final raw = _box.get(username);
    if (raw == null) return null;
    return Channel.fromJson(jsonDecode(raw) as Map<String, dynamic>);
  }

  @override
  Future<void> write(Channel channel) {
    return _box.put(channel.username, jsonEncode(channel.toJson()));
  }

  @override
  Future<void> delete(String username) => _box.delete(username);
}

class HiveMessageStore implements MessageStore {
  HiveMessageStore(this._box);

  final Box<String> _box;

  @override
  Future<List<ChannelMessage>> readChannel(String channelId) async {
    final prefix = '$channelId:';
    final items = <ChannelMessage>[];
    for (final key in _box.keys) {
      if (key is! String || !key.startsWith(prefix)) continue;
      final raw = _box.get(key);
      if (raw == null) continue;
      items.add(
        ChannelMessage.fromJson(jsonDecode(raw) as Map<String, dynamic>),
      );
    }
    items.sort((a, b) => a.messageId.compareTo(b.messageId));
    return items;
  }

  @override
  Future<ChannelMessage?> find(String id) async {
    final raw = _box.get(id);
    if (raw == null) return null;
    return ChannelMessage.fromJson(jsonDecode(raw) as Map<String, dynamic>);
  }

  @override
  Future<void> write(ChannelMessage message) {
    return _box.put(message.id, jsonEncode(message.toJson()));
  }

  @override
  Future<void> deleteChannel(String channelId) async {
    final prefix = '$channelId:';
    final keys = _box.keys.whereType<String>().where(
      (key) => key.startsWith(prefix),
    );
    await _box.deleteAll(keys.toList());
  }

  @override
  Future<void> deleteAll() => _box.clear();

  @override
  Future<int> count() async => _box.length;

  @override
  Future<int> byteSize() async {
    var total = 0;
    for (final value in _box.values) {
      total += value.length;
    }
    return total;
  }
}
