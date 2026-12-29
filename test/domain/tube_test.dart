import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:watersort/domain/models/game_level.dart';
import 'package:watersort/domain/models/tube.dart';

const red = Color(0xFFFF0000);
const blue = Color(0xFF0000FF);

void main() {
  group('Tube', () {
    test('empty tube accepts any color', () {
      const tube = Tube(colors: []);
      expect(tube.isEmpty, isTrue);
      expect(tube.topColor, isNull);
      expect(tube.canReceive(red), isTrue);
    });

    test('accepts only a matching top color', () {
      const tube = Tube(colors: [blue, red]);
      expect(tube.topColor, red);
      expect(tube.canReceive(red), isTrue);
      expect(tube.canReceive(blue), isFalse);
    });

    test('full tube accepts nothing', () {
      const tube = Tube(colors: [red, red, red, red]);
      expect(tube.isFull, isTrue);
      expect(tube.canReceive(red), isFalse);
    });

    test('solved only when full of one color', () {
      expect(const Tube(colors: [red, red, red, red]).isSolved, isTrue);
      expect(const Tube(colors: [red, red, red]).isSolved, isFalse);
      expect(const Tube(colors: [red, red, red, blue]).isSolved, isFalse);
      expect(const Tube(colors: [red, red, red], capacity: 3).isSolved, isTrue);
    });

    test('value equality and copyWith', () {
      const a = Tube(colors: [red, blue]);
      final b = Tube(colors: [red, blue]);
      expect(a, b);
      expect(a.hashCode, b.hashCode);
      expect(a.copyWith(colors: [red]), const Tube(colors: [red]));
      expect(a.copyWith(capacity: 5).capacity, 5);
      expect(a, isNot(const Tube(colors: [blue, red])));
    });
  });

  group('GameLevel', () {
    GameLevel level(List<Tube> tubes) =>
        GameLevel(levelNumber: 1, tubes: tubes, optimalMoves: 10);

    test('complete when every tube is solved or empty', () {
      expect(
        level(const [Tube(colors: [red, red, red, red]), Tube(colors: [])]).isComplete,
        isTrue,
      );
      expect(
        level(const [Tube(colors: [red, red, red, blue]), Tube(colors: [])]).isComplete,
        isFalse,
      );
    });

    test('counts colors and tubes', () {
      final l = level(const [
        Tube(colors: [red, blue]),
        Tube(colors: [blue, red]),
        Tube(colors: []),
      ]);
      expect(l.colorCount, 2);
      expect(l.tubeCount, 3);
    });

    test('stars: 3 at optimal, 2 within 30%, else 1', () {
      final l = level(const []);
      expect(l.calculateStars(8), 3);
      expect(l.calculateStars(10), 3);
      expect(l.calculateStars(13), 2);
      expect(l.calculateStars(14), 1);
    });

    test('hints take stars away: one for 1-2, two for 3+, never below 1 (#110)', () {
      final l = level([]);
      expect([0, 1, 2, 3, 9].map((h) => l.calculateStars(10, hintsUsed: h)), [3, 2, 2, 1, 1]);
      expect([0, 1, 2, 3].map((h) => l.calculateStars(13, hintsUsed: h)), [2, 1, 1, 1]);
      expect([0, 1, 3].map((h) => l.calculateStars(14, hintsUsed: h)), [1, 1, 1]);
    });

    test('an added empty tube always leaves 1 star (#114)', () {
      final l = level([]);
      for (final moves in [1, 10, 13, 14]) {
        for (final hints in [0, 1, 3]) {
          expect(l.calculateStars(moves, hintsUsed: hints, extraTubesAdded: 1), 1);
        }
      }
    });

    test('the move limit for a number of stars matches calculateStars (#172)', () {
      const l = GameLevel(levelNumber: 1, optimalMoves: 10, tubes: []);
      expect(l.moveLimitForStars(3), 10);
      expect(l.moveLimitForStars(2), 13);
      expect(l.moveLimitForStars(1), isNull);
      // One hint: two stars need what three needed before.
      expect(l.moveLimitForStars(3, hintsUsed: 1), isNull);
      expect(l.moveLimitForStars(2, hintsUsed: 1), 10);
      expect(l.moveLimitForStars(2, hintsUsed: 3), isNull);
      expect(l.moveLimitForStars(2, extraTubesAdded: 1), isNull);
    });
  });
}
