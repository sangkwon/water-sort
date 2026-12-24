import 'dart:math';
import 'dart:typed_data';

import 'package:material_ui/material_ui.dart';

import 'package:watersort/domain/models/game_level.dart';
import 'package:watersort/domain/models/ice_tubes.dart';
import 'package:watersort/domain/models/tube.dart';
import 'package:watersort/ui/core/theme/app_colors.dart';

class LevelGenerator {
  static const int _baseColors = 3;
  static const int _maxColors = 16;

  /// Most colours a level may have for its tube capacity, so a tube's cells
  /// stay tall enough to tap and tell apart on a phone (issue #56). Fixed
  /// numbers, not the screen size, so a level is the same on every device.
  static const Map<int, int> maxColorsForCapacity = {4: 16, 5: 10, 6: 9};

  /// From this level on every level has [_hardVacant] empty tubes, so the
  /// levels keep getting harder (issue #134).
  static const int _hardFromLevel = 34;
  static const int _hardVacant = 2;

  GameLevel generate(int levelNumber) {
    final random = Random(levelNumber);
    final capacity = _getCapacity(levelNumber);
    final colorCount = _capColors(_getColorCount(levelNumber), capacity);
    final vacant = levelNumber >= _hardFromLevel
        ? _hardVacant
        : _getVacantCount(colorCount);
    final tubeCount = colorCount + vacant;

    final colors = _pickColors(colorCount, random);

    final (tubes, iceTubes) = _generatePuzzle(
      colorCount: colorCount,
      tubeCount: tubeCount,
      capacity: capacity,
      colors: colors,
      random: random,
      levelNumber: levelNumber,
      iceCount: IceTubes.countFor(levelNumber),
    );

    return GameLevel(
      levelNumber: levelNumber,
      tubes: tubes,
      iceTubes: iceTubes,
      optimalMoves: _getPredefinedOptimalMoves(colorCount, capacity, levelNumber),
    );
  }

  int _getCapacity(int levelNumber) {
    if (levelNumber > 0) {
      if (levelNumber % 10 == 0) return 6;
      if (levelNumber % 5 == 0) return 5;
    }
    return 4;
  }

  GameLevel generateRandom({
    required int colorCount,
    required int seed,
    int capacity = 4,
    int iceCount = 0,
  }) {
    final random = Random(seed);
    final tubeCount = colorCount + _getVacantCount(colorCount);

    final colors = _pickColors(colorCount, random);

    final (tubes, iceTubes) = _generatePuzzle(
      colorCount: colorCount,
      tubeCount: tubeCount,
      capacity: capacity,
      colors: colors,
      random: random,
      levelNumber: -1,
      iceCount: iceCount,
    );

    return GameLevel(
      levelNumber: -1,
      tubes: tubes,
      iceTubes: iceTubes,
      optimalMoves: _getPredefinedOptimalMoves(colorCount, capacity, seed),
    );
  }

  int _getPredefinedOptimalMoves(int colorCount, int capacity, int seed) {
    final random = Random(seed);
    final baseMoves = (colorCount * capacity * 1.2).round();
    final variance = random.nextInt(5) - 2;
    return baseMoves + variance;
  }

  int _getColorCount(int level) {
    final count = _baseColors + (level - 1) ~/ 3;
    return count.clamp(_baseColors, _maxColors);
  }

  int _getVacantCount(int colorCount) {
    if (colorCount <= 4) return 1;
    if (colorCount <= 8) return 2;
    if (colorCount <= 12) return 2;
    return 3;
  }

  static int _capColors(int colorCount, int capacity) =>
      min(colorCount, maxColorsForCapacity[capacity] ?? colorCount);

  List<Color> _pickColors(int count, Random random) {
    final indices = List.generate(AppColors.waterColors.length, (i) => i)
      ..shuffle(random);
    return indices.take(count).map((i) => AppColors.waterColors[i]).toList();
  }

  /// The dealt tubes and which of them start frozen ([iceCount], #138).
  (List<Tube>, Set<int>) _generatePuzzle({
    required int colorCount,
    required int tubeCount,
    required int capacity,
    required List<Color> colors,
    required Random random,
    required int levelNumber,
    required int iceCount,
  }) {
    while (true) {
      final List<List<Color>> chunks = [];
      for (final color in colors) {
        if (levelNumber > 0 && levelNumber <= 3 && capacity == 4) {
          chunks.add([color, color]);
          chunks.add([color, color]);
        } else if (levelNumber > 0 && levelNumber <= 6 && capacity == 4) {
          if (random.nextBool()) {
            chunks.add([color, color]);
            chunks.add([color, color]);
          } else {
            chunks.add([color]);
            chunks.add([color]);
            chunks.add([color]);
            chunks.add([color]);
          }
        } else {
          for (int c = 0; c < capacity; c++) {
            chunks.add([color]);
          }
        }
      }

      chunks.shuffle(random);
      final colorSegments = chunks.expand((chunk) => chunk).toList();

      final tubeColors = List.generate(
        tubeCount,
        (index) => <Color>[],
      );

      int segmentIndex = 0;
      for (int i = 0; i < colorCount; i++) {
        for (int j = 0; j < capacity; j++) {
          if (segmentIndex < colorSegments.length) {
            tubeColors[i].add(colorSegments[segmentIndex]);
            segmentIndex++;
          }
        }
      }

      final candidateTubes = tubeColors
          .map((cList) => Tube(colors: cList, capacity: capacity))
          .toList();

      // An ice level keeps the deal it would have without ice, unless no
      // choice of frozen tubes leaves that deal solvable.
      if (_isSolvable(candidateTubes)) {
        if (iceCount == 0) return (candidateTubes, const {});
        final iceTubes = _pickIceTubes(candidateTubes, colorCount, iceCount, random);
        if (iceTubes != null) return (candidateTubes, iceTubes);
      }
    }
  }

  /// Picks [count] of the [filled] first tubes to freeze so that [tubes] can
  /// still be solved, or null when none of the picks tried works.
  Set<int>? _pickIceTubes(List<Tube> tubes, int filled, int count, Random random) {
    // A tube dealt complete would melt the ice before the first move.
    if (tubes.any((t) => t.isSolved)) return null;
    final order = List.generate(filled, (i) => i)..shuffle(random);
    for (int start = 0; start < filled; start++) {
      final pick = {for (int k = 0; k < count; k++) order[(start + k) % filled]};
      if (_isSolvable(tubes, iceTubes: pick)) return pick;
    }
    return null;
  }

  /// Whether a depth-first search finishes [initialTubes] within 5000 boards.
  ///
  /// It decides which shuffle a level gets, so its move order and limit must
  /// not change: that would change existing levels. It runs on the UI thread,
  /// many times for a late level, so it works on one byte buffer instead of
  /// copying tubes (issue #134).
  ///
  /// [iceTubes] stay out of play until another tube is complete (#138).
  bool _isSolvable(List<Tube> initialTubes, {Set<int> iceTubes = const {}}) {
    final tubeCount = initialTubes.length;
    final capacity = initialTubes.first.capacity;
    final colorIds = <Color, int>{};
    // Tube i is cells[i * capacity ...], bottom first; 0 is an empty cell.
    final cells = Uint8List(tubeCount * capacity);
    final sizes = Uint8List(tubeCount);
    for (int i = 0; i < tubeCount; i++) {
      final colors = initialTubes[i].colors;
      sizes[i] = colors.length;
      for (int j = 0; j < colors.length; j++) {
        cells[i * capacity + j] = colorIds.putIfAbsent(colors[j], () => colorIds.length + 1);
      }
    }
    final visited = <String>{};

    /// How many cells of the same colour lie on top of tube [i].
    int topRun(int i) {
      final base = i * capacity;
      final size = sizes[i];
      final color = cells[base + size - 1];
      int run = 1;
      while (run < size && cells[base + size - 1 - run] == color) {
        run++;
      }
      return run;
    }

    void move(int from, int to, int count, int color) {
      for (int k = 0; k < count; k++) {
        cells[from * capacity + --sizes[from]] = 0;
        cells[to * capacity + sizes[to]++] = color;
      }
    }

    bool isComplete() {
      for (int i = 0; i < tubeCount; i++) {
        if (sizes[i] == 0) continue;
        if (sizes[i] != capacity || topRun(i) != capacity) return false;
      }
      return true;
    }

    bool hasCompleteTube() {
      for (int i = 0; i < tubeCount; i++) {
        if (sizes[i] == capacity && topRun(i) == capacity) return true;
      }
      return false;
    }

    bool dfs() {
      if (visited.length > 5000) return false;
      if (!visited.add(String.fromCharCodes(cells))) return false;
      if (isComplete()) return true;
      final frozen = iceTubes.isEmpty || hasCompleteTube() ? const <int>{} : iceTubes;

      for (int from = 0; from < tubeCount; from++) {
        if (sizes[from] == 0 || frozen.contains(from)) continue;
        final color = cells[from * capacity + sizes[from] - 1];
        final run = topRun(from);
        final isSingleColor = run == sizes[from];

        for (int to = 0; to < tubeCount; to++) {
          if (from == to || frozen.contains(to)) continue;
          final toSize = sizes[to];
          if (toSize == capacity) continue;
          if (toSize == 0) {
            if (isSingleColor) continue;
          } else if (cells[to * capacity + toSize - 1] != color) {
            continue;
          }

          final count = min(run, capacity - toSize);
          move(from, to, count, color);
          final solved = dfs();
          move(to, from, count, color);
          if (solved) return true;
        }
      }
      return false;
    }

    return dfs();
  }
}
