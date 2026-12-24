import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:watersort/domain/models/game_level.dart';
import 'package:watersort/domain/models/tube.dart';
import 'package:watersort/domain/use_cases/level_generator.dart';
import 'package:watersort/domain/use_cases/stuck_detector.dart';

const r = Color(0xFFFF0000);
const g = Color(0xFF00FF00);
const b = Color(0xFF0000FF);

GameLevel level(List<Tube> tubes) => GameLevel(levelNumber: 1, tubes: tubes, optimalMoves: 1);

void main() {
  test('a completed level is never stuck', () {
    expect(isLevelStuck(level(const [Tube(colors: [r, r, r, r]), Tube(colors: [])])), isFalse);
  });

  test('not stuck while a mixed tube can pour into an empty one', () {
    expect(
      isLevelStuck(level(const [
        Tube(colors: [r, g, r, g]),
        Tube(colors: [g, r, g, r]),
        Tube(colors: []),
      ])),
      isFalse,
    );
  });

  test('not stuck while a top color matches another tube', () {
    expect(
      isLevelStuck(level(const [
        Tube(colors: [r, r, r]),
        Tube(colors: [g, g, g, r]),
        Tube(colors: [g]),
      ])),
      isFalse,
    );
  });

  test('stuck when all tubes are full with different tops', () {
    expect(
      isLevelStuck(level(const [
        Tube(colors: [r, g, b, r]),
        Tube(colors: [g, b, r, g]),
        Tube(colors: [b, r, g, b]),
      ])),
      isTrue,
    );
  });

  test('moving a single-color tube into an empty tube does not count', () {
    expect(
      isLevelStuck(level(const [
        Tube(colors: [r, r]),
        Tube(colors: [g, g]),
        Tube(colors: []),
      ])),
      isTrue,
    );
  });

  test('a full mixed tube pouring into an empty tube is a useful move', () {
    expect(
      isLevelStuck(level(const [
        Tube(colors: [r, g, r, g]),
        Tube(colors: [g, r, g, r]),
        Tube(colors: []),
        Tube(colors: []),
      ])),
      isFalse,
    );
  });

  // Only move: pour one red from tube 0 into tube 1. After it, the only move is
  // pouring it back, so the player can just go back and forth forever.
  test('stuck when the only moves cycle back and forth', () {
    expect(
      isLevelStuck(level(const [
        Tube(colors: [g, b, r, r]),
        Tube(colors: [b, g, r]),
        Tube(colors: [r, b, g, b]),
        Tube(colors: [g]),
      ])),
      isTrue,
    );
  });

  test('the cycle is still stuck after making its one move', () {
    expect(
      isLevelStuck(level(const [
        Tube(colors: [g, b, r]),
        Tube(colors: [b, g, r, r]),
        Tube(colors: [r, b, g, b]),
        Tube(colors: [g]),
      ])),
      isTrue,
    );
  });

  test('not stuck when the board can still be solved in a few moves', () {
    expect(
      isLevelStuck(level(const [
        Tube(colors: [r, r, g]),
        Tube(colors: [g, g, r]),
        Tube(colors: [g, r]),
      ])),
      isFalse,
    );
  });

  test('a search cut off by the limit is treated as not stuck', () {
    expect(isLevelStuck(LevelGenerator().generate(40), searchLimit: 1), isFalse);
  });

  test('fresh generated levels are never stuck and the check stays fast', () {
    final generator = LevelGenerator();
    var worst = Duration.zero;
    for (final n in [1, 5, 10, 20, 30, 34, 40, 41, 60, 99, 100]) {
      final lap = Stopwatch()..start();
      expect(isLevelStuck(generator.generate(n)), isFalse, reason: 'level $n');
      if (lap.elapsed > worst) worst = lap.elapsed;
    }
    // ignore: avoid_print
    print('isLevelStuck worst case: ${worst.inMilliseconds} ms');
  });
}
