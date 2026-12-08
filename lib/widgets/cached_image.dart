import 'package:flutter/material.dart';

import '../services/cache/media_store.dart';
import 'cached_image_stub.dart'
    if (dart.library.io) 'cached_image_io.dart'
    if (dart.library.html) 'cached_image_web.dart';

class CachedImage extends StatelessWidget {
  const CachedImage({
    super.key,
    required this.cacheKey,
    required this.store,
    this.fit = BoxFit.cover,
    this.fallback,
  });

  final String cacheKey;
  final MediaStore store;
  final BoxFit fit;
  final Widget? fallback;

  @override
  Widget build(BuildContext context) {
    return FutureBuilder<MediaRef?>(
      future: store.read(cacheKey),
      builder: (context, snapshot) {
        final ref = snapshot.data;
        if (ref == null) {
          if (snapshot.connectionState != ConnectionState.done) {
            return ColoredBox(
              color: Theme.of(context).colorScheme.surfaceContainerHighest,
            );
          }
          return fallback ?? const Icon(Icons.image_not_supported_outlined);
        }
        return buildCachedImage(ref: ref, fit: fit, fallback: fallback);
      },
    );
  }
}
