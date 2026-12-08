import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../core/extensions/context_extensions.dart';
import '../../../core/theme/app_colors.dart';
import '../../../services/cache/media_store.dart';
import '../../../widgets/cached_image.dart';

class ImageViewer extends StatelessWidget {
  const ImageViewer({super.key, required this.cacheKey});

  final String cacheKey;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    return Scaffold(
      backgroundColor: AppColors.black,
      appBar: AppBar(
        backgroundColor: AppColors.black,
        foregroundColor: AppColors.white,
        title: Text(l10n.photoLabel),
      ),
      body: Center(
        child: InteractiveViewer(
          child: CachedImage(
            cacheKey: cacheKey,
            store: context.read<MediaStore>(),
            fit: BoxFit.contain,
            fallback: Text(
              l10n.imageFailed,
              style: const TextStyle(color: AppColors.white),
            ),
          ),
        ),
      ),
    );
  }
}
