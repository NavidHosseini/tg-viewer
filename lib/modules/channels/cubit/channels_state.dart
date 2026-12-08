import '../../../core/utils/ui_error.dart';
import '../../../data/models/channel.dart';
import '../channel_ordering.dart';

class ChannelsState {
  const ChannelsState({
    this.channels = const [],
    this.query = '',
    this.filter = ChannelListFilter.all,
    this.selectedUsername,
    this.isLoading = true,
    this.isRefreshing = false,
    this.error = UiError.none,
    this.isOffline = false,
  });

  final List<Channel> channels;
  final String query;
  final ChannelListFilter filter;
  final String? selectedUsername;
  final bool isLoading;
  final bool isRefreshing;
  final UiError error;
  final bool isOffline;

  List<Channel> get visible => visibleChannels(channels, query, filter);

  bool get canReorder =>
      query.trim().isEmpty && filter == ChannelListFilter.all;

  static const Object _unset = Object();

  ChannelsState copyWith({
    List<Channel>? channels,
    String? query,
    ChannelListFilter? filter,
    Object? selectedUsername = _unset,
    bool? isLoading,
    bool? isRefreshing,
    UiError? error,
    bool? isOffline,
  }) {
    return ChannelsState(
      channels: channels ?? this.channels,
      query: query ?? this.query,
      filter: filter ?? this.filter,
      selectedUsername: selectedUsername == _unset
          ? this.selectedUsername
          : selectedUsername as String?,
      isLoading: isLoading ?? this.isLoading,
      isRefreshing: isRefreshing ?? this.isRefreshing,
      error: error ?? this.error,
      isOffline: isOffline ?? this.isOffline,
    );
  }
}
