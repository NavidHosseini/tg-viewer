import '../../core/network/app_exceptions.dart';
import '../local/stores.dart';
import '../models/channel.dart';

class ChannelRepository {
  ChannelRepository(this._store);

  final ChannelStore _store;

  Future<List<Channel>> getAll() async {
    final items = await _store.readAll();
    items.sort(_compare);
    return items;
  }

  Future<Channel?> find(String username) => _store.find(username);

  Future<void> save(Channel channel) => _store.write(channel);

  Future<void> saveAll(Iterable<Channel> channels) async {
    for (final channel in channels) {
      await _store.write(channel);
    }
  }

  Future<Channel> add(Channel channel) async {
    final existing = await _store.find(channel.username);
    if (existing != null) {
      throw DuplicateChannelException(channel.username);
    }
    await _store.write(channel);
    return channel;
  }

  Future<void> delete(String username) => _store.delete(username);

  Future<int> nextSortOrder() async {
    final items = await _store.readAll();
    var maxOrder = -1;
    for (final item in items) {
      if (item.sortOrder > maxOrder) maxOrder = item.sortOrder;
    }
    return maxOrder + 1;
  }
}

int _compare(Channel a, Channel b) {
  if (a.isPinned != b.isPinned) return a.isPinned ? -1 : 1;
  final order = a.sortOrder.compareTo(b.sortOrder);
  if (order != 0) return order;
  return a.title.toLowerCase().compareTo(b.title.toLowerCase());
}
