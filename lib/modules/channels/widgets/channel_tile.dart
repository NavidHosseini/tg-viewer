import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../core/constants/app_constants.dart';
import '../../../core/extensions/context_extensions.dart';
import '../../../core/localization/generated/app_localizations.dart';
import '../../../core/theme/app_text_styles.dart';
import '../../../core/utils/tehran_time.dart';
import '../../../data/models/channel.dart';
import '../../settings/cubit/settings_cubit.dart';
import 'channel_avatar.dart';

class ChannelTile extends StatelessWidget {
  const ChannelTile({
    super.key,
    required this.channel,
    required this.selected,
    required this.onTap,
    required this.onRefresh,
    required this.onTogglePin,
    required this.onMarkRead,
    required this.onEdit,
    required this.onDelete,
  });

  final Channel channel;
  final bool selected;
  final VoidCallback onTap;
  final VoidCallback onRefresh;
  final VoidCallback onTogglePin;
  final VoidCallback onMarkRead;
  final VoidCallback onEdit;
  final VoidCallback onDelete;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final palette = context.palette;
    final settings = context.watch<SettingsCubit>().state.settings;
    final preview = channel.lastMessage.isNotEmpty
        ? channel.lastMessage
        : _typeLabel(l10n, channel.lastMessageType);
    final time = formatListTime(
      channel.lastMessageDate,
      jalali: useJalaliCalendar(settings),
      todayLabel: l10n.today,
      yesterdayLabel: l10n.yesterday,
    );
    return Material(
      color: selected ? palette.inputFill : palette.sidebar,
      child: InkWell(
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
          child: Row(
            children: [
              ChannelAvatar(label: channel.title, cacheKey: channel.avatarPath),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        if (channel.isPinned)
                          Padding(
                            padding: const EdgeInsetsDirectional.only(end: 4),
                            child: Icon(
                              Icons.push_pin,
                              size: 14,
                              color: palette.accent,
                            ),
                          ),
                        Expanded(
                          child: Text(
                            channel.title,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: AppTextStyles.title,
                          ),
                        ),
                        Text(
                          time,
                          style: AppTextStyles.meta.copyWith(
                            color: palette.secondaryText,
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 4),
                    Row(
                      children: [
                        Expanded(
                          child: Text(
                            preview,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            textDirection: _previewDirection(preview),
                            style: AppTextStyles.preview.copyWith(
                              color: palette.secondaryText,
                            ),
                          ),
                        ),
                        if (channel.unreadCount > 0)
                          Container(
                            margin: const EdgeInsetsDirectional.only(start: 8),
                            padding: const EdgeInsets.symmetric(
                              horizontal: 7,
                              vertical: 2,
                            ),
                            decoration: BoxDecoration(
                              color: palette.accent,
                              borderRadius: BorderRadius.circular(12),
                            ),
                            child: Text(
                              channel.unreadCount >= AppConstants.maxUnreadBadge
                                  ? '${AppConstants.maxUnreadBadge}+'
                                  : '${channel.unreadCount}',
                              style: AppTextStyles.meta.copyWith(
                                color: palette.onAccent,
                              ),
                            ),
                          ),
                      ],
                    ),
                  ],
                ),
              ),
              PopupMenuButton<String>(
                onSelected: (value) {
                  switch (value) {
                    case 'refresh':
                      onRefresh();
                    case 'pin':
                      onTogglePin();
                    case 'read':
                      onMarkRead();
                    case 'edit':
                      onEdit();
                    case 'delete':
                      onDelete();
                  }
                },
                itemBuilder: (context) => [
                  PopupMenuItem(value: 'refresh', child: Text(l10n.refresh)),
                  PopupMenuItem(
                    value: 'pin',
                    child: Text(channel.isPinned ? l10n.unpin : l10n.pin),
                  ),
                  PopupMenuItem(value: 'read', child: Text(l10n.markAsRead)),
                  PopupMenuItem(value: 'edit', child: Text(l10n.editChannel)),
                  PopupMenuItem(
                    value: 'delete',
                    child: Text(l10n.deleteChannel),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}

String _typeLabel(AppLocalizations l10n, String type) {
  return switch (type) {
    'image' => l10n.photoLabel,
    'album' => l10n.albumLabel,
    'video' => l10n.videoLabel,
    'document' => l10n.documentLabel,
    'voice' => l10n.voiceMessage,
    'poll' => l10n.pollLabel,
    'unsupported' => l10n.unsupportedMedia,
    _ => '',
  };
}

TextDirection _previewDirection(String text) {
  return RegExp(r'[\u0600-\u06FF]').hasMatch(text)
      ? TextDirection.rtl
      : TextDirection.ltr;
}
