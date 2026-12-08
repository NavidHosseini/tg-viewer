import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../core/extensions/context_extensions.dart';
import '../../../core/theme/app_text_styles.dart';
import '../../../core/utils/tehran_time.dart';
import '../../../data/models/channel_message.dart';
import '../../../modules/settings/cubit/settings_cubit.dart';
import 'media_block.dart';
import 'message_text_view.dart';

class MessageBubble extends StatelessWidget {
  const MessageBubble({super.key, required this.message});

  final ChannelMessage message;

  @override
  Widget build(BuildContext context) {
    if (message.mediaType == 'service') {
      return _ServiceLine(text: message.text);
    }
    final l10n = context.l10n;
    final palette = context.palette;
    final settings = context.watch<SettingsCubit>().state.settings;
    final jalali = useJalaliCalendar(settings);
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 4),
      child: Align(
        alignment: Alignment.center,
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 680),
          child: DecoratedBox(
            decoration: BoxDecoration(
              color: palette.bubble,
              borderRadius: BorderRadius.circular(16),
              boxShadow: [
                BoxShadow(
                  color: palette.divider.withValues(alpha: 0.8),
                  blurRadius: 8,
                  offset: const Offset(0, 1),
                ),
              ],
            ),
            child: Padding(
              padding: const EdgeInsets.fromLTRB(12, 10, 12, 8),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  if (message.isForwarded)
                    Padding(
                      padding: const EdgeInsets.only(bottom: 6),
                      child: Text(
                        l10n.forwardedFrom(message.forwardedFrom ?? ''),
                        style: AppTextStyles.meta.copyWith(
                          color: palette.accent,
                        ),
                      ),
                    ),
                  if (message.reply != null) _ReplyQuote(reply: message.reply!),
                  if (message.mediaType == 'image' ||
                      message.mediaType == 'album' ||
                      message.mediaType == 'video')
                    Padding(
                      padding: const EdgeInsets.only(bottom: 8),
                      child: ClipRRect(
                        borderRadius: BorderRadius.circular(12),
                        child: MediaBlock(message: message),
                      ),
                    ),
                  if (message.mediaType == 'document')
                    _AttachmentRow(
                      icon: Icons.insert_drive_file_outlined,
                      title:
                          message.media.firstOrNull?.title ??
                          l10n.documentLabel,
                      subtitle: message.media.firstOrNull?.extra,
                    ),
                  if (message.mediaType == 'voice')
                    _AttachmentRow(
                      icon: Icons.mic_none,
                      title: l10n.voiceMessage,
                      subtitle: message.media.firstOrNull?.duration,
                    ),
                  if (message.mediaType == 'unsupported')
                    _AttachmentRow(
                      icon: Icons.hide_source_outlined,
                      title: l10n.unsupportedMedia,
                    ),
                  if (message.poll != null) _PollView(poll: message.poll!),
                  MessageTextView(message: message),
                  if (message.reactions.isNotEmpty)
                    Padding(
                      padding: const EdgeInsets.only(top: 8),
                      child: Wrap(
                        spacing: 6,
                        runSpacing: 6,
                        children: [
                          for (final reaction in message.reactions)
                            DecoratedBox(
                              decoration: BoxDecoration(
                                color: palette.inputFill,
                                borderRadius: BorderRadius.circular(14),
                              ),
                              child: Padding(
                                padding: const EdgeInsets.symmetric(
                                  horizontal: 8,
                                  vertical: 4,
                                ),
                                child: Text(
                                  '${reaction.emoji} ${reaction.count}',
                                ),
                              ),
                            ),
                        ],
                      ),
                    ),
                  const SizedBox(height: 6),
                  Row(
                    children: [
                      if (message.text.isNotEmpty)
                        IconButton(
                          tooltip: l10n.copyText,
                          visualDensity: VisualDensity.compact,
                          padding: EdgeInsets.zero,
                          constraints: const BoxConstraints(
                            minWidth: 32,
                            minHeight: 32,
                          ),
                          onPressed: () => _copyPost(context, message.text),
                          icon: Icon(
                            Icons.copy,
                            size: 16,
                            color: palette.secondaryText,
                          ),
                        ),
                      if (message.views != null)
                        Text(
                          message.views!,
                          style: AppTextStyles.meta.copyWith(
                            color: palette.secondaryText,
                          ),
                        ),
                      const Spacer(),
                      if (message.isEdited)
                        Padding(
                          padding: const EdgeInsetsDirectional.only(end: 6),
                          child: Text(
                            l10n.edited,
                            style: AppTextStyles.meta.copyWith(
                              color: palette.secondaryText,
                            ),
                          ),
                        ),
                      Text(
                        formatMessageStamp(
                          message.date,
                          jalali: jalali,
                          todayLabel: l10n.today,
                          yesterdayLabel: l10n.yesterday,
                        ),
                        style: AppTextStyles.meta.copyWith(
                          color: palette.secondaryText,
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}

Future<void> _copyPost(BuildContext context, String text) async {
  await Clipboard.setData(ClipboardData(text: text));
  if (!context.mounted) return;
  ScaffoldMessenger.of(
    context,
  ).showSnackBar(SnackBar(content: Text(context.l10n.copied)));
}

class _ServiceLine extends StatelessWidget {
  const _ServiceLine({required this.text});

  final String text;

  @override
  Widget build(BuildContext context) {
    if (text.isEmpty) return const SizedBox.shrink();
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 8),
      child: Center(
        child: DecoratedBox(
          decoration: BoxDecoration(
            color: context.palette.bubble,
            borderRadius: BorderRadius.circular(12),
          ),
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
            child: Text(text, style: AppTextStyles.meta),
          ),
        ),
      ),
    );
  }
}

class _ReplyQuote extends StatelessWidget {
  const _ReplyQuote({required this.reply});

  final MessageReply reply;

  @override
  Widget build(BuildContext context) {
    final palette = context.palette;
    return Container(
      margin: const EdgeInsets.only(bottom: 8),
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 6),
      decoration: BoxDecoration(
        border: BorderDirectional(
          start: BorderSide(color: palette.accent, width: 3),
        ),
        color: palette.inputFill,
        borderRadius: BorderRadius.circular(8),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          if (reply.author != null)
            Text(
              reply.author!,
              style: AppTextStyles.meta.copyWith(color: palette.accent),
            ),
          Text(
            reply.text,
            maxLines: 2,
            overflow: TextOverflow.ellipsis,
            style: AppTextStyles.preview,
          ),
        ],
      ),
    );
  }
}

class _AttachmentRow extends StatelessWidget {
  const _AttachmentRow({
    required this.icon,
    required this.title,
    this.subtitle,
  });

  final IconData icon;
  final String title;
  final String? subtitle;

  @override
  Widget build(BuildContext context) {
    final palette = context.palette;
    return Padding(
      padding: const EdgeInsets.only(bottom: 8),
      child: Row(
        children: [
          CircleAvatar(
            backgroundColor: palette.accent,
            child: Icon(icon, color: palette.onAccent),
          ),
          const SizedBox(width: 10),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(title, style: AppTextStyles.title),
                if (subtitle != null)
                  Text(
                    subtitle!,
                    style: AppTextStyles.meta.copyWith(
                      color: palette.secondaryText,
                    ),
                  ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _PollView extends StatelessWidget {
  const _PollView({required this.poll});

  final PollPreview poll;

  @override
  Widget build(BuildContext context) {
    final palette = context.palette;
    return Padding(
      padding: const EdgeInsets.only(bottom: 8),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(poll.question, style: AppTextStyles.title),
          const SizedBox(height: 8),
          for (final option in poll.options)
            Padding(
              padding: const EdgeInsets.only(bottom: 6),
              child: DecoratedBox(
                decoration: BoxDecoration(
                  color: palette.inputFill,
                  borderRadius: BorderRadius.circular(10),
                ),
                child: Padding(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 10,
                    vertical: 8,
                  ),
                  child: Row(
                    children: [
                      Expanded(child: Text(option.text)),
                      if (option.percent != null)
                        Text(
                          option.percent!,
                          style: AppTextStyles.meta.copyWith(
                            color: palette.accent,
                          ),
                        ),
                    ],
                  ),
                ),
              ),
            ),
        ],
      ),
    );
  }
}
