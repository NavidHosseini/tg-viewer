import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../core/network/app_exceptions.dart';
import '../../../core/utils/ui_error.dart';
import '../../../data/repositories/channel_content_repository.dart';
import '../../../data/repositories/channel_repository.dart';
import '../../../data/repositories/message_repository.dart';
import 'messages_state.dart';

class MessagesCubit extends Cubit<MessagesState> {
  MessagesCubit({
    required ChannelRepository channels,
    required MessageRepository messages,
    required ChannelContentRepository content,
  }) : _channels = channels,
       _messages = messages,
       _content = content,
       super(const MessagesState());

  final ChannelRepository _channels;
  final MessageRepository _messages;
  final ChannelContentRepository _content;

  Future<void> open(String username) async {
    final channel = await _channels.find(username);
    final cached = await _messages.getByChannel(username);
    _emit(
      state.copyWith(
        username: username,
        channel: channel,
        messages: cached,
        isLoading: false,
        hasMore: true,
        error: UiError.none,
      ),
    );
    await refresh(markRead: true);
  }

  Future<void> refresh({bool markRead = true}) async {
    final channel = state.channel ?? await _channels.find(state.username ?? '');
    if (channel == null) return;
    _emit(
      state.copyWith(channel: channel, isRefreshing: true, error: UiError.none),
    );
    try {
      final result = await _content.refresh(channel, markRead: markRead);
      _emit(
        state.copyWith(
          channel: result.channel,
          messages: result.messages,
          beforeMessageId: result.beforeMessageId,
          clearBefore: true,
          hasMore: result.beforeMessageId != null,
          isRefreshing: false,
          isOffline: false,
        ),
      );
    } on OfflineException {
      _emit(
        state.copyWith(
          isRefreshing: false,
          isOffline: true,
          error: UiError.offline,
        ),
      );
    } on AppException catch (error) {
      _emit(state.copyWith(isRefreshing: false, error: mapError(error)));
    } catch (error) {
      _emit(state.copyWith(isRefreshing: false, error: mapError(error)));
    }
  }

  Future<void> rememberReading(int messageId) async {
    final channel = state.channel;
    if (channel == null || channel.readingMessageId == messageId) return;
    final updated = channel.copyWith(readingMessageId: messageId);
    await _channels.save(updated);
    _emit(state.copyWith(channel: updated));
  }

  Future<void> loadOlder() async {
    final username = state.username;
    if (username == null || state.isLoadingOlder || !state.hasMore) return;
    final before =
        state.beforeMessageId ??
        (state.messages.isEmpty ? null : state.messages.first.messageId);
    if (before == null) {
      _emit(state.copyWith(hasMore: false));
      return;
    }
    _emit(state.copyWith(isLoadingOlder: true, error: UiError.none));
    try {
      final result = await _content.loadOlder(username, before);
      final cursor = result.beforeMessageId;
      _emit(
        state.copyWith(
          messages: result.messages,
          beforeMessageId: cursor,
          clearBefore: true,
          hasMore: result.added > 0 && cursor != null && cursor != before,
          isLoadingOlder: false,
          isOffline: false,
        ),
      );
    } on OfflineException {
      _emit(
        state.copyWith(
          isLoadingOlder: false,
          isOffline: true,
          error: UiError.offline,
        ),
      );
    } on AppException catch (error) {
      _emit(state.copyWith(isLoadingOlder: false, error: mapError(error)));
    } catch (error) {
      _emit(state.copyWith(isLoadingOlder: false, error: mapError(error)));
    }
  }

  void _emit(MessagesState next) {
    if (!isClosed) emit(next);
  }
}
