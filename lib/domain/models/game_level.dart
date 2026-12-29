import 'dart:math';

import 'package:material_ui/material_ui.dart';

import 'color_only_tubes.dart';
import 'covered_tubes.dart';
import 'ice_tubes.dart';
import 'long_tube.dart';
import 'tube.dart';

@immutable
class GameLevel {
  const GameLevel({
    required this.levelNumber,
    required this.tubes,
    this.totalMoves = 0,
    required this.optimalMoves,
    this.iceTubes = const {},
    this.covers = const {},
    this.onlyColors = const {},
  });

  final int levelNumber;
  final List<Tube> tubes;
  final int totalMoves;
  final int optimalMoves;

  /// Tubes that started frozen (#138), whether or not they have melted.
  final Set<int> iceTubes;

  /// Whether tube [index] is frozen now: it can't be poured from or into.
  bool isFrozen(int index) => IceTubes.isFrozen(index, tubes, iceTubes);

  /// Tubes that started under a cloth (#139), on or off by now, with the colour
  /// each cloth shows.
  final Map<int, Color> covers;

  /// Whether tube [index] is covered now: its colours are hidden and it can't
  /// be poured from or into.
  bool isCovered(int index) => CoveredTubes.isCovered(index, tubes, covers);

  /// Whether ice or a cloth keeps tube [index] out of play now.
  bool isLocked(int index) => isFrozen(index) || isCovered(index);

  /// Tubes that take one colour only (#140, #149), with that colour.
  final Map<int, Color> onlyColors;

  /// Whether [color] can be poured into tube [index] now.
  bool canReceive(int index, Color color) =>
      !isLocked(index) &&
      tubes[index].canReceive(color) &&
      ColorOnlyTubes.accepts(index, color, onlyColors);

  int get colorCount =>
      tubes.expand((t) => t.colors).toSet().length;

  int get tubeCount => tubes.length;

  /// Whether tube [index] is finished and capped.
  bool isCompleted(int index) =>
      LongTube.isCompleted(tubes[index], LongTube.colorIn(tubes, onlyColors));

  /// Whether water in tube [index] may be poured out now. None ever leaves the
  /// long tube (#149).
  bool canPourFrom(int index) =>
      !tubes[index].isEmpty && !isLocked(index) && !LongTube.isLong(tubes[index]);

  bool get isComplete {
    final longColor = LongTube.colorIn(tubes, onlyColors);
    return tubes.every((t) => t.isEmpty || LongTube.isCompleted(t, longColor));
  }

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

  /// The most moves that still earn [stars] (#172), by [calculateStars] itself
  /// so the two can't disagree. Null when moves don't limit it: one star is
  /// always earned, and hints or added tubes can put [stars] out of reach.
  int? moveLimitForStars(int stars, {int hintsUsed = 0, int extraTubesAdded = 0}) {
    bool earns(int moves) =>
        calculateStars(moves, hintsUsed: hintsUsed, extraTubesAdded: extraTubesAdded) >= stars;
    if (stars <= 1 || !earns(0)) return null;
    var limit = 0;
    while (earns(limit + 1)) {
      limit++;
    }
    return limit;
  }



  GameLevel copyWith({
    int? levelNumber,
    List<Tube>? tubes,
    int? totalMoves,
    int? optimalMoves,
    Set<int>? iceTubes,
    Map<int, Color>? covers,
    Map<int, Color>? onlyColors,
  }) {
    return GameLevel(
      levelNumber: levelNumber ?? this.levelNumber,
      tubes: tubes ?? this.tubes,
      totalMoves: totalMoves ?? this.totalMoves,
      optimalMoves: optimalMoves ?? this.optimalMoves,
      iceTubes: iceTubes ?? this.iceTubes,
      covers: covers ?? this.covers,
      onlyColors: onlyColors ?? this.onlyColors,
    );
  }
}
