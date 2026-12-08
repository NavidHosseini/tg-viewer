import '../../../core/utils/ui_error.dart';
import '../../../data/models/channel.dart';
import '../../../data/models/channel_message.dart';

class MessagesState {
  const MessagesState({
    this.username,
    this.channel,
    this.messages = const [],
    this.isLoading = true,
    this.isRefreshing = false,
    this.isLoadingOlder = false,
    this.hasMore = true,
    this.beforeMessageId,
    this.error = UiError.none,
    this.isOffline = false,
  });

  final String? username;
  final Channel? channel;
  final List<ChannelMessage> messages;
  final bool isLoading;
  final bool isRefreshing;
  final bool isLoadingOlder;
  final bool hasMore;
  final int? beforeMessageId;
  final UiError error;
  final bool isOffline;

  MessagesState copyWith({
    String? username,
    Channel? channel,
    List<ChannelMessage>? messages,
    bool? isLoading,
    bool? isRefreshing,
    bool? isLoadingOlder,
    bool? hasMore,
    int? beforeMessageId,
    bool clearBefore = false,
    UiError? error,
    bool? isOffline,
  }) {
    return MessagesState(
      username: username ?? this.username,
      channel: channel ?? this.channel,
      messages: messages ?? this.messages,
      isLoading: isLoading ?? this.isLoading,
      isRefreshing: isRefreshing ?? this.isRefreshing,
      isLoadingOlder: isLoadingOlder ?? this.isLoadingOlder,
      hasMore: hasMore ?? this.hasMore,
      beforeMessageId: clearBefore
          ? beforeMessageId
          : (beforeMessageId ?? this.beforeMessageId),
      error: error ?? this.error,
      isOffline: isOffline ?? this.isOffline,
    );
  }
}
