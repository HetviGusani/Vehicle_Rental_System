import 'package:flutter/material.dart';

class AppColors {
  // Primary Shades (Dark to Light)
  static const Color darkBlue = Color(0xFF0D1B5E);
  static const Color navyBlue = Color(0xFF0E2F6D);
  static const Color deepBlue = Color(0xFF0B3E66);
  static const Color steelBlue = Color(0xFF135F7A);
  static const Color oceanBlue = Color(0xFF167A8F);
  static const Color tealBlue = Color(0xFF1A839B);
  static const Color skyBlue = Color(0xFF166B91);
  static const Color royalBlue = Color(0xFF0F4C81);
  static const Color cyanBlue = Color(0xFF1783A6);
  static const Color lightTeal = Color(0xFF1FA2B8);

  // Main Theme Colors
  static const Color primary = royalBlue;
  static const Color secondary = tealBlue;
  static const Color accent = lightTeal;

  // Backgrounds
  static const Color scaffoldBg = Color(0xFFF5F7FA);
  static const Color cardBg = Colors.white;

  // Text Colors
  static const Color textPrimary = Color(0xFF0D1B5E);
  static const Color textSecondary = Color(0xFF5A6B7B);
  static const Color textLight = Colors.white;

  // Gradient (from your palette)
  static const LinearGradient mainGradient = LinearGradient(
    colors: [
      darkBlue,
      deepBlue,
      steelBlue,
      oceanBlue,
      tealBlue,
      lightTeal,
    ],
    begin: Alignment.centerLeft,
    end: Alignment.centerRight,
  );
}