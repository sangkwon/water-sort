import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:watersort/domain/models/long_tube.dart';
import 'package:watersort/domain/models/tube.dart';
import 'package:watersort/domain/use_cases/level_generator.dart';
import 'package:watersort/domain/use_cases/level_solver.dart';

/// Applies [moves] the way the game does: pour the top run, limited by space.
List<Tube> applyMoves(List<Tube> start, List<WaterSortMove> moves) {
  var tubes = List<Tube>.from(start);
  for (final m in moves) {
    final from = tubes[m.fromIndex];
    final to = tubes[m.toIndex];
    final color = from.topColor;
    expect(color, isNotNull, reason: 'pour from empty tube');
    expect(to.canReceive(color!), isTrue, reason: 'invalid pour ${m.fromIndex}->${m.toIndex}');
    var run = 0;
    for (var i = from.colors.length - 1; i >= 0 && from.colors[i] == color; i--) {
      run++;
    }
    final n = run.clamp(0, to.capacity - to.colors.length);
    tubes = List<Tube>.from(tubes);
    tubes[m.fromIndex] = from.copyWith(colors: from.colors.sublist(0, from.colors.length - n));
    tubes[m.toIndex] = to.copyWith(colors: [...to.colors, ...List<Color>.filled(n, color)]);
  }
  return tubes;
}

void main() {
  final generator = LevelGenerator();

  group('LevelGenerator', () {
    test('same level number gives the same puzzle', () {
      expect(generator.generate(7).tubes, generator.generate(7).tubes);
      expect(
        generator.generateRandom(colorCount: 5, seed: 42).tubes,
        generator.generateRandom(colorCount: 5, seed: 42).tubes,
      );
    });

    test('level 1: 3 colors, 1 empty tube, capacity 4', () {
      final level = generator.generate(1);
      expect(level.colorCount, 3);
      expect(level.tubeCount, 4);
      expect(level.tubes.every((t) => t.capacity == 4), isTrue);
      expect(level.tubes.where((t) => t.isEmpty).length, 1);
    });

    test('capacity is 5 every 5th level and 6 every 10th', () {
      expect(generator.generate(5).tubes.first.capacity, 5);
      expect(generator.generate(10).tubes.first.capacity, 6);
      expect(generator.generate(11).tubes.first.capacity, 4);
    });

    test('each color fills exactly one tube worth of segments', () {
      for (final n in [1, 4, 9, 15, 20]) {
        final level = generator.generate(n);
        final cap = level.tubes.first.capacity;
        final counts = <Color, int>{};
        for (final c in level.tubes.expand((t) => t.colors)) {
          counts[c] = (counts[c] ?? 0) + 1;
        }
        expect(counts.values.every((v) => v == cap), isTrue, reason: 'level $n');
        expect(level.isComplete, isFalse, reason: 'level $n starts unsolved');
      }
    });

    test('colours stay under the cap for the tube capacity (#56)', () {
      for (var n = 1; n <= 100; n++) {
        final level = generator.generate(n);
        final cap = level.tubes.first.capacity;
        expect(level.colorCount,
            lessThanOrEqualTo(LevelGenerator.maxColorsForCapacity[cap]!),
            reason: 'level $n');
      }
    });

    test('levels keep getting harder after 33 (#134)', () {
      int empty(int n) => generator.generate(n).tubes.where((t) => t.isEmpty).length;
      // Level 33 is unchanged: 13 colours and 3 empty tubes.
      expect(generator.generate(33).colorCount, 13);
      expect(empty(33), 3);
      // Colours of the 4-cell levels; 2 empty tubes from level 34 on.
      const colors = {34: 14, 36: 14, 37: 15, 38: 15, 41: 16, 44: 16, 98: 16};
      colors.forEach((n, count) {
        expect(generator.generate(n).colorCount, count, reason: 'level $n');
      });
      // The 5- and 6-cell levels keep their caps.
      expect(generator.generate(35).colorCount, 10);
      expect(generator.generate(40).colorCount, 9);
      for (var n = 34; n <= 60; n++) {
        // Easier on purpose: only the long tube is empty (#149).
        if (LongTube.appliesTo(n)) continue;
        expect(empty(n), 2, reason: 'level $n');
      }
    });

    // The puzzles of these levels must never change: players have stars and
    // saved games in them. A faster solvability check must pick the same ones.
    test('levels 1-33 and random puzzles are the same as before #134', () {
      int hash(Iterable<List<Tube>> boards) {
        var h = 0;
        for (final t in boards.expand((b) => b)) {
          for (final v in [t.capacity, ...t.colors.map((c) => c.toARGB32())]) {
            h = (h * 31 + v) % 1000000007;
          }
        }
        return h;
      }

      // Level 29 has the long tube since #149.
      expect(hash([for (var n = 1; n <= 33; n++) if (n != 29) generator.generate(n).tubes]), 432619238);
      expect(
        hash([
          for (final (c, cap) in [(3, 4), (6, 4), (9, 5), (12, 5), (16, 6)])
            for (var s = 0; s < 3; s++)
              generator.generateRandom(colorCount: c, capacity: cap, seed: 20261200 + s).tubes,
        ]),
        899642655,
      );
    });
  });

  group('LevelSolver', () {
    test('solves generated levels with valid moves', () {
      for (final n in [1, 2, 3, 6, 8, 34, 37, 41, 44]) {
        final level = generator.generate(n);
        final moves = LevelSolver.solveSync(level.tubes);
        expect(moves, isNotNull, reason: 'level $n unsolved');
        final end = applyMoves(level.tubes, moves!);
        expect(end.every((t) => t.isEmpty || t.isSolved), isTrue, reason: 'level $n');
      }
    });

    test('returns an empty plan for a solved board', () {
      const red = Color(0xFFFF0000);
      expect(LevelSolver.solveSync(const [Tube(colors: [red, red, red, red]), Tube(colors: [])]), isEmpty);
    });

    test('returns null for an unsolvable board', () {
      const r = Color(0xFFFF0000);
      const g = Color(0xFF00FF00);
      expect(
        LevelSolver.solveSync(const [Tube(colors: [r, g, r, g]), Tube(colors: [g, r, g, r])]),
        isNull,
      );
    });
  });
}
