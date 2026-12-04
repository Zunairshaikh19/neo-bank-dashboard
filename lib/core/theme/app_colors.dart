import 'package:flutter/material.dart';

/// Brand palette for the Nova neo-bank UI.
class AppColors {
  AppColors._();

  static const primary = Color(0xFF5B5BF7);
  static const primaryDark = Color(0xFF3A3AD6);
  static const accent = Color(0xFF22D3A6);
  static const warning = Color(0xFFFFB547);
  static const danger = Color(0xFFFF5C7A);

  // Light surfaces
  static const lightBackground = Color(0xFFF5F6FB);
  static const lightSurface = Colors.white;
  static const lightText = Color(0xFF14142B);
  static const lightMuted = Color(0xFF6E7191);

  // Dark surfaces
  static const darkBackground = Color(0xFF0E0F1A);
  static const darkSurface = Color(0xFF1A1B2B);
  static const darkText = Color(0xFFF2F2F7);
  static const darkMuted = Color(0xFF9A9BB5);

  static const balanceGradient = LinearGradient(
    colors: [Color(0xFF6A5AF9), Color(0xFF3A3AD6), Color(0xFF1FB5C9)],
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
  );

  /// Colors used for spending categories (charts, chips, icons).
  static const categoryPalette = <Color>[
    Color(0xFF5B5BF7),
    Color(0xFF22D3A6),
    Color(0xFFFFB547),
    Color(0xFFFF5C7A),
    Color(0xFF38BDF8),
    Color(0xFFA78BFA),
  ];
}
