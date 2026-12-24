import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:watersort/domain/models/color_only_tubes.dart';
import 'package:watersort/domain/models/covered_tubes.dart';
import 'package:watersort/domain/models/game_level.dart';
import 'package:watersort/domain/models/hidden_water.dart';
import 'package:watersort/domain/models/ice_tubes.dart';
import 'package:watersort/domain/models/tube.dart';
import 'package:watersort/domain/use_cases/level_generator.dart';
import 'package:watersort/domain/use_cases/level_solver.dart';
import 'package:watersort/domain/use_cases/stuck_detector.dart';
import 'package:watersort/ui/core/theme/app_colors.dart';

const r = Color(0xFFFF0000);
const g = Color(0xFF00FF00);
const b = Color(0xFF0000FF);
const y = Color(0xFFFFFF00);

/// Plays [moves] by the game's rules, failing on a pour a tube doesn't take.
GameLevel play(GameLevel start, List<WaterSortMove> moves) {
  var level = start;
  for (final m in moves) {
    final from = level.tubes[m.fromIndex];
    final to = level.tubes[m.toIndex];
    final color = from.topColor!;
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
  test('applies from level 26 on, to levels ending in 6, away from other rules', () {
    expect([for (int n = 1; n <= 50; n++) if (ColorOnlyTubes.appliesTo(n)) n], [26, 36, 46]);
    for (int n = 1; n <= 200; n++) {
      if (!ColorOnlyTubes.appliesTo(n)) continue;
      expect(IceTubes.appliesTo(n) || CoveredTubes.appliesTo(n) || HiddenWater.appliesTo(n), isFalse,
          reason: 'level $n');
    }
  });

  test('the excluded colours are water colours', () {
    expect(AppColors.waterColors, containsAll(ColorOnlyTubes.excludedColors));
  });

  test('takes its colour only, the other empty tube takes any', () {
    const level = GameLevel(levelNumber: 26, optimalMoves: 1, onlyColors: {2: r}, tubes: [
      Tube(colors: [r, g]),
      Tube(colors: []),
      Tube(colors: []),
      Tube(colors: [r]),
    ]);
    expect([for (int i = 0; i < 4; i++) level.canReceive(i, r)], [false, true, true, true]);
    expect([for (int i = 0; i < 4; i++) level.canReceive(i, g)], [true, true, false, false]);
    // copyWith keeps the rule, also once the tube has water.
    final filled = level.copyWith(tubes: const [
      Tube(colors: [r, g]),
      Tube(colors: []),
      Tube(colors: [r]),
      Tube(colors: []),
    ]);
    expect(filled.canReceive(2, r), isTrue);
    expect(filled.canReceive(2, g), isFalse);
  });

  test('a saved rule comes back, an unusable one is ignored', () {
    const start = [Tube(colors: [g, r]), Tube(colors: []), Tube(colors: [])];
    const now = [Tube(colors: [g]), Tube(colors: []), Tube(colors: [r])];
    Map<int, Color> read(Object? raw, [List<Tube> tubes = now]) =>
        ColorOnlyTubes.fromSaved(raw, tubes, start: start);
    expect(read(ColorOnlyTubes.toSaved({2: r})), {2: r});
    expect(read(ColorOnlyTubes.toSaved({2: r}), start), {2: r});
    for (final raw in [
      null,
      'x',
      [1],
      [{'tube': 3, 'color': 0xFFFF0000}],
      [{'tube': -1, 'color': 0xFFFF0000}],
      [{'tube': '2', 'color': 0xFFFF0000}],
      [{'tube': 2}],
      [{'tube': 0, 'color': 0xFF00FF00}], // not empty at the start
      [{'tube': 2, 'color': 0xFF00FF00}], // holds another colour
      [{'tube': 2, 'color': 0xFF123456}], // not on the board
    ]) {
      expect(read(raw), isEmpty, reason: '$raw');
    }
  });

  // In parts, so that the test runner's report shows where a failure is.
  for (int from = 1; from <= 1000; from += 250) {
    test('every colour-only level from $from to ${from + 249} can be solved', () {
      for (int n = from; n < from + 250; n++) {
        if (!ColorOnlyTubes.appliesTo(n)) continue;
        final level = LevelGenerator().generate(n);
        final MapEntry(key: index, value: color) = level.onlyColors.entries.single;
        expect(index, level.tubes.length - 1, reason: 'level $n');
        expect(level.tubes[index].isEmpty, isTrue, reason: 'level $n');
        expect(level.tubes.where((t) => t.isEmpty), hasLength(2), reason: 'level $n');
        expect(level.tubes.any((t) => t.colors.contains(color)), isTrue, reason: 'level $n');
        expect(ColorOnlyTubes.excludedColors, isNot(contains(color)), reason: 'level $n');
        expect(isLevelStuck(level), isFalse, reason: 'level $n');
        final moves = solve(level);
        expect(moves, isNotNull, reason: 'level $n');
        expect(play(level, moves!).isComplete, isTrue, reason: 'level $n');
      }
    });
  }

  test('other levels and random puzzles have none', () {
    for (final n in [6, 16, 22, 25, 27, 33, 35]) {
      expect(LevelGenerator().generate(n).onlyColors, isEmpty, reason: 'level $n');
    }
    for (final (ice, covered) in [(0, false), (1, true)]) {
      final level = LevelGenerator()
          .generateRandom(colorCount: 11, seed: 26, iceCount: ice, covered: covered);
      expect(level.onlyColors, isEmpty);
    }
  });

  test('a board only the rule makes unsolvable is stuck and has no solution', () {
    // Both tops need an empty tube at once, and neither is blue.
    const level = GameLevel(levelNumber: 26, optimalMoves: 1, tubes: [
      Tube(colors: [r, r, g, g]),
      Tube(colors: [g, g, r, r]),
      Tube(colors: [b, b, b, b]),
      Tube(colors: []),
    ]);
    expect(isLevelStuck(level), isFalse);
    expect(solve(level), isNotNull);
    final picky = level.copyWith(onlyColors: {3: b});
    expect(isLevelStuck(picky), isTrue);
    expect(solve(picky), isNull);
    // With one of the colours that are needed it works.
    final fitting = level.copyWith(onlyColors: {3: r});
    expect(isLevelStuck(fitting), isFalse);
    expect(play(fitting, solve(fitting)!).isComplete, isTrue);
  });

  test('an empty tube for any colour is found behind an empty colour-only one', () {
    const level = GameLevel(levelNumber: 26, optimalMoves: 1, onlyColors: {0: b}, tubes: [
      Tube(colors: []),
      Tube(colors: []),
      Tube(colors: [r, r, g, g]),
      Tube(colors: [g, g, r, r]),
      Tube(colors: [b, b, b, b]),
    ]);
    expect(isLevelStuck(level), isFalse);
    expect(play(level, solve(level)!).isComplete, isTrue);
  });

  test('moving a tube of one colour into the colour-only tube counts as a move', () {
    // The only move there is: red leaves tube 0, which then takes blue.
    const tubes = [
      Tube(colors: [r, r]),
      Tube(colors: [r, g, g, b]),
      Tube(colors: [r, b, b, g]),
      Tube(colors: [y, y, g, b]),
      Tube(colors: [y, y]),
    ];
    const without = GameLevel(levelNumber: 26, optimalMoves: 1, tubes: tubes);
    expect(isLevelStuck(without), isTrue);
    expect(solve(without), isNull);

    const level = GameLevel(
        levelNumber: 26, optimalMoves: 1, onlyColors: {5: r}, tubes: [...tubes, Tube(colors: [])]);
    expect(isLevelStuck(level), isFalse);
    final moves = solve(level)!;
    expect((moves.first.fromIndex, moves.first.toIndex), (0, 5));
    expect(play(level, moves).isComplete, isTrue);
  });
}
