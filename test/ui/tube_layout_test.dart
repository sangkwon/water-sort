import 'package:flutter_test/flutter_test.dart';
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

  group('adding an empty tube keeps the columns (#29)', () {
    test('fills a free slot in the last row without resizing', () {
      final before = _layout(11); // [6, 5]
      final after = _layout(12, extra: 1);
      expect(before.rowCounts, [6, 5]);
      expect(after.rowCounts, [6, 6]);
      expect(after.tubeWidth, before.tubeWidth);
      expect(after.tubeHeight, before.tubeHeight);
      expect(after.spacingX, before.spacingX);
    });

    test('starts a new row when the last one is full', () {
      final before = _layout(12); // full rows
      final after = _layout(13, extra: 1);
      expect(after.columns, before.columns);
      expect(after.rowCounts.sublist(0, before.rowCounts.length), before.rowCounts);
      expect(after.rowCounts.last, 1);
      expect(after.rowCounts.length, before.rowCounts.length + 1);
    });

    test('a single row level gets a second row', () {
      final before = _layout(4);
      final after = _layout(5, extra: 1);
      expect(before.rowCounts, [4]);
      expect(after.rowCounts, [4, 1]);
    });
  });

  group('a slot is kept for the empty tube (#32)', () {
    test('10 tubes are laid out as 4+4+3 slots', () {
      final l = _layout(10, reserve: 1, h: 900);
      expect(l.rowCounts.fold<int>(0, (a, b) => a + b), 10);
      expect(l.columns * l.rowCounts.length, greaterThanOrEqualTo(11));
    });

    for (final n in [5, 7, 8, 9, 10, 11, 12, 14, 16, 18]) {
      test('$n tubes: adding one moves and resizes nothing', () {
        final before = _layout(n, reserve: 1);
        final after = _layout(n + 1, extra: 1, reserve: 1);
        expect(after.rowCounts.length, before.rowCounts.length);
        expect(after.columns, before.columns);
        expect(after.tubeWidth, before.tubeWidth);
        expect(after.tubeHeight, before.tubeHeight);
        expect(after.spacingX, before.spacingX);
        expect(after.startY, before.startY);
        expect(after.startX(411), before.startX(411));
        // Only the reserved slot gets filled.
        final diff = [
          for (int i = 0; i < before.rowCounts.length; i++) after.rowCounts[i] - before.rowCounts[i]
        ];
        expect(diff.fold<int>(0, (a, b) => a + b), 1);
      });
    }

    test('8 tubes: 4+4 becomes 5 columns instead of a new row', () {
      final before = _layout(8, reserve: 1);
      expect(before.rowCounts.length, 2);
      expect(before.columns, 5);
    });

    test('no reservation when it would add a row', () {
      final before = _layout(4, reserve: 1);
      final after = _layout(5, extra: 1, reserve: 1);
      expect(before.rowCounts, [4]);
      expect(before.columns, 4);
      expect(after.rowCounts, [4, 1]);
    });

    test('rows are left-aligned in a centred grid', () {
      final l = _layout(10, reserve: 1);
      final gridW = l.columns * l.tubeWidth + (l.columns - 1) * l.spacingX;
      expect(l.startX(411) * 2 + gridW, closeTo(411, 0.001));
    });
  });

  group('rows fill up from the top (#108)', () {
    test('15 tubes are drawn 6+6+3, then 6+6+4 with an added tube', () {
      final before = _layout(15, reserve: 1);
      final after = _layout(16, extra: 1, reserve: 1);
      expect(before.rowCounts, [6, 6, 3]);
      expect(after.rowCounts, [6, 6, 4]);
      expect(after.tubeWidth, before.tubeWidth);
      expect(after.tubeHeight, before.tubeHeight);
      expect(after.startY, before.startY);
      expect(after.startX(411), before.startX(411));
    });

    for (final h in [560.0, 640.0, 760.0, 1000.0]) {
      test('only the last row is short on a ${h.toInt()}dp tall board', () {
        for (var n = 4; n <= 19; n++) {
          for (final extra in [0, 1]) {
            final l = _layout(n + extra, extra: extra, reserve: 1, h: h);
            final rows = l.rowCounts;
            expect(rows.fold<int>(0, (a, b) => a + b), n + extra, reason: '$n+$extra tubes');
            for (final r in rows.take(rows.length - 1)) {
              expect(r, l.columns, reason: '$n+$extra tubes: $rows');
            }
            expect(rows.last, inInclusiveRange(1, l.columns), reason: '$n+$extra tubes: $rows');
          }
        }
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
        tubeCount: level.tubes.length,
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
