import 'dart:math';

import 'package:material_ui/material_ui.dart';

import 'tube.dart';

@immutable
class GameLevel {
  const GameLevel({
    required this.levelNumber,
    required this.tubes,
    this.totalMoves = 0,
    required this.optimalMoves,
  });

  final int levelNumber;
  final List<Tube> tubes;
  final int totalMoves;
  final int optimalMoves;

  int get colorCount =>
      tubes.expand((t) => t.colors).toSet().length;

  int get tubeCount => tubes.length;

  bool get isComplete => tubes.every((t) => t.isSolved || t.isEmpty);

  /// Stars for [moves], less one for 1-2 hints and two for 3 or more (#110).
  /// Adding an empty tube leaves one star whatever else happened (#114).
  /// A finished level always gets at least one.
  int calculateStars(int moves, {int hintsUsed = 0, int extraTubesAdded = 0}) {
    if (extraTubesAdded > 0) return 1;
    final int stars;
    if (moves <= optimalMoves) {
      stars = 3;
    } else if (moves <= (optimalMoves * 1.3).round()) {
      stars = 2;
    } else {
      stars = 1;
    }
    final penalty = hintsUsed >= 3 ? 2 : (hintsUsed >= 1 ? 1 : 0);
    return max(1, stars - penalty);
  }



  GameLevel copyWith({
    int? levelNumber,
    List<Tube>? tubes,
    int? totalMoves,
    int? optimalMoves,
  }) {
    return GameLevel(
      levelNumber: levelNumber ?? this.levelNumber,
      tubes: tubes ?? this.tubes,
      totalMoves: totalMoves ?? this.totalMoves,
      optimalMoves: optimalMoves ?? this.optimalMoves,
    );
  }
}
