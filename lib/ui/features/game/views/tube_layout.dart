import 'dart:math' as math;
import 'dart:ui' show Rect;

/// Where the tubes go on the board: how many per row, their size, the gaps
/// between them and the top of the first row.
class TubeLayout {
  const TubeLayout({
    required this.rowCounts,
    required this.tubeWidth,
    required this.tubeHeight,
    required this.spacingX,
    required this.spacingY,
    required this.startY,
    this.gridColumns,
  });

  final List<int> rowCounts;
  final double tubeWidth;
  final double tubeHeight;
  final double spacingX;
  final double spacingY;
  final double startY;
  /// Width of the centred grid in tubes, when it differs from the widest row:
  /// an added tube may stand one slot to the right of the grid (#124). Use
  /// [columns].
  final int? gridColumns;

  int get columns => gridColumns ?? rowCounts.reduce(math.max);

  /// Left edge of every row: the grid is centred and rows are left-aligned.
  double startX(double boardWidth) =>
      (boardWidth - rowWidth(columns)) / 2;

  /// Width of [count] tubes side by side.
  double rowWidth(int count) => count * tubeWidth + (count - 1) * spacingX;

  /// Distance from the top of one row to the next.
  double get rowPitch => tubeHeight + spacingY;

  /// The place in row [row] and column [column] on a board [boardWidth] wide.
  Rect slot(int row, int column, double boardWidth) => Rect.fromLTWH(
        startX(boardWidth) + column * (tubeWidth + spacingX),
        startY + row * rowPitch,
        tubeWidth,
        tubeHeight,
      );

  /// How much wider than its column the long tube is; it grows into the left
  /// margin, so no other tube moves (#149).
  double get longTubeOverhang => tubeWidth * (kLongTubeWidth - 1);

  /// The long tube (#149), standing in the whole first column.
  Rect longTube(double boardWidth) {
    final top = slot(0, 0, boardWidth);
    return Rect.fromLTRB(
      top.left - longTubeOverhang,
      top.top,
      top.right,
      slot(rowCounts.length - 1, 0, boardWidth).bottom,
    );
  }

  TubeLayout withRows(List<int> rows, int columns) => TubeLayout(
        rowCounts: rows,
        tubeWidth: tubeWidth,
        tubeHeight: tubeHeight,
        spacingX: spacingX,
        spacingY: spacingY,
        startY: startY,
        gridColumns: columns,
      );
}

/// Tubes are drawn a little smaller than the largest size that fits, so the
/// board has breathing room (issue #29).
const double kTubeScale = 0.9;

/// Width of the long tube (#149) in ordinary tubes.
const double kLongTubeWidth = 1.3;

/// An added tube to the right of a full grid stays this far from the edge.
const double kAddedTubeMargin = 8.0;

/// Rows for a level of [tubeCount] tubes on a phone, chosen to leave few free
/// slots in the last row and to fill a tall board (#124).
int _rowsFor(int tubeCount) {
  if (tubeCount <= 4) return 1;
  if (tubeCount <= 10) return 2;
  return 3;
}

/// Lays out [tubeCount] tubes in a [width] x [height] board.
///
/// 8 tubes are 4+4, 10 are 5+5, 11 are 4+4+3 and 12 are 4+4+4 (#124), drawn
/// as large as the board allows. On a short board, where three rows would make
/// 11 or 12 tubes much smaller, they stay in two.
///
/// Rows fill up from the top and the left, in a centred grid that is
/// [TubeLayout.columns] wide; only the last one may be short (#108).
///
/// [extraTubes] is how many of them are empty tubes the player added during
/// the level (they are the last ones), and [reservedSlots] how many may be
/// added. Adding one must not move or resize the others (#32): it takes a
/// free slot in the last row, or stands one slot to the right of the grid
/// when that row is full. A level of up to 4 tubes keeps no room for that, so
/// its tubes stay large; there an added tube starts a second row.
///
/// Added tubes past that start new rows; only then do tubes shrink.
///
/// A [wide] board (#156) takes as many rows as give the largest tubes, and
/// tubes grow with its height; up to 4 tubes stay in one. [rowCount] is a number of rows it has to keep.
TubeLayout computeTubeLayout({
  required double width,
  required double height,
  required int tubeCount,
  required int capacity,
  required int colorCount,
  int extraTubes = 0,
  int reservedSlots = 0,
  bool wide = false,
  int? rowCount,
}) {
  final int extra = extraTubes.clamp(0, math.max(0, tubeCount - 1));
  final int own = tubeCount - extra;
  final bool reserve = reservedSlots > 0 && (wide || own > 4);

  TubeLayout fit(List<int> rowCounts, {required bool sideSlot}) =>
      _fit(
        rowCounts: rowCounts,
        sideSlot: sideSlot,
        width: width,
        height: height,
        capacity: capacity,
        colorCount: colorCount,
        wide: wide,
      ) ??
      _smallest(rowCounts, height);

  TubeLayout fitOwn(int rowCount) {
    final rows = _fullRows(own, rowCount);
    return fit(rows, sideSlot: reserve && rows.last == rows.first);
  }

  TubeLayout layout;
  if (wide) {
    double area(TubeLayout l) => l.tubeWidth * l.tubeHeight;
    final options = [
      for (final rows in rowCount != null ? [rowCount] : own <= 4 ? [1] : [1, 2, 3, 4]) fitOwn(rows),
    ];
    final largest = options.map(area).reduce(math.max);
    // Fewer rows when that costs little: they are easier to look over.
    layout = options.firstWhere((l) => area(l) >= largest * 0.9);
  } else {
    layout = fitOwn(_rowsFor(own));
  }
  if (!wide && (own == 11 || own == 12)) {
    final two = fitOwn(2);
    if (two.tubeWidth * two.tubeHeight > layout.tubeWidth * layout.tubeHeight * 1.15) {
      layout = two;
    }
  }
  if (extra == 0) return layout;

  // Put the added tubes into the last row, then into new rows.
  final cols = layout.columns;
  final rows = [...layout.rowCounts];
  final int room = reserve && rows.last == cols ? 1 : cols - rows.last;
  int left = extra;
  final int n = math.min(room, left);
  rows[rows.length - 1] += n;
  left -= n;
  if (left == 0) return layout.withRows(rows, cols);

  while (left > 0) {
    final n = math.min(cols, left);
    rows.add(n);
    left -= n;
  }
  // A new row is needed: refit with full rows so it still fits.
  final grid = List.filled(rows.length, cols);
  return fit(grid, sideSlot: rows.any((n) => n > cols)).withRows(rows, cols);
}

/// [tubeCount] tubes in at most [rows] rows, each as wide as the first; the
/// rows fill up from the top and only the last one may be short (#108).
List<int> _fullRows(int tubeCount, int rows) {
  final cols = (tubeCount / rows).ceil();
  return [
    for (int left = tubeCount; left > 0; left -= cols) math.min(cols, left),
  ];
}

/// The largest tubes that fit [rowCounts], or null when even the smallest do
/// not. [sideSlot] keeps room for one more tube to the right of the grid.
TubeLayout? _fit({
  required List<int> rowCounts,
  required bool sideSlot,
  required double width,
  required double height,
  required int capacity,
  required int colorCount,
  required bool wide,
}) {
  final int rows = rowCounts.length;
  final int cols = rowCounts.reduce(math.max);

  // Keep the board off the screen edges (issue #29).
  // A wide board keeps its tubes together in the middle (#156).
  final double gridW = wide ? math.min(width, math.max(height * _kWideBoardRatio, _kMinWideGrid)) : width;
  final double availW = gridW - math.max(22.0, gridW * 0.06) * 2;
  final double availH = height - math.max(28.0, height * 0.05) * 2;

  final double maxTubeWidth = wide
      ? (height * 0.17).clamp(_kMaxTubeWidth, _kMaxWideTubeWidth)
      : _kMaxTubeWidth;

  // Height to width of a tube, following the level's size (#75).
  final double maxRatio;
  final double minRatio;
  if (capacity >= 6 || colorCount >= 10) {
    maxRatio = 4.4;
    minRatio = 3.6;
  } else if (capacity == 5 || colorCount >= 6) {
    maxRatio = 3.6;
    minRatio = 3.0;
  } else {
    maxRatio = 2.8;
    minRatio = 2.3;
  }

  // Larger tubes have wider rims, so the gaps grow with them.
  final double gapScale = maxTubeWidth / _kMaxTubeWidth;
  final double minSpacingX = ((cols >= 5 || width < 360) ? 6.0 : 8.0) * gapScale;
  final double maxSpacingX = (cols <= 3 ? 24.0 : 18.0) * gapScale;
  // Extra room between shelves so a lifted tube clears the row above.
  final double spacingY = (rows >= 4 || height < 600) ? 16.0 : 26.0;

  // Tubes are drawn at [kTubeScale] while the spacing stays, so the grid
  // gains margin around it instead of getting cramped.
  double maxW = math.min((availW - (cols - 1) * minSpacingX) / cols, maxTubeWidth) * kTubeScale;
  // With a slot on the right, the centred grid needs the same room on both
  // sides: cols + 2 tubes and the gaps between them.
  final double sideW = width - kAddedTubeMargin * 2;
  if (sideSlot) maxW = math.min(maxW, (sideW - (cols + 1) * minSpacingX) / (cols + 2));
  final double maxH = (availH - (rows - 1) * spacingY) / rows * kTubeScale;

  // As wide and as tall as fits, within the allowed proportions.
  final double w = math.min(maxW, maxH / minRatio);
  if (w < 18.0 * kTubeScale) return null;
  final double h = math.min(maxH, w * maxRatio);

  double spacingX = minSpacingX;
  if (cols > 1) {
    spacingX = ((availW - cols * w / kTubeScale) / (cols - 1)).clamp(minSpacingX, maxSpacingX);
    if (sideSlot) spacingX = math.min(spacingX, (sideW - (cols + 2) * w) / (cols + 1));
  }

  return TubeLayout(
    rowCounts: rowCounts,
    tubeWidth: w,
    tubeHeight: h,
    spacingX: spacingX,
    spacingY: spacingY,
    startY: (height - rows * h - (rows - 1) * spacingY) / 2,
  );
}

/// Widest a tube gets before [kTubeScale], so small levels stay in proportion.
const double _kMaxTubeWidth = 83.0;

/// The same on the tallest [wide] boards (#156).
const double _kMaxWideTubeWidth = 160.0;

/// Widest a grid gets on a wide board, in heights of the board.
const double _kWideBoardRatio = 1.5;

/// But a low board, like a phone on its side, may use this much.
const double _kMinWideGrid = 640.0;

/// For a board too small for [_fit].
TubeLayout _smallest(List<int> rowCounts, double height) {
  const w = 18.0 * kTubeScale, h = w * 3, spacingY = 12.0;
  final rows = rowCounts.length;
  return TubeLayout(
    rowCounts: rowCounts,
    tubeWidth: w,
    tubeHeight: h,
    spacingX: 6.0,
    spacingY: spacingY,
    startY: (height - rows * h - (rows - 1) * spacingY) / 2,
  );
}
