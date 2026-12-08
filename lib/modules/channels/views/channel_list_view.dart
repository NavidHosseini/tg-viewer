import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../core/extensions/context_extensions.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_text_styles.dart';
import '../../../core/utils/ui_error.dart';
import '../../../data/models/channel.dart';
import '../../../widgets/empty_state.dart';
import '../../../widgets/loading_skeleton.dart';
import '../../messages/views/message_screen.dart';
import '../../settings/views/settings_screen.dart';
import '../channel_ordering.dart';
import '../cubit/channels_cubit.dart';
import '../cubit/channels_state.dart';
import '../widgets/channel_tile.dart';
import 'channel_editor_view.dart';

class ChannelListView extends StatelessWidget {
  const ChannelListView({super.key, required this.twoPane});

  final bool twoPane;

  @override
  Widget build(BuildContext context) {
    return BlocConsumer<ChannelsCubit, ChannelsState>(
      listenWhen: (previous, current) => previous.error != current.error,
      listener: (context, state) {
        if (state.error == UiError.none) return;
        final message = describeError(context.l10n, state.error);
        if (message.isEmpty) return;
        ScaffoldMessenger.of(
          context,
        ).showSnackBar(SnackBar(content: Text(message)));
        context.read<ChannelsCubit>().clearError();
      },
      builder: (context, state) {
        final l10n = context.l10n;
        final palette = context.palette;
        final visible = state.visible;
        return ColoredBox(
          color: palette.sidebar,
          child: Column(
            children: [
              SafeArea(
                bottom: false,
                child: Padding(
                  padding: const EdgeInsets.fromLTRB(16, 8, 4, 8),
                  child: Row(
                    children: [
                      CircleAvatar(
                        backgroundColor: palette.accent,
                        child: Icon(
                          Icons.send,
                          color: palette.onAccent,
                          size: 18,
                        ),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: Text(l10n.appTitle, style: AppTextStyles.header),
                      ),
                      IconButton(
                        tooltip: l10n.refreshAll,
                        onPressed: state.isRefreshing
                            ? null
                            : () => context.read<ChannelsCubit>().refreshAll(),
                        icon: const Icon(Icons.refresh),
                      ),
                      IconButton(
                        tooltip: l10n.settings,
                        onPressed: () {
                          Navigator.of(context).push(
                            MaterialPageRoute<void>(
                              builder: (_) => const SettingsScreen(),
                            ),
                          );
                        },
                        icon: const Icon(Icons.settings_outlined),
                      ),
                      IconButton(
                        tooltip: l10n.addChannel,
                        onPressed: () => _openEditor(context),
                        icon: const Icon(Icons.add),
                      ),
                    ],
                  ),
                ),
              ),
              Padding(
                padding: const EdgeInsets.fromLTRB(16, 0, 16, 8),
                child: TextField(
                  onChanged: context.read<ChannelsCubit>().setQuery,
                  decoration: InputDecoration(
                    hintText: l10n.searchHint,
                    prefixIcon: const Icon(Icons.search),
                    isDense: true,
                    filled: true,
                    fillColor: palette.inputFill,
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(20),
                      borderSide: BorderSide.none,
                    ),
                  ),
                ),
              ),
              Padding(
                padding: const EdgeInsets.fromLTRB(16, 0, 16, 8),
                child: Row(
                  children: [
                    _FilterChip(
                      label: l10n.allChannels,
                      selected: state.filter == ChannelListFilter.all,
                      onTap: () => context.read<ChannelsCubit>().setFilter(
                        ChannelListFilter.all,
                      ),
                    ),
                    const SizedBox(width: 8),
                    _FilterChip(
                      label: l10n.pinned,
                      selected: state.filter == ChannelListFilter.pinned,
                      onTap: () => context.read<ChannelsCubit>().setFilter(
                        ChannelListFilter.pinned,
                      ),
                    ),
                  ],
                ),
              ),
              if (state.isOffline)
                MaterialBanner(
                  content: Text(l10n.offline),
                  backgroundColor: palette.inputFill,
                  actions: [
                    TextButton(
                      onPressed: () =>
                          context.read<ChannelsCubit>().dismissOffline(),
                      child: Text(l10n.close),
                    ),
                  ],
                ),
              if (state.isRefreshing)
                LinearProgressIndicator(
                  minHeight: 2,
                  color: palette.accent,
                  backgroundColor: AppColors.accent.withValues(alpha: 0.15),
                ),
              Expanded(child: _body(context, state, visible)),
            ],
          ),
        );
      },
    );
  }

  Widget _body(
    BuildContext context,
    ChannelsState state,
    List<Channel> visible,
  ) {
    final l10n = context.l10n;
    if (state.isLoading) return const LoadingSkeleton();
    if (state.channels.isEmpty) {
      return EmptyState(
        icon: Icons.campaign_outlined,
        title: l10n.emptyChannelsTitle,
        body: l10n.emptyChannelsBody,
        action: FilledButton(
          onPressed: () => _openEditor(context),
          child: Text(l10n.addChannel),
        ),
      );
    }
    if (visible.isEmpty) {
      return EmptyState(
        icon: Icons.search_off,
        title: l10n.searchEmpty,
        body: l10n.searchHint,
      );
    }
    if (!state.canReorder) {
      return RefreshIndicator(
        onRefresh: () => context.read<ChannelsCubit>().refreshAll(),
        child: ListView.builder(
          itemCount: visible.length,
          itemBuilder: (context, index) =>
              _tile(context, state, visible[index]),
        ),
      );
    }
    return RefreshIndicator(
      onRefresh: () => context.read<ChannelsCubit>().refreshAll(),
      child: ReorderableListView.builder(
        itemCount: visible.length,
        onReorderItem: context.read<ChannelsCubit>().reorder,
        itemBuilder: (context, index) {
          final channel = visible[index];
          return _tile(
            context,
            state,
            channel,
            key: ValueKey(channel.username),
          );
        },
      ),
    );
  }

  Widget _tile(
    BuildContext context,
    ChannelsState state,
    Channel channel, {
    Key? key,
  }) {
    return ChannelTile(
      key: key,
      channel: channel,
      selected: state.selectedUsername == channel.username,
      onTap: () => _openChannel(context, channel.username),
      onRefresh: () =>
          context.read<ChannelsCubit>().refreshOne(channel.username),
      onTogglePin: () =>
          context.read<ChannelsCubit>().togglePin(channel.username),
      onMarkRead: () =>
          context.read<ChannelsCubit>().markRead(channel.username),
      onEdit: () => _openEditor(context, existing: channel),
      onDelete: () => _confirmDelete(context, channel),
    );
  }

  void _openChannel(BuildContext context, String username) {
    context.read<ChannelsCubit>().select(username);
    if (twoPane) return;
    Navigator.of(context)
        .push(
          MaterialPageRoute<void>(
            builder: (_) => MessageScreen(username: username, twoPane: false),
          ),
        )
        .then((_) {
          if (context.mounted) context.read<ChannelsCubit>().clearSelection();
        });
  }

  void _openEditor(BuildContext context, {Channel? existing}) {
    Navigator.of(context).push(
      MaterialPageRoute<void>(
        builder: (_) => ChannelEditorView(existing: existing),
      ),
    );
  }

  Future<void> _confirmDelete(BuildContext context, Channel channel) async {
    final l10n = context.l10n;
    var deleteMessages = false;
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (dialogContext) {
        return StatefulBuilder(
          builder: (dialogContext, setState) {
            return AlertDialog(
              title: Text(l10n.deleteTitle),
              content: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Text(l10n.deleteBody(channel.title)),
                  CheckboxListTile(
                    contentPadding: EdgeInsets.zero,
                    value: deleteMessages,
                    title: Text(l10n.deleteMessages),
                    onChanged: (value) =>
                        setState(() => deleteMessages = value ?? false),
                  ),
                ],
              ),
              actions: [
                TextButton(
                  onPressed: () => Navigator.pop(dialogContext, false),
                  child: Text(l10n.cancel),
                ),
                TextButton(
                  onPressed: () => Navigator.pop(dialogContext, true),
                  child: Text(l10n.deleteChannel),
                ),
              ],
            );
          },
        );
      },
    );
    if (confirmed != true || !context.mounted) return;
    await context.read<ChannelsCubit>().deleteChannel(
      channel.username,
      deleteMessages: deleteMessages,
    );
  }
}

class _FilterChip extends StatelessWidget {
  const _FilterChip({
    required this.label,
    required this.selected,
    required this.onTap,
  });

  final String label;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final palette = context.palette;
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(16),
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
        decoration: BoxDecoration(
          color: selected ? palette.accent : palette.inputFill,
          borderRadius: BorderRadius.circular(16),
        ),
        child: Text(
          label,
          style: AppTextStyles.meta.copyWith(
            color: selected ? palette.onAccent : palette.secondaryText,
          ),
        ),
      ),
    );
  }
}
