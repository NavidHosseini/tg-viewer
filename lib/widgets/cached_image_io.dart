import 'dart:io';

import 'package:flutter/material.dart';

import '../services/cache/media_store.dart';

Widget buildCachedImage({
  required MediaRef ref,
  required BoxFit fit,
  Widget? fallback,
}) {
  final path = ref.path;
  if (path == null) {
    return fallback ?? const Icon(Icons.image_not_supported_outlined);
  }
  return Image.file(
    File(path),
    fit: fit,
    width: double.infinity,
    height: double.infinity,
    errorBuilder: (context, error, stackTrace) {
      return fallback ?? const Icon(Icons.image_not_supported_outlined);
    },
  );
}
