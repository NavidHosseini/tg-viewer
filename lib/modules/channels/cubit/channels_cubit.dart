import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../core/network/app_exceptions.dart';
import '../../../core/utils/channel_username.dart';
import '../../../core/utils/ui_error.dart';
import '../../../core/utils/unread_count.dart';
import '../../../data/models/app_settings.dart';
import '../../../data/models/channel.dart';
import '../../../data/repositories/channel_content_repository.dart';
import '../../../data/repositories/channel_repository.dart';
import '../../../data/repositories/message_repository.dart';
import '../../../data/repositories/settings_repository.dart';
import '../channel_ordering.dart';
import '../default_channels.dart';
import 'channels_state.dart';

class ChannelsCubit extends Cubit<ChannelsState> {
  ChannelsCubit({
    required ChannelRepository channels,
    required MessageRepository messages,
    required ChannelContentRepository content,
    required SettingsRepository settings,
  }) : _channels = channels,
       _messages = messages,
       _content = content,
       _settings = settings,
       super(const ChannelsState());

  final ChannelRepository _channels;
  final MessageRepository _messages;
  final ChannelContentRepository _content;
  final SettingsRepository _settings;

  Future<void> load() async {
    await _seedDefaultChannels();
    final items = await _channels.getAll();
    _emit(
      state.copyWith(channels: items, isLoading: false, error: UiError.none),
    );
    await refreshStale();
  }

  Future<void> _seedDefaultChannels() async {
    final existing = await _channels.getAll();
    final names = existing.map((channel) => channel.username).toSet();
    var order = await _channels.nextSortOrder();
    final now = DateTime.now().toUtc();
    for (final username in defaultChannelUsernames) {
      if (names.contains(username)) continue;
      await _channels.add(
        Channel(
          id: username,
          username: username,
          title: username,
          description: '',
          avatarPath: null,
          subscriberCount: null,
          lastMessage: '',
          lastMessageType: 'text',
          lastMessageDate: null,
          lastReadMessageId: null,
          unreadCount: 0,
          isPinned: false,
          sortOrder: order,
          createdAt: now,
          updatedAt: now,
        ),
      );
      order += 1;
    }
  }

  Future<void> reload() async {
    final items = await _channels.getAll();
    _emit(state.copyWith(channels: items, isLoading: false));
  }

  void setQuery(String query) => _emit(state.copyWith(query: query));

  void setFilter(ChannelListFilter filter) =>
      _emit(state.copyWith(filter: filter));

  void select(String username) =>
      _emit(state.copyWith(selectedUsername: username, error: UiError.none));

  void clearSelection() => _emit(state.copyWith(selectedUsername: null));

  void clearError() => _emit(state.copyWith(error: UiError.none));

  void dismissOffline() =>
      _emit(state.copyWith(isOffline: false, error: UiError.none));

  Future<bool> saveChannel({Channel? existing, required String raw}) async {
    final username = ChannelUsername.normalize(raw);
    if (username == null) {
      _emit(state.copyWith(error: UiError.invalidUsername));
      return false;
    }
    if (existing == null) {
      if (await _channels.find(username) != null) {
        _emit(state.copyWith(error: UiError.duplicateChannel));
        return false;
      }
      final now = DateTime.now().toUtc();
      final created = Channel(
        id: username,
        username: username,
        title: username,
        description: '',
        avatarPath: null,
        subscriberCount: null,
        lastMessage: '',
        lastMessageType: 'text',
        lastMessageDate: null,
        lastReadMessageId: null,
        unreadCount: 0,
        isPinned: false,
        sortOrder: await _channels.nextSortOrder(),
        createdAt: now,
        updatedAt: now,
      );
      try {
        await _channels.add(created);
      } on DuplicateChannelException {
        _emit(state.copyWith(error: UiError.duplicateChannel));
        return false;
      }
      await reload();
      await _refreshQuiet(created, markRead: false);
      return true;
    }

    if (existing.username != username) {
      if (await _channels.find(username) != null) {
        _emit(state.copyWith(error: UiError.duplicateChannel));
        return false;
      }
      await _content.migrateMessages(existing.username, username);
      await _channels.delete(existing.username);
      final renamed = existing.copyWith(
        id: username,
        username: username,
        updatedAt: DateTime.now().toUtc(),
      );
      await _channels.save(renamed);
      if (state.selectedUsername == existing.username) {
        _emit(state.copyWith(selectedUsername: username));
      }
      await reload();
      await _refreshQuiet(renamed, markRead: false);
      return true;
    }

    await _refreshQuiet(existing, markRead: false);
    return true;
  }

  Future<ChannelPreviewData?> preview(String raw) async {
    final username = ChannelUsername.normalize(raw);
    if (username == null) throw const InvalidUsernameException();
    return _content.preview(username);
  }

  Future<void> deleteChannel(
    String username, {
    required bool deleteMessages,
  }) async {
    await _content.deleteChannelData(username, deleteMessages: deleteMessages);
    if (state.selectedUsername == username) {
      _emit(state.copyWith(selectedUsername: null));
    }
    await reload();
  }

  Future<void> togglePin(String username) async {
    final channel = await _channels.find(username);
    if (channel == null) return;
    await _channels.save(channel.copyWith(isPinned: !channel.isPinned));
    await reload();
  }

  Future<void> markRead(String username) async {
    final channel = await _channels.find(username);
    if (channel == null) return;
    final stored = await _messages.getByChannel(username);
    await _channels.save(
      channel.copyWith(
        lastReadMessageId: newestMessageId(stored) ?? channel.lastReadMessageId,
        unreadCount: 0,
      ),
    );
    await reload();
  }

  Future<void> reorder(int oldIndex, int newIndex) async {
    if (!state.canReorder) return;
    final updated = reorderChannels(state.visible, oldIndex, newIndex);
    await _channels.saveAll(updated);
    await reload();
  }

  Future<void> refreshOne(String username) async {
    final channel = await _channels.find(username);
    if (channel == null) return;
    await _refreshQuiet(channel, markRead: state.selectedUsername == username);
  }

  Future<void> refreshAll() async {
    _emit(state.copyWith(isRefreshing: true, error: UiError.none));
    for (final channel in List<Channel>.from(state.channels)) {
      await _refreshQuiet(
        channel,
        markRead: state.selectedUsername == channel.username,
        keepRefreshing: true,
      );
    }
    _emit(state.copyWith(isRefreshing: false));
  }

  Future<void> refreshStale() async {
    final settings = await _settings.current();
    final snapshot = List<Channel>.from(state.channels);
    var started = false;
    for (final channel in snapshot) {
      if (!_needsRefresh(channel, settings)) continue;
      if (!started) {
        started = true;
        _emit(state.copyWith(isRefreshing: true));
      }
      await _refreshQuiet(channel, markRead: false, keepRefreshing: true);
    }
    if (started) _emit(state.copyWith(isRefreshing: false));
  }

  bool _needsRefresh(Channel channel, AppSettings settings) {
    final neverFetched =
        channel.title == channel.username && channel.lastMessage.isEmpty;
    if (neverFetched) return true;
    final minutes = settings.refreshIntervalMinutes;
    if (minutes <= 0) return false;
    return DateTime.now().toUtc().difference(channel.updatedAt).inMinutes >=
        minutes;
  }

  Future<void> _refreshQuiet(
    Channel channel, {
    required bool markRead,
    bool keepRefreshing = false,
  }) async {
    if (!keepRefreshing) {
      _emit(state.copyWith(isRefreshing: true, error: UiError.none));
    }
    try {
      await _content.refresh(channel, markRead: markRead);
      _emit(state.copyWith(isOffline: false));
    } on OfflineException {
      _emit(state.copyWith(error: UiError.offline, isOffline: true));
    } on AppException catch (error) {
      _emit(state.copyWith(error: mapError(error)));
    } catch (error) {
      _emit(state.copyWith(error: mapError(error)));
    }
    await reload();
    if (!keepRefreshing) _emit(state.copyWith(isRefreshing: false));
  }

  void _emit(ChannelsState next) {
    if (!isClosed) emit(next);
  }
}
