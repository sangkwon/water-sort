import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:watersort/domain/models/color_only_tubes.dart';
import 'package:watersort/domain/models/covered_tubes.dart';
import 'package:watersort/domain/models/game_level.dart';
import 'package:watersort/domain/models/hidden_water.dart';
import 'package:watersort/domain/models/ice_tubes.dart';
import 'package:watersort/domain/models/long_tube.dart';
import 'package:watersort/domain/models/tube.dart';
import 'package:watersort/domain/use_cases/level_generator.dart';
import 'package:watersort/domain/use_cases/level_solver.dart';
import 'package:watersort/domain/use_cases/stuck_detector.dart';

const r = Color(0xFFFF0000);
const g = Color(0xFF00FF00);
const b = Color(0xFF0000FF);

Tube long(int filled) => Tube(colors: List.filled(filled, r), capacity: LongTube.capacity);

/// Plays [moves] by the game's rules, failing on one they don't allow.
GameLevel play(GameLevel start, List<WaterSortMove> moves) {
  var level = start;
  for (final m in moves) {
    final from = level.tubes[m.fromIndex];
    final to = level.tubes[m.toIndex];
    final color = from.topColor!;
    expect(level.canPourFrom(m.fromIndex), isTrue);
    expect(level.isCompleted(m.fromIndex), isFalse);
    expect(level.canReceive(m.toIndex, color), isTrue);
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

List<WaterSortMove>? solve(GameLevel level) =>
    LevelSolver.solveSync(level.tubes, onlyColors: level.onlyColors);

void main() {
  test('applies from level 29 on, to levels ending in 9, away from other rules', () {
    expect([for (int n = 1; n <= 60; n++) if (LongTube.appliesTo(n)) n], [29, 39, 49, 59]);
    for (int n = 1; n <= 200; n++) {
      if (!LongTube.appliesTo(n)) continue;
      expect(
        IceTubes.appliesTo(n) ||
            CoveredTubes.appliesTo(n) ||
            HiddenWater.appliesTo(n) ||
            ColorOnlyTubes.appliesTo(n),
        isFalse,
        reason: 'level $n',
      );
    }
  });

  test('every long tube level up to 999 has the fixed board and can be solved', () {
    for (int n = LongTube.firstLevel; n < 1000; n += 10) {
      final reason = 'level $n';
      final level = LevelGenerator().generate(n);
      final MapEntry(key: index, value: color) = level.onlyColors.entries.single;
      expect(index, 12, reason: reason);
      expect(level.tubes, hasLength(13), reason: reason);
      expect(level.tubes.last, long(0), reason: reason);
      expect(level.tubes.take(12).every((t) => t.capacity == 4 && t.isFull), isTrue, reason: reason);
      expect(level.tubes.any((t) => t.isSolved), isFalse, reason: reason);
      expect(ColorOnlyTubes.excludedColors, isNot(contains(color)), reason: reason);
      final counts = <Color, int>{};
      for (final c in level.tubes.expand((t) => t.colors)) {
        counts[c] = (counts[c] ?? 0) + 1;
      }
      expect(counts, hasLength(10), reason: reason);
      expect(counts.remove(color), 12, reason: reason);
      expect(counts.values.toSet(), {4}, reason: reason);
      expect(level.iceTubes, isEmpty, reason: reason);
      expect(level.covers, isEmpty, reason: reason);

      expect(isLevelStuck(level), isFalse, reason: reason);
      final moves = solve(level);
      expect(moves, isNotNull, reason: reason);
      final end = play(level, moves!);
      expect(end.isComplete, isTrue, reason: reason);
      expect(end.tubes[index].colors, List.filled(12, color), reason: reason);
      // Three stars are within reach.
      expect(moves.length, lessThanOrEqualTo(level.optimalMoves), reason: reason);
    }
  });

  test('a level is the same every time', () {
    final a = LevelGenerator().generate(39), b = LevelGenerator().generate(39);
    expect(a.tubes, b.tubes);
    expect(a.onlyColors, b.onlyColors);
  });

  test('other levels and random puzzles have none', () {
    for (final n in [9, 19, 28, 30, 40]) {
      expect(LevelGenerator().generate(n).tubes.any(LongTube.isLong), isFalse, reason: 'level $n');
    }
    expect(LevelGenerator().generateRandom(colorCount: 10, seed: 29).tubes.any(LongTube.isLong), isFalse);
  });

  group('completion', () {
    GameLevel board(List<Tube> tubes, int index) =>
        GameLevel(levelNumber: 29, optimalMoves: 1, tubes: tubes, onlyColors: {index: r});

    test('an ordinary tube full of the long colour is not completed', () {
      final level = board([const Tube(colors: [r, r, r, r]), const Tube(colors: [g, g, g, g]), long(8)], 2);
      expect([for (int i = 0; i < 3; i++) level.isCompleted(i)], [false, true, false]);
      expect(level.isComplete, isFalse);
      expect(isLevelStuck(level), isFalse);
      final end = play(level, solve(level)!);
      expect([for (int i = 0; i < 3; i++) end.isCompleted(i)], [false, true, true]);
      expect(end.isComplete, isTrue);
    });

    test('without a long tube, a colour-only tube changes nothing', () {
      const level = GameLevel(levelNumber: 26, optimalMoves: 1, onlyColors: {1: r}, tubes: [
        Tube(colors: [r, r, r, r]),
        Tube(colors: []),
      ]);
      expect(level.isCompleted(0), isTrue);
      expect(level.isComplete, isTrue);
    });
  });

  test('nothing is poured out of the long tube', () {
    // Red could only go back on red, which would free nothing.
    final level = GameLevel(levelNumber: 29, optimalMoves: 1, onlyColors: const {2: r}, tubes: [
      const Tube(colors: [g, b, r]),
      const Tube(colors: [b, g, g]),
      long(11),
    ]);
    expect(level.canPourFrom(2), isFalse);
    expect(level.canPourFrom(0), isTrue);
    for (final m in solve(level) ?? const <WaterSortMove>[]) {
      expect(m.fromIndex, isNot(2));
    }
  });

  test('a board where only pouring out of the long tube is left is stuck', () {
    final level = GameLevel(levelNumber: 29, optimalMoves: 1, onlyColors: const {3: r}, tubes: [
      const Tube(colors: [g, b, g, b]),
      const Tube(colors: [b, g, b, g]),
      const Tube(colors: [r]),
      long(11),
    ]);
    // Red leaves tube 2 for the long one, which makes room for the rest.
    expect(isLevelStuck(level), isFalse);
    final stuck = level.copyWith(tubes: [
      level.tubes[0],
      level.tubes[1],
      const Tube(colors: [g, g, g, g]),
      long(12),
    ]);
    expect(isLevelStuck(stuck), isTrue);
    expect(solve(stuck), isNull);
  });
}
