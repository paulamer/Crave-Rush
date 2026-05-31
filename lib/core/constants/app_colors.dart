import 'package:flutter/material.dart';

abstract class AppColors {
  static const Color primary = Color(0xFFFF6B00);
  static const Color primaryDark = Color(0xFFCC5500);
  static const Color primaryLight = Color(0xFFFF8C38);

  static const Color background = Color(0xFF121212);
  static const Color surface = Color(0xFF1E1E1E);
  static const Color surfaceVariant = Color(0xFF2A2A2A);
  static const Color cardColor = Color(0xFF252525);

  static const Color textPrimary = Color(0xFFFFFFFF);
  static const Color textSecondary = Color(0xFFB0B0B0);
  static const Color textDisabled = Color(0xFF6B6B6B);
  static const Color textOnPrimary = Color(0xFFFFFFFF);

  static const Color success = Color(0xFF4CAF50);
  static const Color warning = Color(0xFFFFC107);
  static const Color error = Color(0xFFCF6679);
  static const Color info = Color(0xFF2196F3);

  static const Color divider = Color(0xFF2E2E2E);
  static const Color shimmerBase = Color(0xFF2A2A2A);
  static const Color shimmerHighlight = Color(0xFF3A3A3A);

  static const Color openBadge = Color(0xFF4CAF50);
  static const Color closedBadge = Color(0xFFCF6679);

  static const LinearGradient primaryGradient = LinearGradient(
    colors: [primary, primaryDark],
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
  );

  static const LinearGradient backgroundGradient = LinearGradient(
    colors: [Color(0xFF1A1A1A), background],
    begin: Alignment.topCenter,
    end: Alignment.bottomCenter,
  );
}

