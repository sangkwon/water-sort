import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';
import 'package:watersort/ui/core/web_fonts/web_fonts.dart';
import 'app_colors.dart';

class AppTheme {
  AppTheme._();

  /// Status bar style: dark icons on the light background.
  static const SystemUiOverlayStyle systemOverlayStyle = SystemUiOverlayStyle(
    statusBarColor: Colors.transparent,
    statusBarIconBrightness: Brightness.dark,
    statusBarBrightness: Brightness.light,
  );

  static ThemeData get theme => ThemeData(
    brightness: Brightness.light,
    colorScheme: const ColorScheme.light(
      primary: AppColors.accent,
      onPrimary: AppColors.onAccent,
      secondary: AppColors.accent,
      surface: AppColors.dialogBg,
      onSurface: AppColors.headingWhite,
    ),
    scaffoldBackgroundColor: AppColors.bg,
    fontFamily: AppColors.font, // Set default fallback font family globally
    fontFamilyFallback: WebFonts.fallback,
    appBarTheme: AppBarTheme(
      backgroundColor: Colors.transparent,
      // A transparent AppBar would otherwise pick light icons (it guesses the
      // background is dark) and override the app-wide style, e.g. on the
      // Flutter license page.
      systemOverlayStyle: systemOverlayStyle,
      elevation: 0,
      centerTitle: true,
      titleTextStyle: TextStyle(
        fontFamily: AppColors.font,
        fontFamilyFallback: WebFonts.fallback,
        fontSize: 26,
        fontWeight: FontWeight.w900,
        color: AppColors.headingWhite,
        letterSpacing: 1.0,
      ),
      iconTheme: IconThemeData(color: AppColors.headingWhite),
    ),
    dividerTheme: DividerThemeData(
      color: AppColors.border,
      thickness: 1,
    ),
    textTheme: TextTheme(
      displayLarge: TextStyle(
        fontFamily: AppColors.font,
        color: AppColors.headingWhite,
        letterSpacing: -0.5,
      ),
      displayMedium: TextStyle(
        fontFamily: AppColors.font,
        color: AppColors.headingWhite,
        letterSpacing: -0.5,
      ),
      displaySmall: TextStyle(
        fontFamily: AppColors.font,
        color: AppColors.headingWhite,
        letterSpacing: -0.5,
      ),
      headlineLarge: TextStyle(
        fontFamily: AppColors.font,
        color: AppColors.headingWhite,
        letterSpacing: -0.5,
      ),
      headlineMedium: TextStyle(
        fontFamily: AppColors.font,
        color: AppColors.headingWhite,
        letterSpacing: -0.5,
      ),
      headlineSmall: TextStyle(
        fontFamily: AppColors.font,
        color: AppColors.headingWhite,
        letterSpacing: -0.5,
      ),
      titleLarge: TextStyle(
        fontFamily: AppColors.font,
        color: AppColors.headingWhite,
        letterSpacing: 0.5,
      ),
      titleMedium: TextStyle(
        fontFamily: AppColors.font,
        color: AppColors.headingWhite,
        letterSpacing: 0.5,
      ),
      bodyLarge: TextStyle(
        fontFamily: AppColors.font,
        color: AppColors.headingWhite,
        fontWeight: FontWeight.w500,
      ),
      bodyMedium: TextStyle(
        fontFamily: AppColors.font,
        color: AppColors.subtext,
        fontWeight: FontWeight.normal,
      ),
      labelLarge: TextStyle(
        fontFamily: AppColors.font,
        color: AppColors.headingWhite,
        fontWeight: FontWeight.bold,
      ),
    ),
  );
}
