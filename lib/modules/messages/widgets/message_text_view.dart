import 'package:flutter/material.dart';

import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_text_styles.dart';
import '../../../core/utils/external_link.dart';
import '../../../core/utils/text_direction.dart';
import '../../../data/models/channel_message.dart';

class MessageTextView extends StatelessWidget {
  const MessageTextView({super.key, required this.message});

  final ChannelMessage message;

  @override
  Widget build(BuildContext context) {
    if (message.textRuns.isEmpty) {
      if (message.text.isEmpty) return const SizedBox.shrink();
      return SelectionArea(
        child: Text(
          message.text,
          style: AppTextStyles.message,
          textDirection: directionForText(message.text),
        ),
      );
    }
    return SelectionArea(
      child: Text.rich(
        TextSpan(
          children: [for (final run in message.textRuns) _span(context, run)],
        ),
        textDirection: directionForText(message.text),
      ),
    );
  }

  InlineSpan _span(BuildContext context, TextRun run) {
    final style = AppTextStyles.message.copyWith(
      color: run.link == null
          ? Theme.of(context).colorScheme.onSurface
          : AppColors.accent,
      fontWeight: run.bold ? FontWeight.w700 : FontWeight.w400,
      fontStyle: run.italic ? FontStyle.italic : FontStyle.normal,
      fontFamily: run.code ? 'monospace' : null,
      backgroundColor: run.code
          ? Theme.of(context).colorScheme.surfaceContainerHighest
          : null,
      decoration: run.link == null ? null : TextDecoration.underline,
    );
    if (run.link == null) return TextSpan(text: run.text, style: style);
    return WidgetSpan(
      alignment: PlaceholderAlignment.baseline,
      baseline: TextBaseline.alphabetic,
      child: GestureDetector(
        onTap: () => openHttps(run.link),
        child: Text(run.text, style: style),
      ),
    );
  }
}
