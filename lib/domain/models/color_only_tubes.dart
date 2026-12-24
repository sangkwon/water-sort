import 'package:material_ui/material_ui.dart';
import 'package:watersort/domain/models/tube.dart';

/// Colour-only tubes (#140): an empty tube that takes water of one colour only.
/// The other empty tube, and those the player adds, take any colour.
///
/// The rule never changes during a game, so which tube it is and its colour are
/// all there is to remember. The tube may be emptied again; it stays as picky.
abstract final class ColorOnlyTubes {
  /// Which levels have one. Changing these leaves other levels and games
  /// already saved as they are.
  static const int firstLevel = 26;
  static const Set<int> lastDigits = {6};

  /// Never picked: purple and magenta look alike and both have a moon icon.
  static const List<Color> excludedColors = [Color(0xFF8E24AA), Color(0xFFAD1457)];

  static bool appliesTo(int levelNumber) =>
      levelNumber >= firstLevel && lastDigits.contains(levelNumber % 10);

  /// Whether tube [index] takes [color] as far as this rule goes. [onlyColors]
  /// maps each colour-only tube to its colour.
  static bool accepts(int index, Color color, Map<int, Color> onlyColors) {
    final only = onlyColors[index];
    return only == null || only == color;
  }

  /// A list rather than a map with int keys, which a JSON backup can't hold.
  static List<Map<String, int>> toSaved(Map<int, Color> onlyColors) => [
        for (final e in onlyColors.entries) {'tube': e.key, 'color': e.value.toARGB32()},
      ];

  /// Reads a saved list; saves from before #140 have none. [start] is the board
  /// before the first move, where a colour-only tube is always empty. An entry
  /// that doesn't fit the boards is dropped, so a damaged save still opens.
  static Map<int, Color> fromSaved(Object? raw, List<Tube> tubes, {required List<Tube> start}) {
    if (raw is! List) return const {};
    final onlyColors = <int, Color>{};
    for (final entry in raw) {
      if (entry is! Map) return const {};
      final tube = entry['tube'];
      final value = entry['color'];
      if (tube is! int || tube < 0 || tube >= tubes.length || value is! int) return const {};
      if (tube >= start.length || !start[tube].isEmpty) return const {};
      final color = Color(value);
      if (tubes[tube].colors.any((c) => c != color)) return const {};
      if (!tubes.any((t) => t.colors.contains(color))) return const {};
      onlyColors[tube] = color;
    }
    return onlyColors;
  }
}
