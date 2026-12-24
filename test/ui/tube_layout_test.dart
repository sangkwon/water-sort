import 'package:flutter_test/flutter_test.dart';
import 'package:watersort/domain/models/long_tube.dart';
import 'package:watersort/domain/use_cases/level_generator.dart';
import 'package:watersort/ui/features/game/views/tube_layout.dart';

TubeLayout _layout(int tubes,
        {int extra = 0, int reserve = 0, double w = 411, double h = 640}) =>
    computeTubeLayout(
      width: w,
      height: h,
      tubeCount: tubes,
      capacity: 4,
      colorCount: tubes - 2 - extra,
      extraTubes: extra,
      reservedSlots: reserve,
    );

void main() {
  group('board margins (#29)', () {
    for (final n in [4, 7, 9, 12, 14, 18]) {
      test('$n tubes keep clear of every edge', () {
        const w = 411.0, h = 640.0;
        final l = _layout(n, w: w, h: h);
        final widest = l.columns * l.tubeWidth + (l.columns - 1) * l.spacingX;
        final sideMargin = (w - widest) / 2;
        final rows = l.rowCounts.length;
        final gridH = rows * l.tubeHeight + (rows - 1) * l.spacingY;
        expect(sideMargin, greaterThanOrEqualTo(22.0));
        expect(l.startY, greaterThanOrEqualTo(28.0));
        expect(h - l.startY - gridH, greaterThanOrEqualTo(28.0));
        expect(l.rowCounts.fold<int>(0, (a, b) => a + b), n);
      });
    }
  });

  group('rows are balanced (#124)', () {
    const expected = {
      4: [4],
      5: [3, 2],
      7: [4, 3],
      8: [4, 4],
      9: [5, 4],
      10: [5, 5],
      11: [4, 4, 3],
      12: [4, 4, 4],
      13: [5, 5, 3],
      14: [5, 5, 4],
      15: [5, 5, 5],
      16: [6, 6, 4],
      19: [7, 7, 5],
    };
    for (final h in [700.0, 775.0, 900.0]) {
      test('the same on a ${h.toInt()}dp tall board', () {
        expected.forEach((n, rows) {
          expect(_layout(n, reserve: 1, h: h).rowCounts, rows, reason: '$n tubes');
        });
      });
    }

    test('a short board keeps 11 and 12 tubes in two rows', () {
      expect(_layout(11, reserve: 1, h: 560).rowCounts, [6, 5]);
      expect(_layout(12, reserve: 1, h: 560).rowCounts, [6, 6]);
    });

    test('tubes grow into the free space', () {
      // Sizes before #124 on the same board: 46.8 and 39.6 wide.
      expect(_layout(8, reserve: 1, h: 700).tubeWidth, greaterThan(55));
      expect(_layout(12, reserve: 1, h: 700).tubeWidth, greaterThan(45));
    });
  });

  group('adding an empty tube moves and resizes nothing (#32)', () {
    for (final (w, h) in [(360.0, 560.0), (411.0, 640.0), (411.0, 760.0), (600.0, 1000.0)]) {
      for (var n = 5; n <= 19; n++) {
        test('$n tubes on a ${w.toInt()}x${h.toInt()} board', () {
          final before = _layout(n, reserve: 1, w: w, h: h);
          final after = _layout(n + 1, extra: 1, reserve: 1, w: w, h: h);
          expect(after.columns, before.columns);
          expect(after.tubeWidth, before.tubeWidth);
          expect(after.tubeHeight, before.tubeHeight);
          expect(after.spacingX, before.spacingX);
          expect(after.startY, before.startY);
          expect(after.startX(w), before.startX(w));
          // It joins the last row, still on the board.
          expect(after.rowCounts, [
            ...before.rowCounts.take(before.rowCounts.length - 1),
            before.rowCounts.last + 1,
          ]);
          final right = after.startX(w) + after.rowWidth(after.rowCounts.last);
          expect(right, lessThanOrEqualTo(w - kAddedTubeMargin + 0.001));
        });
      }
    }

    test('up to 4 tubes stay in one row; an added one starts a second', () {
      final before = _layout(4, reserve: 1);
      final after = _layout(5, extra: 1, reserve: 1);
      expect(before.rowCounts, [4]);
      expect(before.columns, 4);
      expect(after.rowCounts, [4, 1]);
    });

    test('tubes past the reserved slot start a new row', () {
      final l = _layout(14, extra: 2, reserve: 1, h: 700); // 12 + 2
      expect(l.rowCounts, [4, 4, 5, 1]);
    });

    test('rows are left-aligned in a centred grid', () {
      final l = _layout(10, reserve: 1);
      expect(l.startX(411) * 2 + l.rowWidth(l.columns), closeTo(411, 0.001));
    });
  });

  group('rows fill up from the top (#108)', () {
    for (final h in [560.0, 640.0, 760.0, 1000.0]) {
      test('only the last row is short on a ${h.toInt()}dp tall board', () {
        for (var n = 4; n <= 19; n++) {
          final l = _layout(n, reserve: 1, h: h);
          final rows = l.rowCounts;
          expect(rows.fold<int>(0, (a, b) => a + b), n, reason: '$n tubes');
          for (final r in rows.take(rows.length - 1)) {
            expect(r, l.columns, reason: '$n tubes: $rows');
          }
          expect(rows.last, inInclusiveRange(1, l.columns), reason: '$n tubes: $rows');
          // The board fits without scrolling.
          final gridH = rows.length * l.tubeHeight + (rows.length - 1) * l.spacingY;
          expect(l.startY, greaterThanOrEqualTo(28.0), reason: '$n tubes');
          expect(l.startY + gridH, lessThanOrEqualTo(h - 28.0), reason: '$n tubes');
        }
      });
    }
  });

  group('the long tube (#149)', () {
    for (final (w, h) in [(360.0, 462.0), (360.0, 560.0), (411.0, 700.0), (411.0, 860.0), (600.0, 1000.0)]) {
      test('fits a ${w.toInt()}x${h.toInt()} board without shrinking the others', () {
        final l = _layout(15, reserve: 1, w: w, h: h);
        expect(l.rowCounts, [5, 5, 5]);
        final long = l.longTube(w);
        final first = l.slot(0, 0, w), last = l.slot(2, 0, w);
        expect(long.top, first.top);
        expect(long.bottom, closeTo(last.bottom, 0.001));
        // It widens to the left only, and stays on the board with its rings.
        expect(long.right, first.right);
        expect(long.width, closeTo(l.tubeWidth * kLongTubeWidth, 0.001));
        expect(long.left - 5, greaterThanOrEqualTo(4));
        expect(l.slot(0, 1, w).left - long.right, greaterThan(5));
        // An added tube stands at the right end and moves nothing.
        final added = _layout(16, extra: 1, reserve: 1, w: w, h: h);
        expect(added.rowCounts, [5, 5, 6]);
        expect(added.longTube(w), long);
        expect(added.slot(2, 5, w).right, lessThanOrEqualTo(w - kAddedTubeMargin + 0.001));
      });
    }
  });

  test('every level keeps cells tall enough to tap (#56)', () {
    // Board of a 411dp-wide phone with a short game area.
    final generator = LevelGenerator();
    for (var n = 1; n <= 60; n++) {
      final level = generator.generate(n);
      final cap = level.tubes.first.capacity;
      final l = computeTubeLayout(
        width: 411,
        height: 560,
        // The long tube takes three places (#149).
        tubeCount: level.tubes.length + (LongTube.appliesTo(n) ? LongTube.rows - 1 : 0),
        capacity: cap,
        colorCount: level.colorCount,
        reservedSlots: 1,
      );
      // The liquid fills the tube minus 12px at the top (TubeComponent).
      final cell = (l.tubeHeight - 12) / cap;
      expect(cell, greaterThanOrEqualTo(30), reason: 'level $n');
    }
  });
}
