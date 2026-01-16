// app_colors.dart
// Modern, accessible color system following Material Design 3
import 'package:flutter/material.dart';

/// AppColors.
class AppColors {
  // Primary Colors
  static const Color primary = Color(0xFF7644FB); // Brand purple
  static const Color primaryDark = Color(0xFF5B2FEA);
  static const Color primarySoft = Color(0xFFF1ECFF); // Soft purple for backgrounds
  static const Color onPrimary = Colors.white;
  static const Color primaryContainer = Color(0xFFE4D9FF);
  static const Color onPrimaryContainer = Color(0xFF1F1144);
  
  // Secondary Colors
  static const Color secondary = Color(0xFF80FEE7); // Brand mint
  static const Color onSecondary = Color(0xFF0F172A);
  static const Color secondaryContainer = Color(0xFFE6FFFB);
  
  // Tertiary Colors
  static const Color tertiary = Color(0xFF4F2DCB);
  static const Color onTertiary = Colors.white;
  
  // Status Colors
  static const Color success = Color(0xFF16A34A);
  static const Color onSuccess = Colors.white;
  static const Color error = Color(0xFFDC2626);
  static const Color onError = Colors.white;
  static const Color warning = Color(0xFFD97706);
  static const Color info = Color(0xFF0284C7);
  
  // Surface Colors
  static const Color surface = Color(0xFFFFFFFF);
  static const Color onSurface = Color(0xFF1E293B);
  static const Color surfaceVariant = Color(0xFFF1F5F9);
  static const Color onSurfaceVariant = Color(0xFF475569);
  
  // Background Colors
  static const Color background = Color(0xFFF8FAFC);
  static const Color onBackground = Color(0xFF0F172A);
  
  // Neutral Colors
  static const Color outline = Color(0xFFE2E8F0);
  static const Color outlineVariant = Color(0xFFCBD5E1);
  static const Color neutralButton = Color(0xFFE5E7EB);
  
  // Text Colors
  static const Color textPrimary = Color(0xFF0F172A);
  static const Color textSecondary = Color(0xFF475569);
  static const Color textTertiary = Color(0xFF94A3B8);
  
  // Card Colors
  static const Color cardBackground = surface;
  static const Color cardForeground = onSurface;
  
  // Shadow
  static const Color shadow = Color(0x1A0F172A);
  
  // Semantic / utility
  static const Color chipBackground = primarySoft;
  static const Color chipBorder = primaryContainer;
  
  // Gradients
  static const Gradient primaryGradient = LinearGradient(
    colors: [primary, primaryDark],
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
  );
  
  // Background Gradients
  static const Gradient subtleBackground = LinearGradient(
    colors: [Color(0xFFFFFFFF), Color(0xFFF8FAFC)],
    begin: Alignment.topCenter,
    end: Alignment.bottomCenter,
  );
}
