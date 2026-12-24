import 'package:material_ui/material_ui.dart';
import 'package:watersort/domain/models/tube.dart';

/// Covered tubes (#139): a tube that starts under a cloth hides its colours and
/// can't be poured from or into. The cloth shows one colour, and completing
/// that colour takes it off, showing everything in the tube at once.
///
/// Like ice (#138), whether the cloth is still on follows from the board alone,
/// so only which tubes started covered, and the colour of each cloth, is kept.
/// That colour is never inside the covered tube: it could not be completed.
abstract final class CoveredTubes {
  /// Which levels have a covered tube. Changing these leaves other levels and
  /// games already saved as they are.
  static const int firstLevel = 22;
  static const Set<int> lastDigits = {2};

  /// More than one covered tube makes far fewer deals solvable (#135).
  static bool appliesTo(int levelNumber) =>
      levelNumber >= firstLevel && lastDigits.contains(levelNumber % 10);

  /// Whether tube [index] of [tubes] is covered now. [covers] maps each tube
  /// that started covered to the colour on its cloth.
  static bool isCovered(int index, List<Tube> tubes, Map<int, Color> covers) {
    final key = covers[index];
    return key != null && !tubes.any((t) => t.isSolved && t.topColor == key);
  }

  /// A list rather than a map with int keys, which a JSON backup can't hold.
  static List<Map<String, int>> toSaved(Map<int, Color> covers) => [
        for (final e in covers.entries) {'tube': e.key, 'color': e.value.toARGB32()},
      ];

  /// Reads a saved list; saves from before #139 have none. A cloth that could
  /// never come off is dropped, so a damaged save can't lock a tube for good.
  static Map<int, Color> fromSaved(Object? raw, List<Tube> tubes) {
    if (raw is! List) return const {};
    final covers = <int, Color>{};
    for (final entry in raw) {
      if (entry is! Map) return const {};
      final tube = entry['tube'];
      final value = entry['color'];
      if (tube is! int || tube < 0 || tube >= tubes.length || value is! int) return const {};
      final color = Color(value);
      if (tubes[tube].colors.contains(color)) return const {};
      if (!tubes.any((t) => t.colors.contains(color))) return const {};
      covers[tube] = color;
    }
    return covers;
  }
}
