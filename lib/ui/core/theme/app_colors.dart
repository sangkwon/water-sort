import 'dart:math';

import 'package:material_ui/material_ui.dart';

/// The app's single colour scheme: the light "Cafe" look (#75 removed the
/// other theme packs and the Customization screen).
class AppColors {
  AppColors._();

  static const Color accent = Color(0xFF6CC04A);
  static const Color primary = accent;

  /// Darker shade of [accent] used for the 3D button lip.
  static const Color accentDark = Color(0xFF4E9A35);

  /// Text/icon colour drawn on top of an [accent] fill.
  static const Color onAccent = Color(0xFFFFFFFF);

  /// Screen background.
  static const Color bg = Color(0xFFFBF3E4);

  /// Primary text colour.
  static const Color headingWhite = Color(0xFF5A3A1E);
  static const Color subtext = Color(0xFF9B7B5C);

  /// Dialog / popup background.
  static const Color dialogBg = Color(0xFFFFF8EC);

  /// Thin divider / outline colour.
  static const Color border = Color(0xFFE6CFA9);

  /// Slightly stronger outline for cards and chips.
  static const Color borderStrong = Color(0xFFD9BC92);

  /// Card and chip fill.
  static const Color card = Color(0xFFFFF9EE);

  /// Raised surface, a little darker than [card].
  static const Color surface = Color(0xFFF6EAD3);

  /// Wood tones for the cafe shelf.
  static const Color wood = Color(0xFFD7AE7E);
  static const Color woodDark = Color(0xFFB07F4F);

  /// Font family for all UI text.
  static const String font = 'Fredoka';

  static const List<Color> waterColors = [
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

  /// Icon colour per water colour: black on light liquids, white on dark ones.
  static final List<Color> waterIconColors = List.unmodifiable(List.generate(
    waterColors.length,
    (i) => waterColors[i].computeLuminance() > 0.5 ? Colors.black : Colors.white,
  ));

  static Color getIconColorForSlot(int index) {
    if (index >= 0 && index < waterIconColors.length) {
      return waterIconColors[index];
    }
    return Colors.white;
  }

  static Color getIconColorForColor(Color color) {
    final hex = color.toARGB32() & 0xFFFFFF;
    final index = waterColors.indexWhere((c) => (c.toARGB32() & 0xFFFFFF) == hex);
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
    final index = waterColors.indexWhere((c) => (c.toARGB32() & 0xFFFFFF) == hex);
    return getIconForSlot(index);
  }
}

const List<String> _holidayBackgroundAssets = [
  'assets/images/1.webp',
  'assets/images/2.webp',
  'assets/images/3.webp',
  'assets/images/4.webp',
];

bool isHolidaySeason([DateTime? now]) {
  final d = now ?? DateTime.now();
  return (d.month == 12 && d.day >= 1) || (d.month == 1 && d.day <= 5);
}

/// One holiday background per app session, picked at random.
final String _sessionHolidayAsset =
    _holidayBackgroundAssets[Random().nextInt(_holidayBackgroundAssets.length)];

/// The background picture behind the home and game screens: a holiday image
/// while Holiday Mode is on, otherwise none.
ImageProvider? holidayBackgroundImage(bool isHolidayMode) =>
    isHolidayMode ? AssetImage(_sessionHolidayAsset) : null;
