import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../core/extensions/context_extensions.dart';
import '../../../core/theme/app_text_styles.dart';
import '../../../core/utils/ui_error.dart';
import '../../../data/models/channel_message.dart';
import '../../../di/injection.dart';
import '../../../widgets/empty_state.dart';
import '../../../widgets/loading_skeleton.dart';
import '../../channels/cubit/channels_cubit.dart';
import '../../channels/widgets/channel_avatar.dart';
import '../cubit/messages_cubit.dart';
import '../cubit/messages_state.dart';
import '../widgets/message_bubble.dart';

class MessageScreen extends StatelessWidget {
  const MessageScreen({
    super.key,
    required this.username,
    required this.twoPane,
  });

  final String username;
  final bool twoPane;

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (_) {
        final cubit = getIt<MessagesCubit>();
        unawaited(cubit.open(username));
        return cubit;
      },
      child: _MessageBody(twoPane: twoPane),
    );
  }
}

class _MessageBody extends StatefulWidget {
  const _MessageBody({required this.twoPane});

  final bool twoPane;

  @override
  State<_MessageBody> createState() => _MessageBodyState();
}

class _MessageBodyState extends State<_MessageBody> {
  final ScrollController _controller = ScrollController();
  final GlobalKey _centerKey = GlobalKey();
  final Map<int, GlobalKey> _itemKeys = {};
  MessagesCubit? _cubit;
  int? _anchorId;
  bool _positionChosen = false;
  bool _followLatest = false;
  bool _userMoved = false;
  bool _canPersist = false;
  bool _jumpScheduled = false;
  bool _loadingOlder = false;
  int _jumpAttempts = 0;
  int _alignedCount = -1;

  @override
  void initState() {
    super.initState();
    _controller.addListener(_onScroll);
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    _cubit = context.read<MessagesCubit>();
  }

  @override
  void dispose() {
    _persistReading();
    _controller.removeListener(_onScroll);
    _controller.dispose();
    super.dispose();
  }

  void _onScroll() {
    if (!_controller.hasClients || _loadingOlder || !_positionChosen) return;
    if (_anchorId != null && !_userMoved) return;
    if (_followLatest && !_canPersist) return;
    final position = _controller.position;
    if (!position.hasContentDimensions) return;
    if (position.pixels > position.minScrollExtent + 80) return;
    final cubit = _cubit;
    if (cubit == null || !cubit.state.hasMore || cubit.state.isLoadingOlder) {
      return;
    }
    unawaited(_loadOlder(cubit));
  }

  Future<void> _loadOlder(MessagesCubit cubit) async {
    _loadingOlder = true;
    final anchored = _anchorId != null;
    final beforeExtent = _controller.hasClients
        ? _controller.position.maxScrollExtent
        : 0.0;
    final beforePixels = _controller.hasClients ? _controller.position.pixels : 0.0;
    await cubit.loadOlder();
    if (!mounted) return;
    if (anchored) {
      _loadingOlder = false;
      return;
    }
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!_controller.hasClients) {
        _loadingOlder = false;
        return;
      }
      final delta = _controller.position.maxScrollExtent - beforeExtent;
      _controller.jumpTo(beforePixels + delta);
      _loadingOlder = false;
    });
  }

  void _choosePosition(MessagesState state) {
    if (_positionChosen || state.messages.isEmpty) return;
    _positionChosen = true;
    final saved = state.channel?.readingMessageId;
    final found =
        saved != null &&
        state.messages.any((message) => message.messageId == saved);
    if (found) {
      _anchorId = saved;
      _canPersist = true;
      return;
    }
    _followLatest = true;
  }

  void _scheduleLatestJump(int count) {
    if (_jumpScheduled || !_followLatest || _userMoved) return;
    _jumpScheduled = true;
    WidgetsBinding.instance.addPostFrameCallback((_) {
      _jumpScheduled = false;
      if (!mounted || !_controller.hasClients || _userMoved || !_followLatest) {
        return;
      }
      final position = _controller.position;
      if (position.maxScrollExtent <= 0 && _jumpAttempts < 12) {
        _jumpAttempts += 1;
        _scheduleLatestJump(count);
        return;
      }
      position.jumpTo(position.maxScrollExtent);
      _alignedCount = count;
      _jumpAttempts = 0;
      _canPersist = true;
    });
  }

  void _onScrollNotification(ScrollNotification notification) {
    final dragged =
        notification is ScrollUpdateNotification &&
        notification.dragDetails != null;
    if (!dragged) return;
    _userMoved = true;
    _followLatest = false;
    _canPersist = true;
  }

  void _persistReading() {
    if (!_canPersist) return;
    final cubit = _cubit;
    final messageId = _topVisibleMessageId();
    if (cubit == null || messageId == null) return;
    unawaited(cubit.rememberReading(messageId));
  }

  int? _topVisibleMessageId() {
    if (!_controller.hasClients) return null;
    final pixels = _controller.offset;
    int? bestId;
    var bestReveal = double.negativeInfinity;
    for (final entry in _itemKeys.entries) {
      final itemContext = entry.value.currentContext;
      if (itemContext == null) continue;
      final object = itemContext.findRenderObject();
      if (object is! RenderBox || !object.hasSize || !object.attached) {
        continue;
      }
      final viewport = RenderAbstractViewport.maybeOf(object);
      if (viewport == null) continue;
      final reveal = viewport.getOffsetToReveal(object, 0).offset;
      if (reveal <= pixels + 1 && reveal >= bestReveal) {
        bestReveal = reveal;
        bestId = entry.key;
      }
    }
    return bestId;
  }

  @override
  Widget build(BuildContext context) {
    final palette = context.palette;
    return BlocConsumer<MessagesCubit, MessagesState>(
      listenWhen: (previous, current) =>
          previous.isRefreshing && !current.isRefreshing,
      listener: (context, state) {
        unawaited(context.read<ChannelsCubit>().reload());
        final message = describeError(context.l10n, state.error);
        if (message.isEmpty) return;
        ScaffoldMessenger.of(
          context,
        ).showSnackBar(SnackBar(content: Text(message)));
      },
      builder: (context, state) {
        _choosePosition(state);
        if (_followLatest &&
            !_userMoved &&
            state.messages.isNotEmpty &&
            state.messages.length != _alignedCount) {
          _scheduleLatestJump(state.messages.length);
        }
        final l10n = context.l10n;
        return Scaffold(
          backgroundColor: palette.chatBackground,
          appBar: AppBar(
            backgroundColor: palette.sidebar,
            automaticallyImplyLeading: !widget.twoPane,
            title: Row(
              children: [
                ChannelAvatar(
                  label: state.channel?.title ?? state.username ?? '',
                  cacheKey: state.channel?.avatarPath,
                  radius: 18,
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        state.channel?.title ?? state.username ?? '',
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: AppTextStyles.title,
                      ),
                      Text(
                        state.channel?.subscriberCount == null
                            ? ''
                            : l10n.subscribersCount(
                                state.channel!.subscriberCount!,
                              ),
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: AppTextStyles.meta.copyWith(
                          color: palette.secondaryText,
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
            actions: [
              IconButton(
                tooltip: l10n.refresh,
                onPressed: state.isRefreshing
                    ? null
                    : () => context.read<MessagesCubit>().refresh(),
                icon: const Icon(Icons.refresh),
              ),
            ],
          ),
          body: Column(
            children: [
              if (state.isRefreshing || state.isLoadingOlder)
                LinearProgressIndicator(
                  minHeight: 2,
                  color: palette.accent,
                  backgroundColor: palette.inputFill,
                ),
              Expanded(child: _messages(context, state)),
            ],
          ),
        );
      },
    );
  }

  Widget _messages(BuildContext context, MessagesState state) {
    final l10n = context.l10n;
    if (state.isLoading && state.messages.isEmpty) {
      return const LoadingSkeleton(rows: 6);
    }
    if (state.messages.isEmpty) {
      return EmptyState(
        icon: Icons.chat_bubble_outline,
        title: l10n.noMessages,
        body: state.isOffline ? l10n.offline : l10n.noSelectionBody,
        action: OutlinedButton(
          onPressed: () => context.read<MessagesCubit>().refresh(),
          child: Text(l10n.retry),
        ),
      );
    }
    final anchorId = _anchorId;
    final anchorIndex = anchorId == null
        ? -1
        : state.messages.indexWhere((message) => message.messageId == anchorId);
    return RefreshIndicator(
      onRefresh: () => context.read<MessagesCubit>().refresh(),
      child: NotificationListener<ScrollNotification>(
        onNotification: (notification) {
          _onScrollNotification(notification);
          if (notification is ScrollEndNotification) _persistReading();
          return false;
        },
        child: anchorIndex < 0
            ? _latestList(context, state)
            : _anchoredList(context, state, anchorIndex),
      ),
    );
  }

  Widget _latestList(BuildContext context, MessagesState state) {
    final l10n = context.l10n;
    return ListView.builder(
      controller: _controller,
      physics: const AlwaysScrollableScrollPhysics(),
      padding: const EdgeInsets.symmetric(vertical: 12),
      itemCount: state.messages.length + 1,
      itemBuilder: (context, index) {
        if (index == 0) return _olderButton(context, state, l10n.loading, l10n.olderMessages);
        return _bubble(state.messages[index - 1]);
      },
    );
  }

  Widget _anchoredList(
    BuildContext context,
    MessagesState state,
    int anchorIndex,
  ) {
    final l10n = context.l10n;
    final olderCount = anchorIndex;
    return CustomScrollView(
      controller: _controller,
      center: _centerKey,
      physics: const AlwaysScrollableScrollPhysics(),
      slivers: [
        SliverPadding(
          padding: const EdgeInsets.only(top: 12),
          sliver: SliverList(
            delegate: SliverChildBuilderDelegate((context, index) {
              if (index == olderCount) {
                return _olderButton(
                  context,
                  state,
                  l10n.loading,
                  l10n.olderMessages,
                );
              }
              return _bubble(state.messages[olderCount - 1 - index]);
            }, childCount: olderCount + 1),
          ),
        ),
        SliverPadding(
          key: _centerKey,
          padding: const EdgeInsets.only(bottom: 12),
          sliver: SliverList(
            delegate: SliverChildBuilderDelegate(
              (context, index) => _bubble(state.messages[anchorIndex + index]),
              childCount: state.messages.length - anchorIndex,
            ),
          ),
        ),
      ],
    );
  }

  Widget _bubble(ChannelMessage message) {
    final key = _itemKeys.putIfAbsent(message.messageId, GlobalKey.new);
    return KeyedSubtree(
      key: key,
      child: MessageBubble(message: message),
    );
  }

  Widget _olderButton(
    BuildContext context,
    MessagesState state,
    String loading,
    String olderMessages,
  ) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 8),
      child: Center(
        child: state.hasMore
            ? TextButton(
                onPressed: state.isLoadingOlder
                    ? null
                    : () => _loadOlder(context.read<MessagesCubit>()),
                child: Text(state.isLoadingOlder ? loading : olderMessages),
              )
            : const SizedBox(height: 8),
      ),
    );
  }
}
