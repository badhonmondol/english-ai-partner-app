import 'package:flutter/material.dart';

class AppColors {
  // Primary Background
  static const Color darkBg = Color(0xFF0D0D2B);
  static const Color darkBg2 = Color(0xFF12122E);
  static const Color cardBg = Color(0xFF1A1A3E);

  // Accent Colors (Default Violet)
  static const Color violetPrimary = Color(0xFF7C3AED);
  static const Color violetLight = Color(0xFFAB5CF7);
  static const Color violetGlow = Color(0x557C3AED);

  // Blue Variant
  static const Color bluePrimary = Color(0xFF2563EB);
  static const Color blueLight = Color(0xFF60A5FA);
  static const Color blueGlow = Color(0x552563EB);

  // Pink Variant
  static const Color pinkPrimary = Color(0xFFDB2777);
  static const Color pinkLight = Color(0xFFF472B6);
  static const Color pinkGlow = Color(0x55DB2777);

  // Text Colors
  static const Color textPrimary = Color(0xFFFFFFFF);
  static const Color textSecondary = Color(0xFFB0B0D0);
  static const Color textHint = Color(0xFF6060A0);

  // Status Colors
  static const Color success = Color(0xFF10B981);
  static const Color error = Color(0xFFEF4444);
  static const Color warning = Color(0xFFF59E0B);

  // Glass Effect
  static const Color glassBg = Color(0x1AFFFFFF);
  static const Color glassBorder = Color(0x33FFFFFF);

  // Call Screen
  static const Color callActive = Color(0xFF10B981);
  static const Color callEnd = Color(0xFFEF4444);
  static const Color listening = Color(0xFF3B82F6);
  static const Color speaking = Color(0xFF8B5CF6);

  // Gradient presets
  static const LinearGradient bgGradient = LinearGradient(
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
    colors: [Color(0xFF0D0D2B), Color(0xFF1A0533)],
  );

  static const LinearGradient violetGradient = LinearGradient(
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
    colors: [Color(0xFF7C3AED), Color(0xFFDB2777)],
  );

  static const LinearGradient blueGradient = LinearGradient(
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
    colors: [Color(0xFF2563EB), Color(0xFF7C3AED)],
  );

  static Map<String, Color> accentColors = {
    'violet': violetPrimary,
    'blue': bluePrimary,
    'pink': pinkPrimary,
  };
}
