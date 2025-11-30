import 'package:flutter/material.dart';

/// App color palette for Krishna AI
class AppColors {
  AppColors._();

  // Primary Brand Colors (Derived from Logo)
  static const Color krishnaGreen = Color(0xFF049168); // Primary
  static const Color forestGreen = Color(0xFF47704C); // Secondary/Darker
  static const Color sacredOrange = Color(0xFFD75812); // Accent
  static const Color burntOrange = Color(0xFFCD5410); // Darker Accent

  // Base Colors
  static const Color midnightBlue = Color(
    0xFF0F172A,
  ); // Keep for dark mode contrast
  static const Color softCream = Color(0xFFFDFBF7); // Light mode background
  static const Color softGold = Color(0xFFFFD700); // Spiritual accent

  // Functional Colors
  static const Color primary = krishnaGreen;
  static const Color secondary = sacredOrange;
  static const Color tertiary = forestGreen;

  // Gradients
  static const LinearGradient primaryGradient = LinearGradient(
    colors: [krishnaGreen, forestGreen],
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
  );

  static const LinearGradient zenGradient = LinearGradient(
    colors: [midnightBlue, Color(0xFF1E3A2F)], // Midnight to Dark Green
    begin: Alignment.topCenter,
    end: Alignment.bottomCenter,
  );

  static const LinearGradient orangeGradient = LinearGradient(
    colors: [sacredOrange, burntOrange],
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
  );

  static const LinearGradient goldenGradient = LinearGradient(
    colors: [softGold, Color(0xFFD97706)],
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
  );

  // Utility Colors
  static const Color white = Colors.white;
  static const Color black = Colors.black;
  static const Color glassWhite = Color(0x1AFFFFFF);
  static const Color glassBlack = Color(0x1A000000);
  static const Color glassBorder = Color(0x0DFFFFFF);

  // Shadows
  static BoxShadow softShadow = BoxShadow(
    color: Colors.black.withValues(alpha: 0.05),
    blurRadius: 10,
    offset: const Offset(0, 4),
  );

  static BoxShadow glowShadow = BoxShadow(
    color: krishnaGreen.withValues(alpha: 0.3),
    blurRadius: 20,
    spreadRadius: 0,
  );

  // Legacy/Aliased Colors (Mapped to new palette)
  static const Color darkGreen = forestGreen;
  static const Color indigo =
      krishnaGreen; // Mapping indigo to primary green for compatibility
  static const Color deepPurple =
      sacredOrange; // Mapping purple to orange accent
  static const Color offWhite = softCream;

  // Grey Scale
  static const Color grey50 = Color(0xFFF9FAFB);
  static const Color grey100 = Color(0xFFF3F4F6);
  static const Color grey200 = Color(0xFFE5E7EB);
  static const Color grey300 = Color(0xFFD1D5DB);
  static const Color grey400 = Color(0xFF9CA3AF);
  static const Color grey500 = Color(0xFF6B7280);
  static const Color grey600 = Color(0xFF4B5563);
  static const Color grey700 = Color(0xFF374151);
  static const Color grey800 = Color(0xFF1F2937);
  static const Color grey900 = Color(0xFF111827);

  // Semantic Colors
  static const Color success = Color(0xFF059669);
  static const Color error = Color(0xFFDC2626);
  static const Color warning = sacredOrange;
  static const Color info = krishnaGreen;

  // Theme Specific
  static const Color backgroundLight = softCream;
  static const Color backgroundDark = midnightBlue;
  static const Color surfaceLight = white;
  static const Color surfaceDark = grey900;

  // Chat Specific
  static const Color userMessageBackground = krishnaGreen;
  static const Color aiMessageBackground = grey100;
  static const Color messageBorder = grey200;

  // Legacy Aliases
  static const Color peacockBlue = krishnaGreen;
  static const Color lotusGold = softGold;
  // sacredOrange is already defined above
  static const Color krishnaBlue = krishnaGreen;
}
