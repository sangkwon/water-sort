import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';
import 'app_colors.dart';

class AppTheme {
  AppTheme._();

  /// Status bar style for the active theme pack: dark icons on the light
  /// Cafe theme, light icons on the dark themes.
  static SystemUiOverlayStyle get systemOverlayStyle => SystemUiOverlayStyle(
    statusBarColor: Colors.transparent,
    statusBarIconBrightness:
        AppColors.isLight ? Brightness.dark : Brightness.light,
    statusBarBrightness: AppColors.isLight ? Brightness.light : Brightness.dark,
  );

  static ThemeData get dark => ThemeData(
    brightness: AppColors.isLight ? Brightness.light : Brightness.dark,
    colorScheme: AppColors.isLight
        ? ColorScheme.light(
            primary: AppColors.accent,
            onPrimary: AppColors.onAccent,
            secondary: AppColors.accent,
            surface: AppColors.dialogBg,
            onSurface: AppColors.headingWhite,
          )
        : null,
    scaffoldBackgroundColor: AppColors.bg, // Deep Off-Black (#121212)
    fontFamily: AppColors.font, // Set default fallback font family globally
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
        fontSize: 26,
        fontWeight: FontWeight.w900,
        color: AppColors.headingWhite, // Solid White (#FFFFFF)
        letterSpacing: 1.0,
      ),
      iconTheme: IconThemeData(color: AppColors.headingWhite),
    ),
    dividerTheme: DividerThemeData(
      color: AppColors.gridLines, // Faint Charcoal (#222222)
      thickness: 1,
    ),
    textTheme: TextTheme(
      // All headings in all caps, high-impact condensed sans-serif (Bebas Neue)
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
      // Body Text & Buttons using BebasNeue
      bodyLarge: TextStyle(
        fontFamily: AppColors.font,
        color: AppColors.headingWhite,
        fontWeight: FontWeight.w500,
      ),
      bodyMedium: TextStyle(
        fontFamily: AppColors.font,
        color: AppColors.subtext, // Muted Gray (#808080)
        fontWeight: FontWeight.normal,
      ),
      labelLarge: TextStyle(
        fontFamily: AppColors.font,
        color: AppColors.headingWhite,
        fontWeight: FontWeight.bold,
      ),
    ),
  );

  static ThemeData get light =>
      dark; // No light theme - same game aesthetic universally
}
