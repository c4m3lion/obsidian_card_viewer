import 'package:flutter/material.dart';

class AppColors {
  AppColors._();

  // Primary seed — calm teal-slate
  static const Color seed = Color(0xFF5C7D7E);

  // Light mode
  static const Color lightBackground = Color(0xFFF5F5F0);
  static const Color lightSurface = Color(0xFFFFFFFF);
  static const Color lightCardBg = Color(0xFFFFFFFF);

  // Dark mode
  static const Color darkBackground = Color(0xFF1C1C24);
  static const Color darkSurface = Color(0xFF26262F);
  static const Color darkCardBg = Color(0xFF2B2B38);

  // Card accent colors for visual variety (Google Keep style)
  static const List<Color> lightCardAccents = [
    Color(0xFFFFFFFF),
    Color(0xFFF0F4F0),
    Color(0xFFF4F0F4),
    Color(0xFFF0F4F8),
    Color(0xFFF8F4EE),
    Color(0xFFEEF4F0),
  ];

  static const List<Color> darkCardAccents = [
    Color(0xFF2B2B38),
    Color(0xFF2A3030),
    Color(0xFF2E2A38),
    Color(0xFF252B38),
    Color(0xFF332E28),
    Color(0xFF283330),
  ];
}
