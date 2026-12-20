import 'package:flutter_test/flutter_test.dart';
import 'package:watersort/domain/models/daily_puzzle.dart';
import 'package:watersort/domain/use_cases/level_generator.dart';

void main() {
  group('DailyPuzzle (#76)', () {
    test('the seed is the local date as YYYYMMDD', () {
      final p = DailyPuzzle.forDate(DateTime(2026, 12, 20, 23, 59));
      expect(p.dateKey, 20261220);
      expect(p.seed, 20261220);
      expect(p.date, DateTime(2026, 12, 20));
    });

    test('difficulty follows the weekday', () {
      // 2026-12-14 is a Monday.
      final names = [
        for (var d = 14; d <= 20; d++) DailyPuzzle.forDate(DateTime(2026, 12, d)).difficulty,
      ];
      expect(names, ['Easy', 'Easy', 'Medium', 'Medium', 'Hard', 'Hard', 'Super Hard']);
      final sunday = DailyPuzzle.forKey(20261220);
      expect((sunday.colorCount, sunday.capacity), (12, 5));
    });

    test('the same date makes the same puzzle', () {
      final p = DailyPuzzle.forKey(20261216);
      List<List<int>> make() => LevelGenerator()
          .generateRandom(colorCount: p.colorCount, seed: p.seed, capacity: p.capacity)
          .tubes
          .map((t) => t.colors.map((c) => c.toARGB32()).toList())
          .toList();
      expect(make(), make());
      final other = DailyPuzzle.forKey(20261217);
      final next = LevelGenerator()
          .generateRandom(colorCount: other.colorCount, seed: other.seed, capacity: other.capacity)
          .tubes
          .map((t) => t.colors.map((c) => c.toARGB32()).toList())
          .toList();
      expect(next, isNot(make()));
    });

    test('previousKey crosses months and years', () {
      expect(DailyPuzzle.previousKey(20270101), 20261231);
      expect(DailyPuzzle.previousKey(20260301), 20260228);
    });
  });

  group('DailyStreak', () {
    test('counts days in a row up to today', () {
      expect(DailyStreak.current({20261218, 20261219, 20261220}, 20261220), 3);
    });

    test('a run that ended yesterday still counts before today is solved', () {
      expect(DailyStreak.current({20261218, 20261219}, 20261220), 2);
    });

    test('a missed day breaks the streak', () {
      expect(DailyStreak.current({20261217, 20261218}, 20261220), 0);
      expect(DailyStreak.current({20261216, 20261217, 20261219, 20261220}, 20261220), 2);
    });

    test('runs cross month ends', () {
      expect(DailyStreak.current({20261130, 20261201}, 20261201), 2);
    });

    test('longest finds the best run', () {
      expect(DailyStreak.longest({}), 0);
      expect(DailyStreak.longest({20261201, 20261202, 20261203, 20261210, 20261211}), 3);
    });
  });

  test('weekKeys run Monday to Sunday around the puzzle date', () {
    final summary = DailySummary(
      puzzle: DailyPuzzle.forKey(20261217),
      todayRecord: null,
      streak: 0,
      bestStreak: 0,
      solvedKeys: const {},
      hasSavedGame: false,
    );
    expect(summary.weekKeys, [20261214, 20261215, 20261216, 20261217, 20261218, 20261219, 20261220]);
  });
}
