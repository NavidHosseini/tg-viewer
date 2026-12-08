import '../constants/app_constants.dart';
import '../../data/models/channel_message.dart';

int unreadCountFor(Iterable<ChannelMessage> messages, int? lastReadMessageId) {
  final ids = messages.map((message) => message.messageId).toList();
  if (ids.isEmpty) return 0;
  if (lastReadMessageId == null) {
    return ids.length > AppConstants.maxUnreadBadge
        ? AppConstants.maxUnreadBadge
        : ids.length;
  }
  final count = ids.where((id) => id > lastReadMessageId).length;
  return count > AppConstants.maxUnreadBadge
      ? AppConstants.maxUnreadBadge
      : count;
}

int? newestMessageId(Iterable<ChannelMessage> messages) {
  int? newest;
  for (final message in messages) {
    if (newest == null || message.messageId > newest) {
      newest = message.messageId;
    }
  }
  return newest;
}
