import '../local/stores.dart';
import '../models/channel_message.dart';

class MessageRepository {
  MessageRepository(this._store);

  final MessageStore _store;

  Future<List<ChannelMessage>> getByChannel(String channelId) {
    return _store.readChannel(channelId);
  }

  Future<void> upsertAll(List<ChannelMessage> incoming) async {
    for (final message in incoming) {
      final existing = await _store.find(message.id);
      if (existing == null) {
        await _store.write(message);
        continue;
      }
      await _store.write(
        message.copyWith(
          localMediaPath: message.localMediaPath ?? existing.localMediaPath,
          media: _mergeMedia(existing.media, message.media),
        ),
      );
    }
  }

  Future<void> deleteByChannel(String channelId) {
    return _store.deleteChannel(channelId);
  }

  Future<void> deleteAll() => _store.deleteAll();

  Future<int> count() => _store.count();

  Future<int> byteSize() => _store.byteSize();
}

List<MessageMedia> _mergeMedia(
  List<MessageMedia> existing,
  List<MessageMedia> incoming,
) {
  if (incoming.isEmpty) return existing;
  final merged = <MessageMedia>[];
  for (var index = 0; index < incoming.length; index++) {
    final item = incoming[index];
    final previous = index < existing.length ? existing[index] : null;
    if (item.localPath == null && previous?.localPath != null) {
      merged.add(item.copyWith(localPath: previous!.localPath));
    } else {
      merged.add(item);
    }
  }
  return merged;
}
