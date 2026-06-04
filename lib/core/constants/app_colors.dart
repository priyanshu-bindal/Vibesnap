import 'package:flutter/material.dart';

class AppColors {
  // Light Mode Palette
  static const Color brandPurple = Color(0xFF6C63FF);
  static const Color coralAccent = Color(0xFFFF6584);
  static const Color inkDark = Color(0xFF1A1A2E);
  static const Color inkMid = Color(0xFF3A3A5C);
  static const Color mutedGray = Color(0xFF888888);
  static const Color surfaceGray = Color(0xFFF5F5F7);
  static const Color white = Color(0xFFFFFFFF);

  // Dark Mode Palette
  static const Color brandPurpleDark = Color(0xFF8B83FF);
  static const Color coralAccentDark = Color(0xFFFF7A96);
  static const Color textPrimaryDark = Color(0xFFF5F5F7);
  static const Color textSecondaryDark = Color(0xFFABABC4);
  static const Color surfaceDark = Color(0xFF1C1C1E);
  static const Color cardDark = Color(0xFF2C2C2E);

  // Semantic Colors
  static const Color success = Color(0xFF34C759);
  static const Color warning = Color(0xFFFF9500);
  static const Color error = Color(0xFFFF3B30);
  static const Color info = Color(0xFF007AFF);

  // Story Ring Gradients
  static const List<Color> storyRingUnviewed = [
    Color(0xFFF09433),
    Color(0xFFE6683C),
    Color(0xFFDC2743),
    Color(0xFFCC2366),
    Color(0xFFBC1888),
  ];
  
  static const Color storyRingViewed = Color(0xFFC7C7CC);
}
