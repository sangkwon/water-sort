import 'package:material_ui/material_ui.dart';
import 'package:watersort/domain/models/tube.dart';

/// The long tube (#149): it stands three rows high, starts empty and takes one
/// colour only, like a colour-only tube (#140). All 12 cells of that colour go
/// into it and nothing comes out again.
///
/// Its size tells it apart from every other tube, and its colour is kept with
/// the colour-only tubes, so a saved game needs nothing more.
///
/// It comes last in the level, before tubes the player adds: the first tube is
/// always an ordinary one. Only the board draws it on the left.
abstract final class LongTube {
  /// Which levels have one. Changing these leaves other levels and games
  /// already saved as they are.
  static const int firstLevel = 29;
  static const Set<int> lastDigits = {9};

  static const int rows = 3;
  static const int cellsPerRow = 4;
  static const int capacity = rows * cellsPerRow;

  /// Colours in such a level. With the long one taking three tubes' worth of
  /// water, they fill the 12 ordinary tubes: 15 places on the board, always.
  static const int colorCount = 10;

  static bool appliesTo(int levelNumber) =>
      levelNumber >= firstLevel && lastDigits.contains(levelNumber % 10);

  static bool isLong(Tube tube) => tube.capacity == capacity;

  /// The colour that belongs in the long tube, or null without one.
  static Color? colorIn(List<Tube> tubes, Map<int, Color> onlyColors) {
    for (final e in onlyColors.entries) {
      if (e.key < tubes.length && isLong(tubes[e.key])) return e.value;
    }
    return null;
  }

  /// Whether [tube] is finished, with [longColor] from [colorIn]. An ordinary
  /// tube full of that colour is not: its water still has to go into the long
  /// one, so it must not be capped.
  static bool isCompleted(Tube tube, Color? longColor) =>
      tube.isSolved && (longColor == null || isLong(tube) || tube.topColor != longColor);
}
