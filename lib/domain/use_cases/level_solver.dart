import 'dart:math';
import 'package:flutter/foundation.dart';
import 'package:material_ui/material_ui.dart';
import 'package:watersort/domain/models/covered_tubes.dart';
import 'package:watersort/domain/models/ice_tubes.dart';
import 'package:watersort/domain/models/long_tube.dart';
import 'package:watersort/domain/models/tube.dart';

class WaterSortMove {
  final int fromIndex;
  final int toIndex;
  WaterSortMove({required this.fromIndex, required this.toIndex});
}

class LevelSolver {
  /// [iceTubes] are the tubes that started frozen (#138), [covers] those that
  /// started covered with the colour on each cloth (#139), [onlyColors] those
  /// that take one colour only (#140), the long tube among them (#149).
  List<WaterSortMove>? solve(
    List<Tube> initialTubes, {
    Set<int> iceTubes = const {},
    Map<int, Color> covers = const {},
    Map<int, Color> onlyColors = const {},
    int maxVisited = 150000,
  }) {
    final visited = <String>{};
    final longColor = LongTube.colorIn(initialTubes, onlyColors);
    List<WaterSortMove>? result;

    String serializeState(List<Tube> tubes) {
      final keys = tubes.indexed.map((entry) {
        final (i, t) = entry;
        // A colour-only tube isn't interchangeable with one that takes any
        // colour, even with water in it: it may be emptied again.
        final only = onlyColors.containsKey(i) ? '!${onlyColors[i]!.toARGB32()}' : '';
        if (t.isEmpty) return 'E$only:${t.capacity}';
        final cStr = t.colors.map((c) => c.toARGB32().toRadixString(16)).join(',');
        // A locked tube isn't interchangeable with one that can be used.
        final lock = _isLocked(i, tubes, iceTubes, covers) ? '*' : '';
        return '$lock$only$cStr:${t.capacity}';
      }).toList()..sort();
      return keys.join('|');
    }

    bool isComplete(List<Tube> tubes) {
      return tubes.every((t) => t.isEmpty || LongTube.isCompleted(t, longColor));
    }

    bool dfs(List<Tube> currentTubes, List<WaterSortMove> path) {
      if (visited.length >= maxVisited || path.length >= 150) return false;

      if (isComplete(currentTubes)) {
        result = List.from(path);
        return true;
      }

      final stateKey = serializeState(currentTubes);
      if (visited.contains(stateKey)) return false;
      visited.add(stateKey);

      final moves = _getValidMoves(currentTubes, iceTubes, covers, onlyColors);

      for (final move in moves) {
        if (path.isNotEmpty) {
          final lastMove = path.last;
          if (lastMove.fromIndex == move.toIndex && lastMove.toIndex == move.fromIndex) {
            continue;
          }
        }

        final nextTubes = _performPour(currentTubes, move.fromIndex, move.toIndex);
        if (nextTubes != null) {
          path.add(move);
          if (dfs(nextTubes, path)) return true;
          path.removeLast();
        }
      }

      return false;
    }

    try {
      dfs(initialTubes, []);
    } catch (_) {
      return null;
    }
    return result;
  }

  static List<WaterSortMove>? solveSync(
    List<Tube> tubes, {
    Set<int> iceTubes = const {},
    Map<int, Color> covers = const {},
    Map<int, Color> onlyColors = const {},
  }) {
    try {
      return LevelSolver().solve(tubes, iceTubes: iceTubes, covers: covers, onlyColors: onlyColors);
    } catch (_) {
      return null;
    }
  }

  static List<WaterSortMove>? _solveBoard(
          (List<Tube>, Set<int>, Map<int, Color>, Map<int, Color>) board) =>
      solveSync(board.$1, iceTubes: board.$2, covers: board.$3, onlyColors: board.$4);

  static Future<List<WaterSortMove>?> solveAsync(
    List<Tube> tubes, {
    Set<int> iceTubes = const {},
    Map<int, Color> covers = const {},
    Map<int, Color> onlyColors = const {},
    Duration timeout = const Duration(seconds: 4),
  }) async {
    try {
      return await compute(_solveBoard, (tubes, iceTubes, covers, onlyColors)).timeout(
        timeout,
        onTimeout: () => null,
      );
    } catch (_) {
      return null;
    }
  }

  static bool _isLocked(int i, List<Tube> tubes, Set<int> iceTubes, Map<int, Color> covers) =>
      IceTubes.isFrozen(i, tubes, iceTubes) || CoveredTubes.isCovered(i, tubes, covers);

  List<WaterSortMove> _getValidMoves(
      List<Tube> tubes, Set<int> iceTubes, Map<int, Color> covers, Map<int, Color> onlyColors) {
    final locked = {
      for (final i in iceTubes.followedBy(covers.keys))
        if (_isLocked(i, tubes, iceTubes, covers)) i,
    };
    final longColor = LongTube.colorIn(tubes, onlyColors);
    final moves = <_ScoredMove>[];
    int firstEmptyIndex = -1;
    for (int i = 0; i < tubes.length; i++) {
      if (tubes[i].isEmpty && !onlyColors.containsKey(i)) {
        firstEmptyIndex = i;
        break;
      }
    }

    for (int i = 0; i < tubes.length; i++) {
      final fromTube = tubes[i];
      if (fromTube.isEmpty || LongTube.isCompleted(fromTube, longColor) || locked.contains(i)) continue;
      if (LongTube.isLong(fromTube)) continue;

      final colorToMove = fromTube.topColor!;
      int countToMove = 0;
      for (int k = fromTube.colors.length - 1; k >= 0; k--) {
        if (fromTube.colors[k] == colorToMove) {
          countToMove++;
        } else {
          break;
        }
      }

      final fromIsMono = fromTube.colors.every((c) => c == colorToMove);

      for (int j = 0; j < tubes.length; j++) {
        if (i == j || locked.contains(j)) continue;
        final toTube = tubes[j];

        if (toTube.isFull) continue;

        // Water for the long tube is never of use elsewhere and always fits, so
        // no other move has to be tried.
        if (LongTube.isLong(toTube) && onlyColors[j] == colorToMove) {
          return [WaterSortMove(fromIndex: i, toIndex: j)];
        }

        if (toTube.isEmpty) {
          if (onlyColors.containsKey(j)) {
            // Worth it even for a tube of one colour: that frees a tube any
            // colour can go into.
            if (onlyColors[j] != colorToMove) continue;
          } else {
            if (fromIsMono) continue;
            if (j != firstEmptyIndex) continue;
          }
        } else {
          if (toTube.topColor != colorToMove) continue;
        }

        final space = toTube.capacity - toTube.colors.length;
        final pourCount = min(countToMove, space);
        if (pourCount == 0) continue;

        int score = 0;
        final willSolveTarget = (toTube.colors.length + pourCount == toTube.capacity) &&
            (toTube.isEmpty || toTube.colors.every((c) => c == colorToMove));
        final willEmptySource = (fromTube.colors.length == pourCount);
        final willRevealNewColor = !willEmptySource && countToMove == pourCount;

        if (willSolveTarget) {
          score += 150;
        } else if (willEmptySource) {
          score += 80;
        } else if (willRevealNewColor) {
          score += 50;
        } else if (!toTube.isEmpty) {
          if (pourCount == countToMove) {
            score += 35;
          } else {
            score += 10;
          }
        } else {
          if (fromTube.colors.length - pourCount > 0) {
            score += 25;
          } else {
            score += 5;
          }
        }

        moves.add(_ScoredMove(move: WaterSortMove(fromIndex: i, toIndex: j), score: score));
      }
    }

    moves.sort((a, b) => b.score.compareTo(a.score));
    return moves.map((m) => m.move).toList();
  }

  List<Tube>? _performPour(List<Tube> tubes, int fromIndex, int toIndex) {
    final fromTube = tubes[fromIndex];
    final toTube = tubes[toIndex];
    if (fromTube.isEmpty || toTube.isFull) return null;
    final colorToMove = fromTube.topColor!;
    if (!toTube.canReceive(colorToMove)) return null;

    int countToMove = 0;
    for (int i = fromTube.colors.length - 1; i >= 0; i--) {
      if (fromTube.colors[i] == colorToMove) {
        countToMove++;
      } else {
        break;
      }
    }

    final availableSpace = toTube.capacity - toTube.colors.length;
    final pourCount = min(countToMove, availableSpace);
    if (pourCount == 0) return null;

    final newFromColors = List<Color>.from(fromTube.colors)
      ..removeRange(fromTube.colors.length - pourCount, fromTube.colors.length);
    final newToColors = List<Color>.from(toTube.colors)
      ..addAll(List.filled(pourCount, colorToMove));

    final newTubes = List<Tube>.from(tubes);
    newTubes[fromIndex] = fromTube.copyWith(colors: newFromColors);
    newTubes[toIndex] = toTube.copyWith(colors: newToColors);
    return newTubes;
  }
}

class _ScoredMove {
  final WaterSortMove move;
  final int score;
  _ScoredMove({required this.move, required this.score});
}
