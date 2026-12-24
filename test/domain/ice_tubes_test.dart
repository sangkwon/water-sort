import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:watersort/domain/models/game_level.dart';
import 'package:watersort/domain/models/ice_tubes.dart';
import 'package:watersort/domain/models/tube.dart';
import 'package:watersort/domain/use_cases/level_generator.dart';
import 'package:watersort/domain/use_cases/level_solver.dart';
import 'package:watersort/domain/use_cases/stuck_detector.dart';

const r = Color(0xFFFF0000);
const g = Color(0xFF00FF00);
const b = Color(0xFF0000FF);

/// Plays [moves] by the game's rules, failing on a pour from or into ice.
GameLevel play(GameLevel start, List<WaterSortMove> moves) {
  var level = start;
  for (final m in moves) {
    expect(level.isFrozen(m.fromIndex), isFalse, reason: 'pour from ice');
    expect(level.isFrozen(m.toIndex), isFalse, reason: 'pour into ice');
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
  test('applies from level 17 on, to levels ending in 7', () {
    expect([for (int n = 1; n <= 50; n++) if (IceTubes.appliesTo(n)) n], [17, 27, 37, 47]);
  });

  test('a tube is frozen until another tube is complete', () {
    const frozen = GameLevel(levelNumber: 17, optimalMoves: 1, iceTubes: {1}, tubes: [
      Tube(colors: [r, r, r]),
      Tube(colors: [g, b, g, b]),
      Tube(colors: [r]),
    ]);
    expect([for (int i = 0; i < 3; i++) frozen.isFrozen(i)], [false, true, false]);
    final melted = frozen.copyWith(tubes: const [
      Tube(colors: [r, r, r, r]),
      Tube(colors: [g, b, g, b]),
      Tube(colors: []),
    ]);
    expect(melted.isFrozen(1), isFalse);
    expect(melted.iceTubes, {1});
  });

  test('unusable saved ice is ignored', () {
    const tubes = [Tube(colors: [r]), Tube(colors: [])];
    expect(IceTubes.fromSaved([1], tubes), {1});
    for (final raw in [null, 'x', [2], [-1], ['x']]) {
      expect(IceTubes.fromSaved(raw, tubes), isEmpty, reason: '$raw');
    }
  });

  test('every ice level up to 500 freezes 1 filled tube and can be solved', () {
    for (int n = 1; n <= 500; n++) {
      if (!IceTubes.appliesTo(n)) continue;
      final level = LevelGenerator().generate(n);
      expect(level.iceTubes, hasLength(1), reason: 'level $n');
      expect(level.isFrozen(level.iceTubes.single), isTrue, reason: 'level $n');
      expect(level.tubes[level.iceTubes.single].isFull, isTrue, reason: 'level $n');
      expect(isLevelStuck(level), isFalse, reason: 'level $n');
      final moves = LevelSolver.solveSync(level.tubes, iceTubes: level.iceTubes);
      expect(moves, isNotNull, reason: 'level $n');
      expect(play(level, moves!).isComplete, isTrue, reason: 'level $n');
    }
  });

  test('other levels and random puzzles have no ice', () {
    for (final n in [7, 16, 18, 20, 35]) {
      expect(LevelGenerator().generate(n).iceTubes, isEmpty, reason: 'level $n');
    }
    expect(LevelGenerator().generateRandom(colorCount: 6, seed: 17).iceTubes, isEmpty);
  });

  test('random puzzles with ice can be solved at every colour count and size (#143)', () {
    for (final colors in [3, 6, 9, 12, 16]) {
      for (final capacity in [4, 5, 6]) {
        for (int seed = 0; seed < 10; seed++) {
          final reason = '$colors colours, $capacity cells, seed $seed';
          final level = LevelGenerator()
              .generateRandom(colorCount: colors, seed: seed, capacity: capacity, iceCount: 1);
          expect(level.iceTubes, hasLength(1), reason: reason);
          expect(level.isFrozen(level.iceTubes.single), isTrue, reason: reason);
          final moves = LevelSolver.solveSync(level.tubes, iceTubes: level.iceTubes);
          expect(moves, isNotNull, reason: reason);
          expect(play(level, moves!).isComplete, isTrue, reason: reason);
        }
      }
    }
  });

  group('a board only the ice makes unsolvable', () {
    // Every colour has cells in tube 0, so nothing can be completed first.
    const tubes = [
      Tube(colors: [r, g, b, r]),
      Tube(colors: [g, b, r, g]),
      Tube(colors: [b, r, g, b]),
      Tube(colors: []),
      Tube(colors: []),
    ];
    const open = GameLevel(levelNumber: 17, tubes: tubes, optimalMoves: 1);
    final iced = open.copyWith(iceTubes: {0});

    test('is stuck and has no solution', () {
      expect(isLevelStuck(open), isFalse);
      expect(LevelSolver.solveSync(tubes), isNotNull);
      expect(isLevelStuck(iced), isTrue);
      expect(LevelSolver.solveSync(tubes, iceTubes: {0}), isNull);
    });
  });

  test('a board whose only moves use the frozen tube is stuck', () {
    const level = GameLevel(levelNumber: 17, optimalMoves: 1, tubes: [
      Tube(colors: [r, r, r]),
      Tube(colors: [g, g, g, r]),
      Tube(colors: [g]),
    ]);
    expect(isLevelStuck(level), isFalse);
    expect(isLevelStuck(level.copyWith(iceTubes: {1})), isTrue);
  });
}
