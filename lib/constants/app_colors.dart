import 'package:flutter/material.dart';

class AppColors {
  // Primary Colors - Blue to Purple Gradient Theme (matching design)
  static const Color primaryBlue = Color(0xFF1565FF);      // Bright blue
  static const Color secondaryBlue = Color(0xFF4D9FFF);    // Light blue
  static const Color primaryPurple = Color(0xFF5B2BFF);    // Deep purple
  static const Color accentPurple = Color(0xFF7C3AFF);     // Vibrant purple
  static const Color primaryDarkBlue = Color(0xFF0D47A1);  // Dark blue

  // Legacy alias kept for backward compatibility
  static const Color primaryLightBlue = Color(0xFF4D9FFF);

  // Secondary Colors
  static const Color accentGreen = Color(0xFF4CAF50);
  static const Color accentOrange = Color(0xFFFF9800);
  static const Color accentRed = Color(0xFFE53935);

  // Neutral Colors
  static const Color white = Color(0xFFFFFFFF);
  static const Color black = Color(0xFF000000);
  static const Color darkGrey = Color(0xFF424242);
  static const Color mediumGrey = Color(0xFF757575);
  static const Color lightGrey = Color(0xFFE0E0E0);
  static const Color veryLightGrey = Color(0xFFF5F5F5);
  static const Color inputBackground = Color(0xFFF2F3F7);

  // Status Colors
  static const Color success = Color(0xFF4CAF50);
  static const Color error = Color(0xFFE53935);
  static const Color warning = Color(0xFFFFC107);
  static const Color info = Color(0xFF2196F3);

  // Gradient - Header: bright sky-blue top to royal blue bottom
  static const LinearGradient primaryGradient = LinearGradient(
    begin: Alignment.topCenter,
    end: Alignment.bottomCenter,
    colors: [Color(0xFF29B6F6), Color(0xFF1E4FFF)],
  );

  // Wave bottom gradient (blue to purple, shown below wave)
  static const LinearGradient waveGradient = LinearGradient(
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
    colors: [Color(0xFF1E4FFF), Color(0xFF5B2BFF)],
  );

  // Light background gradient (very subtle, for the form area)
  static const LinearGradient lightGradient = LinearGradient(
    begin: Alignment.topCenter,
    end: Alignment.bottomCenter,
    colors: [Color(0xFFE3F2FD), Color(0xFFFFFFFF)],
  );

  // Social icon colors
  static const Color twitterBlue = Color(0xFF1DA1F2);
  static const Color linkedinBlue = Color(0xFF0077B5);
  static const Color facebookBlue = Color(0xFF1877F2);
  static const Color googleRed = Color(0xFFDB4437);
}
