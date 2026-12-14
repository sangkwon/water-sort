import 'dart:math' as math;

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
  /// Width of the grid in tubes, when it is wider than any row (a slot is
  /// kept free for an empty tube). Use [columns].
  final int? gridColumns;

  int get columns => gridColumns ?? rowCounts.reduce(math.max);

  /// Left edge of every row: the grid is centred and rows are left-aligned.
  double startX(double boardWidth) =>
      (boardWidth - (columns * tubeWidth + (columns - 1) * spacingX)) / 2;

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

/// Lays out [tubeCount] tubes in a [width] x [height] board.
///
/// [extraTubes] is how many of them are empty tubes the player added during
/// the level (they are the last ones). Adding one must not reshuffle the
/// board (issues #29, #32).
///
/// [reservedSlots] is how many empty tubes the player may add in a level.
/// The level's own tubes are laid out as if those tubes were already there,
/// so an added tube drops into a slot kept free for it (#32): 10 tubes are
/// laid out as 4+4+3 slots and drawn 4+4+2. A reservation is skipped when it
/// would cost the board a row (4 tubes stay in one row instead of 3+2).
///
/// Added tubes beyond the reserved slots keep the column count and fill the
/// last row's free slots or start a new row; only then do tubes shrink.
///
/// Rows are drawn left-aligned inside a centred grid that is [columns] wide.
TubeLayout computeTubeLayout({
  required double width,
  required double height,
  required int tubeCount,
  required int capacity,
  required int colorCount,
  required String tubeSize,
  required bool isLight,
  int extraTubes = 0,
  int reservedSlots = 0,
}) {
  final int extra = extraTubes.clamp(0, math.max(0, tubeCount - 1));
  final int own = tubeCount - extra;

  TubeLayout fit(List<List<int>> candidates) => _fit(
        candidates: candidates,
        width: width,
        height: height,
        capacity: capacity,
        colorCount: colorCount,
        tubeSize: tubeSize,
        isLight: isLight,
      );

  final base = fit([for (final r in _candidateRowCounts(own, capacity)) _evenRows(own, r)]);

  // Slots for the level's own tubes plus the reserved ones, in as many rows
  // as the level needs on its own.
  List<int> slots = base.rowCounts;
  TubeLayout layout = base;
  final int reserve = math.max(0, reservedSlots);
  if (reserve > 0) {
    final rows = base.rowCounts.length;
    // One row holds at most 4 tubes; past that the reservation would need a
    // second row, so skip it. Larger boards keep their row count.
    if (rows > 1 || _candidateRowCounts(own + reserve, capacity).first == 1) {
      slots = _evenRows(own + reserve, rows);
      layout = fit([slots]);
    }
  }

  // Fill the slots in order; tubes past them top up the last row to the grid
  // width, then start new rows of the same width.
  final cols = slots.reduce(math.max);
  final rowCounts = <int>[];
  int left = tubeCount;
  for (final s in slots) {
    if (left <= 0) break;
    final n = math.min(s, left);
    rowCounts.add(n);
    left -= n;
  }
  if (left > 0 && rowCounts.isNotEmpty) {
    final n = math.min(cols - rowCounts.last, left);
    rowCounts[rowCounts.length - 1] += n;
    left -= n;
  }
  while (left > 0) {
    final n = math.min(cols, left);
    rowCounts.add(n);
    left -= n;
  }

  if (rowCounts.length > slots.length) {
    // A new row is needed: refit with the full grid so it still fits.
    final grid = [...slots, ...List.filled(rowCounts.length - slots.length, cols)];
    final fitted = fit([grid]);
    return fitted.withRows(rowCounts, cols);
  }
  return layout.withRows(rowCounts, cols);
}

List<int> _candidateRowCounts(int tubeCount, int capacity) {
  if (tubeCount <= 4) return [1];
  if (tubeCount <= 8) return [2, capacity >= 6 ? 3 : 2];
  if (tubeCount <= 12) return [2, 3];
  if (tubeCount <= 16) return [3, 4];
  return [4, 5];
}

/// [tubeCount] tubes in [rows] rows; leftovers go to the top rows.
List<int> _evenRows(int tubeCount, int rows) {
  final base = tubeCount ~/ rows;
  final rem = tubeCount % rows;
  return List.generate(rows, (i) => base + (i < rem ? 1 : 0));
}

TubeLayout _fit({
  required List<List<int>> candidates,
  required double width,
  required double height,
  required int capacity,
  required int colorCount,
  required String tubeSize,
  required bool isLight,
}) {
  final double containerWidth = width;
  final double containerHeight = height;

  // Keep the board off the screen edges (issue #29).
  final double minMarginX = math.max(22.0, containerWidth * 0.06);
  final double minMarginY = math.max(28.0, containerHeight * 0.05);

  final double targetAspectRatio;
  final double minAspectRatio;
  final double maxAllowedWidth;

  switch (tubeSize) {
    case 'slim':
      targetAspectRatio = 4.4;
      minAspectRatio = 3.6;
      maxAllowedWidth = 44.0;
      break;
    case 'medium':
      targetAspectRatio = 3.4;
      minAspectRatio = 2.9;
      maxAllowedWidth = 54.0;
      break;
    case 'wide':
      targetAspectRatio = 2.6;
      minAspectRatio = 2.2;
      maxAllowedWidth = 68.0;
      break;
    case 'adaptive':
    default:
      if (capacity >= 6) {
        // Six cells: let the tube grow wider (and so taller) when there is
        // room, so each cell stays tall enough to tap (issue #56).
        targetAspectRatio = 4.4;
        minAspectRatio = 3.6;
        maxAllowedWidth = 50.0;
      } else if (colorCount >= 10) {
        targetAspectRatio = 4.4;
        minAspectRatio = 3.6;
        maxAllowedWidth = 44.0;
      } else if (capacity == 5 || colorCount >= 6) {
        targetAspectRatio = 3.6;
        minAspectRatio = 3.0;
        maxAllowedWidth = 52.0;
      } else {
        targetAspectRatio = 2.8;
        minAspectRatio = 2.3;
        maxAllowedWidth = 64.0;
      }
      break;
  }

  List<int> bestRowCounts = candidates.first;
  double bestTubeWidth = 40.0;
  double bestTubeHeight = 120.0;
  double bestSpacingX = 8.0;
  double bestSpacingY = 12.0;
  double bestScore = -1.0;

  for (final rowCounts in candidates) {
    final r = rowCounts.length;
    final maxCols = rowCounts.reduce(math.max);
    if (maxCols == 0) continue;

    final availW = containerWidth - (minMarginX * 2);
    final availH = containerHeight - (minMarginY * 2);

    final double minSpacingX = (maxCols >= 5 || containerWidth < 360) ? 6.0 : 8.0;
    final double maxSpacingX = maxCols <= 3 ? 24.0 : 18.0;
    // Cafe: extra room between shelves so a lifted tube clears the row above.
    final double spacingY = isLight
        ? ((r >= 4 || containerHeight < 600) ? 16.0 : 26.0)
        : ((r >= 4 || containerHeight < 600) ? 8.0 : 12.0);

    // Few columns: let tubes grow so small levels don't float in empty space.
    final double widthBoost = maxCols <= 3 ? 1.3 : (maxCols == 4 ? 1.15 : 1.0);

    final maxWFromWidth = (availW - (maxCols - 1) * minSpacingX) / maxCols;
    final maxHFromHeight = (availH - (r - 1) * spacingY) / r;

    for (double ar = targetAspectRatio; ar >= minAspectRatio; ar -= 0.05) {
      double w = math.min(maxWFromWidth, maxHFromHeight / ar);
      w = w.clamp(18.0, maxAllowedWidth * widthBoost);
      double h = (w * ar).clamp(18.0 * ar, maxHFromHeight);
      w = h / ar;

      final totalGridW = maxCols * w + (maxCols - 1) * minSpacingX;
      final totalGridH = r * h + (r - 1) * spacingY;

      if (totalGridW > availW + 0.5 || totalGridH > availH + 0.5) continue;

      double actualSpacingX = minSpacingX;
      if (maxCols > 1) {
        final remainingWidth = availW - (maxCols * w);
        actualSpacingX = (remainingWidth / (maxCols - 1)).clamp(minSpacingX, maxSpacingX);
      }

      final widestRowW = maxCols * w + (maxCols - 1) * actualSpacingX;
      final widthUtil = widestRowW / containerWidth;

      final arCloseness =
          1.0 - ((targetAspectRatio - ar) / (targetAspectRatio - minAspectRatio + 0.001)) * 0.35;
      final double score = (w * h) * (0.3 + widthUtil * 0.7) * arCloseness;

      if (score > bestScore) {
        bestScore = score;
        bestRowCounts = rowCounts;
        bestTubeWidth = w;
        bestTubeHeight = h;
        bestSpacingX = actualSpacingX;
        bestSpacingY = spacingY;
      }
    }
  }

  // Shrink the chosen tubes slightly; the spacing stays, so the grid gains
  // margin around it instead of getting cramped.
  final w = bestTubeWidth * kTubeScale;
  final h = bestTubeHeight * kTubeScale;
  final rows = bestRowCounts.length;
  final totalH = rows * h + (rows - 1) * bestSpacingY;

  return TubeLayout(
    rowCounts: bestRowCounts,
    tubeWidth: w,
    tubeHeight: h,
    spacingX: bestSpacingX,
    spacingY: bestSpacingY,
    startY: (containerHeight - totalH) / 2,
  );
}
