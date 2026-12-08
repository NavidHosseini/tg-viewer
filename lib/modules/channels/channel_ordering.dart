import '../../data/models/channel.dart';

enum ChannelListFilter { all, pinned }

List<Channel> filterChannels(List<Channel> channels, String query) {
  final needle = query.trim().toLowerCase();
  if (needle.isEmpty) return channels;
  return channels.where((channel) {
    return channel.username.contains(needle) ||
        channel.title.toLowerCase().contains(needle) ||
        channel.lastMessage.toLowerCase().contains(needle);
  }).toList();
}

List<Channel> visibleChannels(
  List<Channel> channels,
  String query,
  ChannelListFilter filter,
) {
  final filtered = filterChannels(channels, query);
  if (filter == ChannelListFilter.pinned) {
    return filtered.where((channel) => channel.isPinned).toList();
  }
  return filtered;
}

List<Channel> reorderChannels(
  List<Channel> displayed,
  int oldIndex,
  int newIndex,
) {
  if (displayed.isEmpty ||
      oldIndex < 0 ||
      oldIndex >= displayed.length ||
      oldIndex == newIndex) {
    return displayed;
  }
  newIndex = newIndex.clamp(0, displayed.length - 1);
  final pinnedCount = displayed.where((channel) => channel.isPinned).length;
  final movingPinned = displayed[oldIndex].isPinned;
  if (movingPinned && pinnedCount > 0) {
    newIndex = newIndex.clamp(0, pinnedCount - 1);
  } else if (!movingPinned && pinnedCount < displayed.length) {
    newIndex = newIndex.clamp(pinnedCount, displayed.length - 1);
  }
  final next = [...displayed];
  final moved = next.removeAt(oldIndex);
  next.insert(newIndex, moved);
  final pinned = next.where((channel) => channel.isPinned).toList();
  final regular = next.where((channel) => !channel.isPinned).toList();
  return [
    for (var index = 0; index < pinned.length; index++)
      pinned[index].copyWith(sortOrder: index),
    for (var index = 0; index < regular.length; index++)
      regular[index].copyWith(sortOrder: index),
  ];
}
