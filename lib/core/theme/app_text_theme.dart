import 'package:flutter/material.dart';

class AppTextTheme {
  static const TextTheme textTheme = TextTheme(
    displayLarge: TextStyle(fontSize: 28, fontWeight: FontWeight.w700, height: 34 / 28),
    titleLarge: TextStyle(fontSize: 22, fontWeight: FontWeight.w700, height: 28 / 22),
    titleMedium: TextStyle(fontSize: 18, fontWeight: FontWeight.w600, height: 24 / 18),
    titleSmall: TextStyle(fontSize: 15, fontWeight: FontWeight.w600, height: 20 / 15),
    bodyLarge: TextStyle(fontSize: 15, fontWeight: FontWeight.w400, height: 22 / 15),
    bodyMedium: TextStyle(fontSize: 13, fontWeight: FontWeight.w400, height: 18 / 13),
    bodySmall: TextStyle(fontSize: 12, fontWeight: FontWeight.w400, height: 16 / 12),
    labelMedium: TextStyle(fontSize: 11, fontWeight: FontWeight.w500, height: 14 / 11),
    labelSmall: TextStyle(fontSize: 10, fontWeight: FontWeight.w400, height: 13 / 10),
  );
}
