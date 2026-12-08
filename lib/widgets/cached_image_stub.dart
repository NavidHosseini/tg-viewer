import 'package:flutter/material.dart';

import '../services/cache/media_store.dart';

Widget buildCachedImage({
  required MediaRef ref,
  required BoxFit fit,
  Widget? fallback,
}) {
  return fallback ?? const Icon(Icons.image_not_supported_outlined);
}
