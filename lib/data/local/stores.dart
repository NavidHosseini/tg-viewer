import '../models/channel.dart';
import '../models/channel_message.dart';

abstract class ChannelStore {
  Future<List<Channel>> readAll();
  Future<Channel?> find(String username);
  Future<void> write(Channel channel);
  Future<void> delete(String username);
}

abstract class MessageStore {
  Future<List<ChannelMessage>> readChannel(String channelId);
  Future<ChannelMessage?> find(String id);
  Future<void> write(ChannelMessage message);
  Future<void> deleteChannel(String channelId);
  Future<void> deleteAll();
  Future<int> count();
  Future<int> byteSize();
}
