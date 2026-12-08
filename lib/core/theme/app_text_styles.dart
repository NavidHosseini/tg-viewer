import 'package:flutter/material.dart';

abstract final class AppTextStyles {
  static const TextStyle header = TextStyle(
    fontSize: 20,
    fontWeight: FontWeight.w700,
    height: 1.2,
  );

  static const TextStyle title = TextStyle(
    fontSize: 16,
    fontWeight: FontWeight.w600,
    height: 1.25,
  );

  static const TextStyle preview = TextStyle(fontSize: 14, height: 1.25);

  static const TextStyle message = TextStyle(fontSize: 16, height: 1.35);

  static const TextStyle meta = TextStyle(fontSize: 12, height: 1.2);

  static const TextStyle section = TextStyle(
    fontSize: 13,
    fontWeight: FontWeight.w600,
    letterSpacing: 0.2,
  );
}
