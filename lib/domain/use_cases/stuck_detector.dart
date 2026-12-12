import 'package:watersort/domain/models/game_level.dart';
import 'package:watersort/domain/models/tube.dart';

/// Detects a "stuck" board: the level isn't complete and no useful move is left.
///
/// A move is valid when the source has liquid and the target can receive its
/// top color. Moving a single-color tube as a whole into an empty tube is not
/// useful: it only swaps tube positions, so it doesn't count.
bool isLevelStuck(GameLevel level) {
  if (level.isComplete) return false;
  final tubes = level.tubes;
  for (int from = 0; from < tubes.length; from++) {
    for (int to = 0; to < tubes.length; to++) {
      if (from == to) continue;
      if (_isUsefulMove(tubes[from], tubes[to])) return false;
    }
  }
  return true;
}

bool _isUsefulMove(Tube from, Tube to) {
  final color = from.topColor;
  if (color == null || !to.canReceive(color)) return false;
  final isSingleColor = from.colors.every((c) => c == color);
  if (to.isEmpty && isSingleColor) return false;
  return true;
}
