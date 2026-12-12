import 'package:flutter_test/flutter_test.dart';
import 'package:watersort/ui/features/game/views/tube_layout.dart';

TubeLayout _layout(int tubes, {int extra = 0, double w = 411, double h = 640}) => computeTubeLayout(
      width: w,
      height: h,
      tubeCount: tubes,
      capacity: 4,
      colorCount: tubes - 2 - extra,
      tubeSize: 'adaptive',
      isLight: true,
      extraTubes: extra,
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
}
