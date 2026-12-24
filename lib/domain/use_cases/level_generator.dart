import 'dart:math';
import 'dart:typed_data';

import 'package:material_ui/material_ui.dart';

import 'package:watersort/domain/models/color_only_tubes.dart';
import 'package:watersort/domain/models/covered_tubes.dart';
import 'package:watersort/domain/models/game_level.dart';
import 'package:watersort/domain/models/ice_tubes.dart';
import 'package:watersort/domain/models/long_tube.dart';
import 'package:watersort/domain/models/tube.dart';
import 'package:watersort/domain/use_cases/level_solver.dart';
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
    if (LongTube.appliesTo(levelNumber)) return _generateLong(levelNumber);
    final random = Random(levelNumber);
    final capacity = _getCapacity(levelNumber);
    final colorCount = _capColors(_getColorCount(levelNumber), capacity);
    final vacant = levelNumber >= _hardFromLevel
        ? _hardVacant
        : _getVacantCount(colorCount);
    final tubeCount = colorCount + vacant;

    final colors = _pickColors(colorCount, random);

    final (:tubes, :iceTubes, :covers, :onlyColors) = _generatePuzzle(
      colorCount: colorCount,
      tubeCount: tubeCount,
      capacity: capacity,
      colors: colors,
      random: random,
      levelNumber: levelNumber,
      iceCount: IceTubes.countFor(levelNumber),
      covered: CoveredTubes.appliesTo(levelNumber),
      colorOnly: ColorOnlyTubes.appliesTo(levelNumber),
    );

    return GameLevel(
      levelNumber: levelNumber,
      tubes: tubes,
      iceTubes: iceTubes,
      covers: covers,
      onlyColors: onlyColors,
      optimalMoves: _getPredefinedOptimalMoves(colorCount, capacity, levelNumber),
    );
  }

  /// Boards searched per deal of a long tube level before trying another one.
  static const int _longTubeSearchLimit = 3000;

  /// A level with the long tube (#149): every ordinary tube starts full, so the
  /// first move has to go into the long one.
  GameLevel _generateLong(int levelNumber) {
    const tubeCapacity = 4;
    final random = Random(levelNumber);
    final colors = _pickColors(LongTube.colorCount, random);
    final longColor = colors.firstWhere((c) => !ColorOnlyTubes.excludedColors.contains(c));
    final cells = [
      for (final color in colors)
        for (int i = 0; i < (color == longColor ? LongTube.capacity : tubeCapacity); i++) color,
    ];
    final filled = cells.length ~/ tubeCapacity;
    final onlyColors = {filled: longColor};
    while (true) {
      cells.shuffle(random);
      final tubes = [
        for (int i = 0; i < cells.length; i += tubeCapacity)
          Tube(colors: cells.sublist(i, i + tubeCapacity), capacity: tubeCapacity),
        const Tube(colors: [], capacity: LongTube.capacity),
      ];
      if (tubes.any((t) => t.isSolved)) continue;
      final moves =
          LevelSolver().solve(tubes, onlyColors: onlyColors, maxVisited: _longTubeSearchLimit);
      if (moves == null) continue;
      return GameLevel(
        levelNumber: levelNumber,
        tubes: tubes,
        onlyColors: onlyColors,
        optimalMoves: _getPredefinedOptimalMoves(filled, tubeCapacity, levelNumber),
      );
    }
  }

  int _getCapacity(int levelNumber) {
    if (levelNumber > 0) {
      if (levelNumber % 10 == 0) return 6;
      if (levelNumber % 5 == 0) return 5;
    }
    return 4;
  }

  /// Fewest colours of a random puzzle with both an ice tube and a covered one
  /// (#146). With 3, only one filled tube would be in play at the start, so no
  /// colour could ever be completed to unlock the others.
  static const int minColorsForIceAndCover = 4;

  GameLevel generateRandom({
    required int colorCount,
    required int seed,
    int capacity = 4,
    int iceCount = 0,
    bool covered = false,
  }) {
    assert(iceCount == 0 || !covered || colorCount >= minColorsForIceAndCover);
    final random = Random(seed);
    final tubeCount = colorCount + _getVacantCount(colorCount);

    final colors = _pickColors(colorCount, random);

    final (:tubes, :iceTubes, :covers, onlyColors: _) = _generatePuzzle(
      colorCount: colorCount,
      tubeCount: tubeCount,
      capacity: capacity,
      colors: colors,
      random: random,
      levelNumber: -1,
      iceCount: iceCount,
      covered: covered,
    );

    return GameLevel(
      levelNumber: -1,
      tubes: tubes,
      iceTubes: iceTubes,
      covers: covers,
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

  /// The dealt tubes, which of them start frozen ([iceCount], #138), which one
  /// starts under a cloth, with its colour ([covered], #139), and which empty
  /// one takes one colour only, with that colour ([colorOnly], #140).
  ({
    List<Tube> tubes,
    Set<int> iceTubes,
    Map<int, Color> covers,
    Map<int, Color> onlyColors,
  }) _generatePuzzle({
    required int colorCount,
    required int tubeCount,
    required int capacity,
    required List<Color> colors,
    required Random random,
    required int levelNumber,
    required int iceCount,
    bool covered = false,
    bool colorOnly = false,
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

      // A level with a special tube keeps the deal it would have without it,
      // unless no choice tried leaves that deal solvable.
      if (_isSolvable(candidateTubes)) {
        final iceTubes = iceCount == 0
            ? const <int>{}
            : _pickIceTubes(candidateTubes, colorCount, iceCount, random);
        if (iceTubes == null) continue;
        final covers = covered
            ? _pickCover(candidateTubes, colorCount, colors, iceTubes, random)
            : const <int, Color>{};
        if (covers == null) continue;
        final onlyColors = colorOnly
            ? _pickOnlyColor(candidateTubes, colors, random)
            : const <int, Color>{};
        if (onlyColors == null) continue;
        return (
          tubes: candidateTubes,
          iceTubes: iceTubes,
          covers: covers,
          onlyColors: onlyColors,
        );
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

  /// How many tube and colour pairs [_pickCover] tries on one deal. A failed
  /// try can cost a full search, so a stubborn deal is given up for a new one.
  static const int _coverTries = 12;

  /// Covers one of the [filled] first tubes with a cloth showing a colour that
  /// isn't inside it, so that [tubes] can still be solved. Null when none of
  /// the picks tried works.
  Map<int, Color>? _pickCover(
      List<Tube> tubes, int filled, List<Color> colors, Set<int> iceTubes, Random random) {
    // A colour dealt complete would take the cloth off before the first move.
    if (tubes.any((t) => t.isSolved)) return null;
    final picks = [
      for (int i = 0; i < filled; i++)
        if (!iceTubes.contains(i))
          for (final color in colors)
            if (!tubes[i].colors.contains(color)) (i, color),
    ]..shuffle(random);
    for (final (tube, color) in picks.take(_coverTries)) {
      final covers = {tube: color};
      if (_isSolvable(tubes, iceTubes: iceTubes, covers: covers)) return covers;
    }
    return null;
  }

  /// Makes the last empty tube take one colour only, so that [tubes] can still
  /// be solved, or returns null when no colour works. Colours that don't lie on
  /// top of any tube come first: the tube is then of no use right away.
  Map<int, Color>? _pickOnlyColor(List<Tube> tubes, List<Color> colors, Random random) {
    final onTop = {for (final t in tubes) t.topColor};
    // A colour dealt complete would never need the tube.
    final done = {for (final t in tubes) if (t.isSolved) t.topColor};
    final order = [
      for (final color in colors)
        if (!ColorOnlyTubes.excludedColors.contains(color) && !done.contains(color)) color,
    ]..shuffle(random);
    for (final color in [
      ...order.where((c) => !onTop.contains(c)),
      ...order.where(onTop.contains),
    ]) {
      final pick = {tubes.length - 1: color};
      if (_isSolvable(tubes, onlyColors: pick)) return pick;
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
  /// [iceTubes] stay out of play until another tube is complete (#138), and the
  /// tubes in [covers] until the colour of their cloth is (#139). The tubes in
  /// [onlyColors] take that colour only (#140).
  bool _isSolvable(
    List<Tube> initialTubes, {
    Set<int> iceTubes = const {},
    Map<int, Color> covers = const {},
    Map<int, Color> onlyColors = const {},
  }) {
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
    final coverIds = {for (final e in covers.entries) e.key: colorIds[e.value]};
    // The colour id a tube is limited to, 0 for any.
    final onlyIds = Uint8List(tubeCount);
    for (final e in onlyColors.entries) {
      onlyIds[e.key] = colorIds[e.value]!;
    }
    final hasLocks = iceTubes.isNotEmpty || covers.isNotEmpty;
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

    /// Tubes out of play on this board.
    Set<int> lockedTubes() {
      if (!hasLocks) return const {};
      final completed = {
        for (int i = 0; i < tubeCount; i++)
          if (sizes[i] == capacity && topRun(i) == capacity) cells[i * capacity],
      };
      return {
        if (completed.isEmpty) ...iceTubes,
        for (final e in coverIds.entries)
          if (!completed.contains(e.value)) e.key,
      };
    }

    bool dfs() {
      if (visited.length > 5000) return false;
      if (!visited.add(String.fromCharCodes(cells))) return false;
      if (isComplete()) return true;
      final locked = lockedTubes();

      for (int from = 0; from < tubeCount; from++) {
        if (sizes[from] == 0 || locked.contains(from)) continue;
        final color = cells[from * capacity + sizes[from] - 1];
        final run = topRun(from);
        final isSingleColor = run == sizes[from];

        for (int to = 0; to < tubeCount; to++) {
          if (from == to || locked.contains(to)) continue;
          final toSize = sizes[to];
          if (toSize == capacity) continue;
          if (toSize == 0) {
            if (onlyIds[to] == 0) {
              if (isSingleColor) continue;
            } else {
              // Worth it even for a tube of one colour: that frees a tube any
              // colour can go into. A complete tube stays where it is.
              if (onlyIds[to] != color || run == capacity) continue;
            }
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
