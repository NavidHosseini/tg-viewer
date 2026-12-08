import 'package:flutter/material.dart';

import '../services/cache/media_store.dart';

Widget buildCachedImage({
  required MediaRef ref,
  required BoxFit fit,
  Widget? fallback,
}) {
  final bytes = ref.bytes;
  if (bytes == null) {
    return fallback ?? const Icon(Icons.image_not_supported_outlined);
  }
  return Image.memory(
    bytes,
    fit: fit,
    width: double.infinity,
    height: double.infinity,
    errorBuilder: (context, error, stackTrace) {
      return fallback ?? const Icon(Icons.image_not_supported_outlined);
    },
  );
}
