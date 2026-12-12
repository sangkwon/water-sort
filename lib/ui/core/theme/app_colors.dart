import 'dart:io';
import 'dart:math';

import 'package:material_ui/material_ui.dart';

enum ThemePack {
  cafe,
  midnight,
  cyberpunk,
  forest,
  space,
  retro,
  sunset,
  neon,
  ocean,
  volcano,
  aurora,
  lavender,
  desert,
  glitch,
  sakura,
  monochrome,
  aquamarine,
  solar,
  christmas,
}

class AppColors {
  AppColors._();

  static ThemePack _activeTheme = ThemePack.cafe;

  static ThemePack get activeTheme => _activeTheme;

  static void setTheme(ThemePack theme) {
    _activeTheme = theme;
  }

  static Color get primary => accent;
  static Color get accent {
    switch (_activeTheme) {
      case ThemePack.cafe: return const Color(0xFF6CC04A);
      case ThemePack.midnight: return const Color(0xFF86EF4D);
      case ThemePack.cyberpunk: return const Color(0xFFFF007F);
      case ThemePack.forest: return const Color(0xFF50C878);
      case ThemePack.space: return const Color(0xFFBD93F9);
      case ThemePack.retro: return const Color(0xFFFFB86C);
      case ThemePack.sunset: return const Color(0xFFF9844A);
      case ThemePack.neon: return const Color(0xFF39FF14);
      case ThemePack.ocean: return const Color(0xFF00D2FF);
      case ThemePack.volcano: return const Color(0xFFFF4500);
      case ThemePack.aurora: return const Color(0xFF00FFCC);
      case ThemePack.lavender: return const Color(0xFFE0B0FF);
      case ThemePack.desert: return const Color(0xFFE6C229);
      case ThemePack.glitch: return const Color(0xFF00FF00);
      case ThemePack.sakura: return const Color(0xFFFFB7C5);
      case ThemePack.monochrome: return const Color(0xFFE0E0E0);
      case ThemePack.aquamarine: return const Color(0xFF7FFFD4);
      case ThemePack.solar: return const Color(0xFFFFCC00);
      case ThemePack.christmas: return const Color(0xFFFFD166);
    }
  }

  /// True for the light "cafe" theme. Every other pack is dark.
  static bool get isLight => _activeTheme == ThemePack.cafe;

  /// Primary text colour on the background (white on dark packs).
  static Color get headingWhite =>
      isLight ? const Color(0xFF5A3A1E) : const Color(0xFFFFFFFF);
  static Color get subtext =>
      isLight ? const Color(0xFF9B7B5C) : const Color(0xFF808080);

  /// Darker shade of [accent] used for the 3D button lip.
  static Color get accentDark => isLight
      ? const Color(0xFF4E9A35)
      : Color.lerp(accent, Colors.black, 0.35)!;

  /// Text/icon colour drawn on top of an [accent] fill.
  static Color get onAccent =>
      isLight ? const Color(0xFFFFFFFF) : const Color(0xFF121212);

  /// Dialog / popup background.
  static Color get dialogBg =>
      isLight ? const Color(0xFFFFF8EC) : const Color(0xFF181818);

  /// Bottom sheet background.
  static Color get sheetBg =>
      isLight ? const Color(0xFFFFF8EC) : const Color(0xFF141418);

  /// Thin divider / outline colour.
  static Color get border =>
      isLight ? const Color(0xFFE6CFA9) : const Color(0xFF222222);

  /// Slightly stronger outline for cards and chips.
  static Color get borderStrong =>
      isLight ? const Color(0xFFD9BC92) : const Color(0xFF282834);

  /// Fill for small chips / pill buttons / icon buttons.
  static Color get chip =>
      isLight ? const Color(0xFFFFF9EE) : const Color(0xFF1A1A22);

  /// Maps a hard-coded dark-theme neutral (surface, border, grey text) to its
  /// cafe equivalent. Dark packs get [dark] back unchanged.
  static Color themed(Color dark) {
    if (!isLight) return dark;
    final l = HSLColor.fromColor(dark).lightness;
    if (l < 0.105) return const Color(0xFFFFF9EE); // card
    if (l < 0.15) return const Color(0xFFF6EAD3); // raised surface
    if (l < 0.32) return border; // outline
    if (l < 0.65) return subtext; // muted text
    return headingWhite; // light text
  }

  /// Wood tones for the cafe shelf.
  static const Color wood = Color(0xFFD7AE7E);
  static const Color woodDark = Color(0xFFB07F4F);

  /// Font family for all UI text.
  static String get font => isLight ? 'Fredoka' : 'BebasNeue';

  /// Upper-cases [text] on the dark packs; the cafe theme keeps mixed case.
  static String caps(String text) => isLight ? text : text.toUpperCase();

  static Color get bg {
    switch (_activeTheme) {
      case ThemePack.cafe: return const Color(0xFFFBF3E4);
      case ThemePack.midnight: return const Color(0xFF121212);
      case ThemePack.cyberpunk: return const Color(0xFF0F0B1E);
      case ThemePack.forest: return const Color(0xFF0D140F);
      case ThemePack.space: return const Color(0xFF090A15);
      case ThemePack.retro: return const Color(0xFF17130E);
      case ThemePack.sunset: return const Color(0xFF1E0E25);
      case ThemePack.neon: return const Color(0xFF050505);
      case ThemePack.ocean: return const Color(0xFF0A192F);
      case ThemePack.volcano: return const Color(0xFF1A0A0A);
      case ThemePack.aurora: return const Color(0xFF0B1B1E);
      case ThemePack.lavender: return const Color(0xFF15101F);
      case ThemePack.desert: return const Color(0xFF221A0F);
      case ThemePack.glitch: return const Color(0xFF0D0208);
      case ThemePack.sakura: return const Color(0xFF261820);
      case ThemePack.monochrome: return const Color(0xFF1A1A1A);
      case ThemePack.aquamarine: return const Color(0xFF081C15);
      case ThemePack.solar: return const Color(0xFF200F00);
      case ThemePack.christmas: return const Color(0xFF0B101B);
    }
  }

  static Color get gridLines => border;

  static Color get darkBg => bg;
  static Color get darkSurface =>
      isLight ? const Color(0xFFF6EAD3) : const Color(0xFF16161C);
  static Color get darkCard =>
      isLight ? const Color(0xFFFFF9EE) : const Color(0xFF1C1C22);
  static Color get darkBorder => accent;

  static Color get lightBg => bg;
  static Color get lightSurface => darkSurface;
  static Color get lightCard => darkCard;
  static Color get lightBorder => accent;

  static const List<Color> defaultWaterColors = [
    Color(0xFFE53935),
    Color(0xFF1E88E5),
    Color(0xFF43A047),
    Color(0xFFFDD835),
    Color(0xFFFF8F00),
    Color(0xFF8E24AA),
    Color(0xFFEC407A),
    Color(0xFF00ACC1),
    Color(0xFFB39DDB),
    Color(0xFFFF7043),
    Color(0xFF5C6BC0),
    Color(0xFF009688),
    Color(0xFF8D6E63),
    Color(0xFFB71C1C),
    Color(0xFFAD1457),
    Color(0xFF9E9D24),
  ];

  static List<Color> _waterColors = List.of(defaultWaterColors);

  static List<Color> get waterColors => _waterColors;

  static void setWaterColors(List<Color> colors) {
    _waterColors = List.of(colors);
  }

  static const List<IconData> waterIcons = [
    Icons.favorite_rounded,
    Icons.water_drop_rounded,
    Icons.eco_rounded,
    Icons.wb_sunny_rounded,
    Icons.star_rounded,
    Icons.dark_mode_rounded,
    Icons.auto_awesome_rounded,
    Icons.ac_unit_rounded,
    Icons.palette_rounded,
    Icons.whatshot_rounded,
    Icons.cloud_rounded,
    Icons.diamond_rounded,
    Icons.cookie_rounded,
    Icons.bolt_rounded,
    Icons.nightlight_rounded,
    Icons.grass_rounded,
  ];

  static final List<Color> _defaultWaterIconColors = List.generate(
    defaultWaterColors.length,
    (i) => defaultWaterColors[i].computeLuminance() > 0.5 ? Colors.black : Colors.white,
  );

  static List<Color> _waterIconColors = List.of(_defaultWaterIconColors);

  static List<Color> get waterIconColors => _waterIconColors;

  static void setWaterIconColors(List<Color> colors) {
    _waterIconColors = List.of(colors);
  }

  static Color getIconColorForSlot(int index) {
    if (index >= 0 && index < _waterIconColors.length) {
      return _waterIconColors[index];
    }
    return Colors.white;
  }

  static Color getIconColorForColor(Color color) {
    final hex = color.toARGB32() & 0xFFFFFF;
    final index = _waterColors.indexWhere((c) => (c.toARGB32() & 0xFFFFFF) == hex);
    return getIconColorForSlot(index);
  }

  static IconData getIconForSlot(int index) {
    if (index >= 0 && index < waterIcons.length) {
      return waterIcons[index];
    }
    return Icons.brightness_1_rounded;
  }

  static IconData getIconForColor(Color color) {
    final hex = color.toARGB32() & 0xFFFFFF;
    final index = _waterColors.indexWhere((c) => (c.toARGB32() & 0xFFFFFF) == hex);
    return getIconForSlot(index);
  }
}

const List<String> holidayBackgroundAssets = [
  'asset:assets/images/1.webp',
  'asset:assets/images/2.webp',
  'asset:assets/images/3.webp',
  'asset:assets/images/4.webp',
];

bool isHolidaySeason([DateTime? now]) {
  final d = now ?? DateTime.now();
  return (d.month == 12 && d.day >= 1) || (d.month == 1 && d.day <= 5);
}

final String sessionHolidayAsset =
    holidayBackgroundAssets[Random().nextInt(holidayBackgroundAssets.length)];

String? effectiveBackgroundPath(
  String? customPath,
  bool isHolidayMode,
) {
  if (customPath != null && customPath.isNotEmpty) return customPath;
  return isHolidayMode ? sessionHolidayAsset : null;
}

ImageProvider? resolveBackgroundImage(String? path) {
  if (path == null || path.isEmpty) return null;
  if (path.startsWith('asset:')) {
    return AssetImage(path.substring(6));
  }
  final file = File(path);
  return file.existsSync() ? FileImage(file) : null;
}

