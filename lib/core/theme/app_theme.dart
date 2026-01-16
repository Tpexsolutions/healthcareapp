/// lib\core\theme\app_theme.dart
///
/// Auto-generated documentation comments.
import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:tpex_healthcare/core/constants/app_colors.dart';

// AppTheme defines the global look and feel of the app.
//
// This is connected in main.dart as: theme: AppTheme.lightTheme
//
// It centralizes:
// - Colors (using AppColors)
// - Text styles (font sizes/weights)
// - Default styling for inputs, buttons, cards, and app bars
class AppTheme {
  static const Color primaryColor = AppColors.primary;
  static const Color secondaryColor = AppColors.secondary;
  static const Color errorColor = AppColors.error;
  static const Color backgroundColor = AppColors.background;
  static const Color surfaceColor = AppColors.surface;
  static const Color onPrimaryColor = AppColors.onPrimary;
  static const Color onSecondaryColor = AppColors.onSecondary;
  static const Color onBackgroundColor = AppColors.onBackground;
  static const Color onSurfaceColor = AppColors.onSurface;
  static const Color onErrorColor = AppColors.onError;
  static const Color disabledColor = AppColors.outline;
  static const Color hintColor = AppColors.textTertiary;
  static const Color borderColor = AppColors.outline;

  static const String fontFamily = 'Inter';

  // Text styles used throughout the app.
  static TextTheme get textTheme => GoogleFonts.interTextTheme(
    TextTheme(
      displayLarge: TextStyle(
        fontSize: 32,
        fontWeight: FontWeight.bold,
        color: onBackgroundColor,
      ),
      displayMedium: TextStyle(
        fontSize: 28,
        fontWeight: FontWeight.bold,
        color: onBackgroundColor,
      ),
      headlineMedium: TextStyle(
        fontSize: 24,
        fontWeight: FontWeight.w600,
        color: onBackgroundColor,
      ),
      titleLarge: TextStyle(
        fontSize: 20,
        fontWeight: FontWeight.w600,
        color: onBackgroundColor,
      ),
      bodyLarge: TextStyle(
        fontSize: 16,
        color: onBackgroundColor,
      ),
      bodyMedium: TextStyle(
        fontSize: 14,
        color: onBackgroundColor,
      ),
      labelLarge: TextStyle(
        fontSize: 14,
        fontWeight: FontWeight.w600,
        color: onBackgroundColor,
      ),
    ),
  );

  // Default styling for TextFormField/TextField.
  static InputDecorationTheme inputDecorationTheme = InputDecorationTheme(
    filled: true,
    fillColor: Colors.white,
    floatingLabelBehavior: FloatingLabelBehavior.always,
    contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
    border: OutlineInputBorder(
      borderRadius: BorderRadius.circular(8),
      borderSide: const BorderSide(color: borderColor),
    ),
    enabledBorder: OutlineInputBorder(
      borderRadius: BorderRadius.circular(8),
      borderSide: const BorderSide(color: borderColor),
    ),
    focusedBorder: OutlineInputBorder(
      borderRadius: BorderRadius.circular(8),
      borderSide: const BorderSide(color: primaryColor, width: 1.5),
    ),
    errorBorder: OutlineInputBorder(
      borderRadius: BorderRadius.circular(8),
      borderSide: const BorderSide(color: errorColor),
    ),
    focusedErrorBorder: OutlineInputBorder(
      borderRadius: BorderRadius.circular(8),
      borderSide: const BorderSide(color: errorColor, width: 1.5),
    ),
    hintStyle: const TextStyle(color: Colors.transparent),
    errorStyle: const TextStyle(color: errorColor, fontSize: 12),
  );

  // Default styling for ElevatedButton.
  static ElevatedButtonThemeData elevatedButtonTheme = ElevatedButtonThemeData(
    style: ElevatedButton.styleFrom(
      backgroundColor: primaryColor,
      foregroundColor: onPrimaryColor,
      padding: const EdgeInsets.symmetric(vertical: 16, horizontal: 24),
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(8),
      ),
      textStyle: const TextStyle(
        fontSize: 16,
        fontWeight: FontWeight.w600,
      ),
      elevation: 0,
    ),
  );

  // Default styling for Card widgets.
  static final CardThemeData cardTheme = CardThemeData(
    elevation: 1,
    shape: RoundedRectangleBorder(
      borderRadius: BorderRadius.circular(12),
      side: const BorderSide(color: borderColor, width: 0.5),
    ),
    margin: EdgeInsets.zero,
  );

  // Default styling for AppBar.
  static AppBarTheme appBarTheme = AppBarTheme(
    backgroundColor: Colors.white,
    elevation: 0,
    centerTitle: true,
    iconTheme: IconThemeData(color: onBackgroundColor),
    titleTextStyle: GoogleFonts.inter(
      color: onBackgroundColor,
      fontSize: 20,
      fontWeight: FontWeight.w600,
    ),
  );

  static final TimePickerThemeData timePickerTheme = TimePickerThemeData(
    backgroundColor: Colors.white,
    shape: RoundedRectangleBorder(
      borderRadius: BorderRadius.circular(24),
    ),
    dialBackgroundColor: AppColors.surfaceVariant,
    dialHandColor: primaryColor,
    dialTextColor: onBackgroundColor,
    dialTextStyle: GoogleFonts.inter(
      fontSize: 14,
      fontWeight: FontWeight.w600,
      color: onBackgroundColor,
    ),
    hourMinuteTextStyle: GoogleFonts.inter(
      fontSize: 44,
      fontWeight: FontWeight.w800,
    ),
    hourMinuteTextColor: onBackgroundColor,
    hourMinuteColor: AppColors.surfaceVariant,
    dayPeriodTextColor: onBackgroundColor,
    dayPeriodColor: AppColors.surfaceVariant,
    dayPeriodBorderSide: const BorderSide(color: borderColor),
    helpTextStyle: GoogleFonts.inter(
      fontSize: 14,
      fontWeight: FontWeight.w600,
      color: AppColors.textSecondary,
    ),
    entryModeIconColor: AppColors.textSecondary,
    cancelButtonStyle: TextButton.styleFrom(
      foregroundColor: AppColors.textSecondary,
      textStyle: GoogleFonts.inter(
        fontSize: 14,
        fontWeight: FontWeight.w700,
      ),
    ),
    confirmButtonStyle: TextButton.styleFrom(
      foregroundColor: primaryColor,
      textStyle: GoogleFonts.inter(
        fontSize: 14,
        fontWeight: FontWeight.w800,
      ),
    ),
  );

  // The main ThemeData used by the app.
  static ThemeData get lightTheme {
    /// ThemeData.
    return ThemeData(
      useMaterial3: true,
      colorScheme: ColorScheme.light(
        primary: primaryColor,
        secondary: secondaryColor,
        error: errorColor,
        background: backgroundColor,
        surface: surfaceColor,
        onPrimary: onPrimaryColor,
        onSecondary: onSecondaryColor,
        onBackground: onBackgroundColor,
        onSurface: onSurfaceColor,
        onError: onErrorColor,
      ),
      fontFamily: fontFamily,
      textTheme: textTheme,
      inputDecorationTheme: inputDecorationTheme,
      elevatedButtonTheme: elevatedButtonTheme,
      cardTheme: cardTheme,
      appBarTheme: appBarTheme,
      scaffoldBackgroundColor: backgroundColor,
      disabledColor: disabledColor,
      hintColor: hintColor,
      dividerColor: borderColor,
      iconTheme: IconThemeData(color: onBackgroundColor),
      timePickerTheme: timePickerTheme,
      tabBarTheme: const TabBarThemeData(
        labelColor: primaryColor,
        unselectedLabelColor: hintColor,
        indicator: UnderlineTabIndicator(
          borderSide: BorderSide(width: 2, color: primaryColor),
        ),
      ),
    );
  }
}
