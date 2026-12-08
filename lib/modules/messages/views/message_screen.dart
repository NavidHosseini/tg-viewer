import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../core/extensions/context_extensions.dart';
import '../../../core/theme/app_text_styles.dart';
import '../../../core/utils/ui_error.dart';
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
  bool _didJump = false;
  bool _loadingOlder = false;

  @override
  void initState() {
    super.initState();
    _controller.addListener(_onScroll);
  }

  @override
  void dispose() {
    _controller.removeListener(_onScroll);
    _controller.dispose();
    super.dispose();
  }

  void _onScroll() {
    if (!_controller.hasClients || _loadingOlder) return;
    if (_controller.position.pixels > 80) return;
    final cubit = context.read<MessagesCubit>();
    if (!cubit.state.hasMore || cubit.state.isLoadingOlder) return;
    unawaited(_loadOlder(cubit));
  }

  Future<void> _loadOlder(MessagesCubit cubit) async {
    _loadingOlder = true;
    final beforeExtent = _controller.position.maxScrollExtent;
    final beforePixels = _controller.position.pixels;
    await cubit.loadOlder();
    if (!mounted) return;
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
        _scheduleInitialJump(state);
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

  void _scheduleInitialJump(MessagesState state) {
    if (_didJump || state.isLoading || state.messages.isEmpty) return;
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted || !_controller.hasClients || _didJump) return;
      _controller.jumpTo(_controller.position.maxScrollExtent);
      _didJump = true;
    });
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
    return RefreshIndicator(
      onRefresh: () => context.read<MessagesCubit>().refresh(),
      child: ListView.builder(
        controller: _controller,
        physics: const AlwaysScrollableScrollPhysics(),
        padding: const EdgeInsets.symmetric(vertical: 12),
        itemCount: state.messages.length + 1,
        itemBuilder: (context, index) {
          if (index == 0) {
            return Padding(
              padding: const EdgeInsets.only(bottom: 8),
              child: Center(
                child: state.hasMore
                    ? TextButton(
                        onPressed: state.isLoadingOlder
                            ? null
                            : () => _loadOlder(context.read<MessagesCubit>()),
                        child: Text(
                          state.isLoadingOlder
                              ? l10n.loading
                              : l10n.olderMessages,
                        ),
                      )
                    : const SizedBox(height: 8),
              ),
            );
          }
          return MessageBubble(message: state.messages[index - 1]);
        },
      ),
    );
  }
}
