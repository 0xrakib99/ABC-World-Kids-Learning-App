import 'package:flutter/material.dart';

class AppColors {
  static const primary = Color(0xFF8B5CF6);
  static const secondary = Color(0xFFFFD93D);
  static const background = Color(0xFFFFF9F0);
  static const pink = Color(0xFFFF8FAB);
  static const blue = Color(0xFF60C5F1);
  static const green = Color(0xFF6BCB77);
  static const text = Color(0xFF34304A);
  static const orange = Color(0xFFFF9F45);
  static const teal = Color(0xFF2EC4B6);
  static const red = Color(0xFFFF6B6B);

  static const letterPalette = <Color>[
    primary,
    pink,
    blue,
    green,
    orange,
    teal,
    red,
    Color(0xFFF4A261),
  ];
  static Color forIndex(int i) => letterPalette[i % letterPalette.length];
}
