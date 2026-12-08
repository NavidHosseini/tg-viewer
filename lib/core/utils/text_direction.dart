import 'package:flutter/material.dart';

TextDirection directionForText(String text) {
  return RegExp(r'[\u0600-\u06FF\u0750-\u077F\u08A0-\u08FF]').hasMatch(text)
      ? TextDirection.rtl
      : TextDirection.ltr;
}
