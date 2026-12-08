import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../core/extensions/context_extensions.dart';
import '../../../core/theme/app_text_styles.dart';
import '../../../data/models/channel_message.dart';
import '../../../services/cache/media_store.dart';
import '../../../widgets/cached_image.dart';
import 'image_viewer.dart';
import 'video_viewer.dart';

class MediaBlock extends StatelessWidget {
  const MediaBlock({super.key, required this.message});

  final ChannelMessage message;

  @override
  Widget build(BuildContext context) {
    final images = message.media.where((item) => item.type == 'image').toList();
    final video = message.media
        .where((item) => item.type == 'video')
        .firstOrNull;
    if (video != null) return _VideoPreview(item: video);
    if (images.isEmpty) return const SizedBox.shrink();
    if (images.length == 1) return _ImageTile(item: images.first);
    return GridView.builder(
      shrinkWrap: true,
      physics: const NeverScrollableScrollPhysics(),
      itemCount: images.length,
      gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
        crossAxisCount: 2,
        mainAxisSpacing: 2,
        crossAxisSpacing: 2,
      ),
      itemBuilder: (context, index) => _ImageTile(item: images[index]),
    );
  }
}

class _ImageTile extends StatelessWidget {
  const _ImageTile({required this.item});

  final MessageMedia item;

  @override
  Widget build(BuildContext context) {
    final key = item.localPath;
    final child = AspectRatio(
      aspectRatio: 4 / 3,
      child: key == null
          ? const _MissingImage()
          : CachedImage(cacheKey: key, store: context.read<MediaStore>()),
    );
    if (key == null) return child;
    return GestureDetector(
      onTap: () {
        Navigator.of(context).push(
          MaterialPageRoute<void>(builder: (_) => ImageViewer(cacheKey: key)),
        );
      },
      child: child,
    );
  }
}

class _VideoPreview extends StatelessWidget {
  const _VideoPreview({required this.item});

  final MessageMedia item;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final palette = context.palette;
    final key = item.localPath;
    final url = item.url;
    return GestureDetector(
      onTap: url == null || url.isEmpty
          ? null
          : () {
              Navigator.of(context).push(
                MaterialPageRoute<void>(
                  builder: (_) => VideoViewer(url: url),
                ),
              );
            },
      child: AspectRatio(
        aspectRatio: 16 / 9,
        child: Stack(
          fit: StackFit.expand,
          children: [
            if (key == null)
              ColoredBox(color: palette.inputFill)
            else
              CachedImage(cacheKey: key, store: context.read<MediaStore>()),
            Center(
              child: DecoratedBox(
                decoration: BoxDecoration(
                  color: palette.accent,
                  shape: BoxShape.circle,
                ),
                child: Padding(
                  padding: const EdgeInsets.all(10),
                  child: Icon(Icons.play_arrow, color: palette.onAccent),
                ),
              ),
            ),
            PositionedDirectional(
              end: 8,
              bottom: 8,
              child: DecoratedBox(
                decoration: BoxDecoration(
                  color: palette.sidebar.withValues(alpha: 0.8),
                  borderRadius: BorderRadius.circular(8),
                ),
                child: Padding(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 6,
                    vertical: 2,
                  ),
                  child: Text(
                    item.duration ?? l10n.videoLabel,
                    style: AppTextStyles.meta,
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _MissingImage extends StatelessWidget {
  const _MissingImage();

  @override
  Widget build(BuildContext context) {
    return ColoredBox(
      color: context.palette.inputFill,
      child: Icon(
        Icons.image_not_supported_outlined,
        color: context.palette.secondaryText,
      ),
    );
  }
}
