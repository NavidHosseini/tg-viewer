import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../core/theme/app_colors.dart';
import '../../../services/cache/media_store.dart';
import '../../../widgets/cached_image.dart';

class ChannelAvatar extends StatelessWidget {
  const ChannelAvatar({
    super.key,
    required this.label,
    required this.cacheKey,
    this.radius = 28,
  });

  final String label;
  final String? cacheKey;
  final double radius;

  @override
  Widget build(BuildContext context) {
    final letter = label.isEmpty ? '?' : label.characters.first.toUpperCase();
    final color = AppColors
        .avatarColors[label.hashCode.abs() % AppColors.avatarColors.length];
    return CircleAvatar(
      radius: radius,
      backgroundColor: color,
      child: cacheKey == null
          ? Text(
              letter,
              style: TextStyle(
                color: AppColors.white,
                fontSize: radius * 0.7,
                fontWeight: FontWeight.w700,
              ),
            )
          : ClipOval(
              child: SizedBox(
                width: radius * 2,
                height: radius * 2,
                child: CachedImage(
                  cacheKey: cacheKey!,
                  store: context.read<MediaStore>(),
                  fallback: Text(
                    letter,
                    style: TextStyle(
                      color: AppColors.white,
                      fontSize: radius * 0.7,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                ),
              ),
            ),
    );
  }
}
