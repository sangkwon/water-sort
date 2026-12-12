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
  });

  final List<int> rowCounts;
  final double tubeWidth;
  final double tubeHeight;
  final double spacingX;
  final double spacingY;
  final double startY;

  int get columns => rowCounts.reduce(math.max);
}

/// Tubes are drawn a little smaller than the largest size that fits, so the
/// board has breathing room (issue #29).
const double kTubeScale = 0.9;

/// Lays out [tubeCount] tubes in a [width] x [height] board.
///
/// [extraTubes] is how many of them are empty tubes the player added during
/// the level (they are the last ones). Those must not reshuffle the board
/// (issue #29): the level's own tubes are laid out as usual, the column count
/// is kept, and the added tubes fill the last row's free slots or start a new
/// row. Tubes only get smaller when a new row needs the room.
TubeLayout computeTubeLayout({
  required double width,
  required double height,
  required int tubeCount,
  required int capacity,
  required int colorCount,
  required String tubeSize,
  required bool isLight,
  int extraTubes = 0,
}) {
  final int extra = extraTubes.clamp(0, math.max(0, tubeCount - 1));
  if (extra > 0) {
    final base = computeTubeLayout(
      width: width,
      height: height,
      tubeCount: tubeCount - extra,
      capacity: capacity,
      colorCount: colorCount,
      tubeSize: tubeSize,
      isLight: isLight,
    );
    final cols = base.columns;
    final rows = [...base.rowCounts];
    for (int i = 0; i < extra; i++) {
      if (rows.last < cols) {
        rows[rows.length - 1]++;
      } else {
        rows.add(1);
      }
    }
    return _fit(
      candidates: [rows],
      width: width,
      height: height,
      capacity: capacity,
      colorCount: colorCount,
      tubeSize: tubeSize,
      isLight: isLight,
    );
  }

  final List<int> candidateRows = [];
  if (tubeCount <= 4) {
    candidateRows.add(1);
  } else if (tubeCount <= 8) {
    candidateRows.addAll([2, capacity >= 6 ? 3 : 2]);
  } else if (tubeCount <= 12) {
    candidateRows.addAll([2, 3]);
  } else if (tubeCount <= 16) {
    candidateRows.addAll([3, 4]);
  } else {
    candidateRows.addAll([4, 5]);
  }

  List<int> evenRows(int r) {
    final base = tubeCount ~/ r;
    final rem = tubeCount % r;
    return List.generate(r, (i) => base + (i < rem ? 1 : 0));
  }

  return _fit(
    candidates: [for (final r in candidateRows) evenRows(r)],
    width: width,
    height: height,
    capacity: capacity,
    colorCount: colorCount,
    tubeSize: tubeSize,
    isLight: isLight,
  );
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
      if (capacity >= 6 || colorCount >= 10) {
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
