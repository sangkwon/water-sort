import 'package:watersort/domain/models/tube.dart';

/// Ice tubes (#138): a tube that starts frozen can't be poured from or into.
/// Its colours are visible. Completing any other tube melts it.
///
/// A completed tube stays completed until it is undone, so whether the ice is
/// still there follows from the board alone. Only which tubes started frozen
/// has to be remembered: undo, restart and a saved game then come out right.
abstract final class IceTubes {
  /// Which levels have ice. Changing these leaves other levels and games
  /// already saved as they are.
  static const int firstLevel = 17;
  static const Set<int> lastDigits = {7};

  /// Tubes that start frozen in [levelNumber], all melting together. 0 without
  /// ice. More than one makes far fewer deals solvable (#135).
  static int countFor(int levelNumber) => appliesTo(levelNumber) ? 1 : 0;

  static bool appliesTo(int levelNumber) =>
      levelNumber >= firstLevel && lastDigits.contains(levelNumber % 10);

  /// Whether tube [index] of [tubes] is frozen now, given the tubes that
  /// started frozen.
  static bool isFrozen(int index, List<Tube> tubes, Set<int> iceTubes) =>
      iceTubes.contains(index) && !tubes.any((t) => t.isSolved);

  /// Reads a saved list; saves from before #138 have none.
  static Set<int> fromSaved(Object? raw, List<Tube> tubes) {
    if (raw is! List || raw.any((i) => i is! int || i < 0 || i >= tubes.length)) {
      return const {};
    }
    return raw.cast<int>().toSet();
  }
}
