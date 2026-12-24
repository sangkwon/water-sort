import 'dart:math';

import 'package:watersort/domain/models/tube.dart';

/// Hidden water (#137): the bottom cells of each tube start as `?` and show
/// their colour once they reach the top.
///
/// A cell can't be poured before it reaches the top, so the hidden cells of a
/// tube are always its lowest ones, and one count per tube describes them. The
/// counts only ever go down: a colour seen once stays visible after an undo or
/// a restart.
abstract final class HiddenWater {
  /// Which levels hide water. Changing these leaves the puzzles themselves and
  /// games already saved as they are.
  static const int firstLevel = 13;
  static const Set<int> lastDigits = {3, 8};

  /// From this level on two cells per tube are hidden instead of one. It comes
  /// before level 38, the first hidden level with only 2 empty tubes (#134), so
  /// the two don't get harder at once.
  static const int twoCellsFromLevel = 33;

  /// Cells hidden at the bottom of each tube of [levelNumber].
  static int cellsPerTube(int levelNumber) => levelNumber >= twoCellsFromLevel ? 2 : 1;

  static bool appliesTo(int levelNumber) =>
      levelNumber >= firstLevel && lastDigits.contains(levelNumber % 10);

  /// Hidden cells per tube of a fresh [levelNumber] board.
  static List<int> initial(int levelNumber, List<Tube> tubes) => appliesTo(levelNumber)
      ? reveal(tubes, List.filled(tubes.length, cellsPerTube(levelNumber)))
      : none(tubes);

  /// Hidden cells per tube of a fresh random puzzle with the option on (#143):
  /// one up to the Hard difficulty's 9 colours, two above that. None in the
  /// tubes that start [covered]: a cloth coming off shows everything (#139).
  static List<int> initialRandom(int colorCount, List<Tube> tubes,
          {Iterable<int> covered = const []}) =>
      reveal(tubes, [
        for (int i = 0; i < tubes.length; i++)
          covered.contains(i) ? 0 : (colorCount > 9 ? 2 : 1),
      ]);

  static List<int> none(List<Tube> tubes) => List.filled(tubes.length, 0);

  /// [hidden] after showing every cell in the top run of its tube.
  static List<int> reveal(List<Tube> tubes, List<int> hidden) =>
      [for (int i = 0; i < tubes.length; i++) min(hidden[i], _belowTopRun(tubes[i]))];

  static int _belowTopRun(Tube tube) {
    int below = tube.colors.length;
    while (below > 0 && tube.colors[below - 1] == tube.topColor) {
      below--;
    }
    return below;
  }

  /// Reads the counts of a saved game. A save without usable ones (made before
  /// #137, when every colour was visible) hides nothing.
  static List<int> fromSaved(Object? raw, List<Tube> tubes) {
    if (raw is! List || raw.length != tubes.length || raw.any((n) => n is! int || n < 0)) {
      return none(tubes);
    }
    return reveal(tubes, raw.cast<int>());
  }
}
