import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:watersort/domain/models/covered_tubes.dart';
import 'package:watersort/domain/models/game_level.dart';
import 'package:watersort/domain/models/hidden_water.dart';
import 'package:watersort/domain/models/ice_tubes.dart';
import 'package:watersort/domain/models/tube.dart';
import 'package:watersort/domain/use_cases/level_generator.dart';
import 'package:watersort/domain/use_cases/level_solver.dart';
import 'package:watersort/domain/use_cases/stuck_detector.dart';

const r = Color(0xFFFF0000);
const g = Color(0xFF00FF00);
const b = Color(0xFF0000FF);
const y = Color(0xFFFFFF00);

/// Plays [moves] by the game's rules, failing on a pour from or into a covered
/// or frozen tube.
GameLevel play(GameLevel start, List<WaterSortMove> moves) {
  var level = start;
  for (final m in moves) {
    expect(level.isCovered(m.fromIndex), isFalse, reason: 'pour from under a cloth');
    expect(level.isCovered(m.toIndex), isFalse, reason: 'pour into a cloth');
    expect(level.isFrozen(m.fromIndex) || level.isFrozen(m.toIndex), isFalse, reason: 'pour with ice');
    final from = level.tubes[m.fromIndex];
    final to = level.tubes[m.toIndex];
    final color = from.topColor!;
    expect(to.canReceive(color), isTrue);
    var run = 0;
    while (run < from.colors.length && from.colors[from.colors.length - 1 - run] == color) {
      run++;
    }
    final n = run.clamp(0, to.capacity - to.colors.length);
    final tubes = [...level.tubes];
    tubes[m.fromIndex] = from.copyWith(colors: from.colors.sublist(0, from.colors.length - n));
    tubes[m.toIndex] = to.copyWith(colors: [...to.colors, ...List.filled(n, color)]);
    level = level.copyWith(tubes: tubes);
  }
  return level;
}

void main() {
  test('applies from level 22 on, to levels ending in 2, away from other rules', () {
    expect([for (int n = 1; n <= 50; n++) if (CoveredTubes.appliesTo(n)) n], [22, 32, 42]);
    for (int n = 1; n <= 200; n++) {
      if (!CoveredTubes.appliesTo(n)) continue;
      expect(IceTubes.appliesTo(n) || HiddenWater.appliesTo(n), isFalse, reason: 'level $n');
    }
  });

  test('only completing the colour on the cloth takes it off', () {
    const covered = GameLevel(levelNumber: 22, optimalMoves: 1, covers: {1: r}, tubes: [
      Tube(colors: [r, r, r]),
      Tube(colors: [g, b, g, b]),
      Tube(colors: [y, y, y, y]),
      Tube(colors: [r]),
    ]);
    expect([for (int i = 0; i < 4; i++) covered.isCovered(i)], [false, true, false, false]);
    expect(covered.isLocked(1), isTrue);
    expect(covered.isFrozen(1), isFalse);
    final open = covered.copyWith(tubes: const [
      Tube(colors: [r, r, r, r]),
      Tube(colors: [g, b, g, b]),
      Tube(colors: [y, y, y, y]),
      Tube(colors: []),
    ]);
    expect(open.isLocked(1), isFalse);
    expect(open.covers, {1: r});
  });

  test('a saved cloth comes back, an unusable one is ignored', () {
    const tubes = [Tube(colors: [r]), Tube(colors: [g])];
    expect(CoveredTubes.fromSaved(CoveredTubes.toSaved({1: r}), tubes), {1: r});
    for (final raw in [
      null,
      'x',
      [1],
      [{'tube': 2, 'color': 0xFFFF0000}],
      [{'tube': -1, 'color': 0xFFFF0000}],
      [{'tube': 1}],
      [{'tube': 1, 'color': 0xFF00FF00}], // its own colour
      [{'tube': 1, 'color': 0xFF123456}], // not on the board
    ]) {
      expect(CoveredTubes.fromSaved(raw, tubes), isEmpty, reason: '$raw');
    }
  });

  // In parts, so that the test runner's report shows where a failure is.
  for (int from = 1; from <= 1000; from += 250) {
    test('every cloth level from $from to ${from + 249} can be solved covered', () {
      for (int n = from; n < from + 250; n++) {
        if (!CoveredTubes.appliesTo(n)) continue;
        final level = LevelGenerator().generate(n);
        expect(level.covers, hasLength(1), reason: 'level $n');
        final MapEntry(key: index, value: color) = level.covers.entries.single;
        expect(level.isCovered(index), isTrue, reason: 'level $n');
        expect(level.tubes[index].isFull, isTrue, reason: 'level $n');
        expect(level.tubes[index].colors, isNot(contains(color)), reason: 'level $n');
        expect(level.tubes.any((t) => t.colors.contains(color)), isTrue, reason: 'level $n');
        expect(isLevelStuck(level), isFalse, reason: 'level $n');
        final moves = LevelSolver.solveSync(level.tubes, covers: level.covers);
        expect(moves, isNotNull, reason: 'level $n');
        expect(play(level, moves!).isComplete, isTrue, reason: 'level $n');
      }
    });
  }

  test('other levels and random puzzles have no cloth', () {
    for (final n in [2, 12, 21, 23, 27, 30, 35]) {
      expect(LevelGenerator().generate(n).covers, isEmpty, reason: 'level $n');
    }
    expect(LevelGenerator().generateRandom(colorCount: 6, seed: 22).covers, isEmpty);
  });

  // Ice as well, because both lock a tube (#146).
  for (final ice in [0, 1]) {
    test('random puzzles with a cloth${ice > 0 ? ' and ice' : ''} can be solved at every colour count and size',
        () {
      for (final colors in [ice > 0 ? LevelGenerator.minColorsForIceAndCover : 3, 6, 9, 12, 16]) {
        for (final capacity in [4, 5, 6]) {
          for (int seed = 0; seed < 10; seed++) {
            final reason = '$colors colours, $capacity cells, seed $seed';
            final level = LevelGenerator().generateRandom(
                colorCount: colors, seed: seed, capacity: capacity, iceCount: ice, covered: true);
            expect(level.iceTubes, hasLength(ice), reason: reason);
            final MapEntry(key: index, value: color) = level.covers.entries.single;
            expect(level.iceTubes, isNot(contains(index)), reason: reason);
            expect(level.isCovered(index), isTrue, reason: reason);
            expect(level.tubes[index].colors, isNot(contains(color)), reason: reason);
            final moves =
                LevelSolver.solveSync(level.tubes, iceTubes: level.iceTubes, covers: level.covers);
            expect(moves, isNotNull, reason: reason);
            expect(play(level, moves!).isComplete, isTrue, reason: reason);
          }
        }
      }
    });
  }

  test('a board only the cloth makes unsolvable is stuck and has no solution', () {
    // Red can't be completed while its last cell is under the cloth, which is
    // why the generator never shows a colour that is inside the tube.
    const level = GameLevel(levelNumber: 22, optimalMoves: 1, tubes: [
      Tube(colors: [r, r, r]),
      Tube(colors: [g, g, g, r]),
      Tube(colors: [g]),
    ]);
    expect(isLevelStuck(level), isFalse);
    expect(LevelSolver.solveSync(level.tubes), isNotNull);
    final covered = level.copyWith(covers: {1: r});
    expect(isLevelStuck(covered), isTrue);
    expect(LevelSolver.solveSync(covered.tubes, covers: covered.covers), isNull);
  });

  test('completing another colour is not enough for the solver or the stuck check', () {
    // Blue can be completed at once, but red needs the green under the cloth.
    const level = GameLevel(levelNumber: 22, optimalMoves: 1, covers: {3: b}, tubes: [
      Tube(colors: [b, b, b]),
      Tube(colors: [b]),
      Tube(colors: [r, r, r, g]),
      Tube(colors: [g, g, g, r]),
    ]);
    final moves = LevelSolver.solveSync(level.tubes, covers: level.covers);
    expect(play(level, moves!).isComplete, isTrue);
    expect(isLevelStuck(level), isFalse);
    final other = level.copyWith(covers: {3: y});
    expect(isLevelStuck(other), isTrue);
    expect(LevelSolver.solveSync(other.tubes, covers: other.covers), isNull);
  });
}
