import 'package:flutter/material.dart';

class TrainingColors {
  TrainingColors._();

  static const Color primary = Color(0xFF1E3A8A);
  static const Color primaryDark = Color(0xFF172554);
  static const Color primaryContainer = Color(0xFF2E4EA8);
  static const Color onPrimary = Color(0xFFFFFFFF);

  static const Color accent = Color(0xFFC2410C);
  static const Color accentDark = Color(0xFF9A3412);
  static const Color accentSoft = Color(0xFFFFF4ED);
  static const Color onAccent = Color(0xFFFFFFFF);

  static const Color background = Color(0xFFEDF1F9);
  static const Color surface = Color(0xADFFFFFF);
  static const Color glassFill = Color(0xADFFFFFF);
  static const Color glassBorder = Color(0xE6FFFFFF);
  static const Color surfaceAlt = Color(0xFFEEF2F8);
  static const Color surfaceMuted = Color(0xFFE4EAF4);
  static const Color navySoft = Color(0xFFE8EEFB);

  static const Color textPrimary = Color(0xFF0F172A);
  static const Color textSecondary = Color(0xFF334155);
  static const Color textMuted = Color(0xFF98A2B3);

  static const Color success = Color(0xFF067647);
  static const Color successSoft = Color(0xFFE7F6EF);
  static const Color danger = Color(0xFFB42318);
  static const Color dangerSoft = Color(0xFFFEF3F2);
  static const Color rating = Color(0xFFB54708);
  static const Color divider = Color(0xFFE4E7EC);

  static const LinearGradient headerGradient = LinearGradient(
    begin: Alignment.topCenter,
    end: Alignment.bottomCenter,
    colors: [primary, primary],
  );

  static const LinearGradient accentGradient = LinearGradient(
    begin: Alignment.centerRight,
    end: Alignment.centerLeft,
    colors: [accent, accentDark],
  );

  static const List<BoxShadow> softShadow = [
    BoxShadow(
      color: Color(0x1F172554),
      blurRadius: 24,
      offset: Offset(0, 10),
    ),
  ];

  static const List<BoxShadow> cardShadow = [
    BoxShadow(
      color: Color(0x24172554),
      blurRadius: 32,
      offset: Offset(0, 14),
    ),
  ];

  static const List<BoxShadow> headerShadow = [
    BoxShadow(
      color: Color(0x24172554),
      blurRadius: 24,
      offset: Offset(0, 8),
    ),
  ];
}
