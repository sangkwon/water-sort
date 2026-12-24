import 'dart:collection';
import 'dart:math';

import 'package:material_ui/material_ui.dart' show Color;
import 'package:watersort/domain/models/game_level.dart';
import 'package:watersort/domain/models/tube.dart';

/// Upper bound on board states explored by [isLevelStuck].
///
/// A dead end (e.g. only one move left, and after it only the move back) has a
/// handful of reachable states, so a small bound is enough to prove it. When
/// the bound is hit the board is treated as not stuck, so a large but solvable
/// position is never reported as stuck. It runs on every move, so it is kept
/// small (about 6 ms for a late level on a desktop test run).
const int kStuckSearchLimit = 500;

/// Detects a "stuck" board: the level isn't complete and no sequence of moves
/// from here can complete it.
///
/// This covers boards with no useful move at all, and boards where the only
/// moves just cycle back and forth between the same few states. It explores
/// every state reachable from [level] (up to [searchLimit] states); the board
/// is stuck only if that search finishes without reaching a completed board.
///
/// Moving a single-color tube as a whole into an empty tube only swaps tube
/// positions, so it doesn't count as a move.
///
/// A frozen tube takes no part until another tube is complete (#138), a covered
/// one until the colour on its cloth is (#139).
bool isLevelStuck(GameLevel level, {int searchLimit = kStuckSearchLimit}) {
  if (level.isComplete) return false;
  final tubes = level.tubes;

  // Fast path: no useful move at all.
  var hasMove = false;
  for (int from = 0; from < tubes.length && !hasMove; from++) {
    if (level.isLocked(from)) continue;
    for (int to = 0; to < tubes.length; to++) {
      if (from != to && !level.isLocked(to) && _isUsefulMove(tubes[from], tubes[to])) {
        hasMove = true;
        break;
      }
    }
  }
  if (!hasMove) return true;

  return !_canReachCompletion(tubes, level.iceTubes, level.covers, searchLimit);
}

bool _isUsefulMove(Tube from, Tube to) {
  final color = from.topColor;
  if (color == null || !to.canReceive(color)) return false;
  final isSingleColor = from.colors.every((c) => c == color);
  if (to.isEmpty && isSingleColor) return false;
  return true;
}

/// Breadth-first search over reachable boards. Returns true when a completed
/// board is found or the search is cut off by [limit] (unknown: assume
/// solvable), false only when every reachable board was checked.
bool _canReachCompletion(
    List<Tube> tubes, Set<int> iceTubes, Map<int, Color> covers, int limit) {
  final colorIds = <int, int>{};
  final start = [
    for (final t in tubes) [for (final c in t.colors) colorIds.putIfAbsent(c.toARGB32(), () => colorIds.length)],
  ];
  final capacities = [for (final t in tubes) t.capacity];

  // A colour not on the board gets an id no cell has: that cloth stays on.
  final locks = (
    ice: iceTubes,
    covers: {for (final e in covers.entries) e.key: colorIds[e.value.toARGB32()] ?? -1},
  );

  final visited = <String>{_key(start, capacities, locks)};
  final queue = Queue<List<List<int>>>()..add(start);

  while (queue.isNotEmpty) {
    final state = queue.removeFirst();
    for (final next in _nextStates(state, capacities, locks)) {
      if (_isComplete(next, capacities)) return true;
      if (!visited.add(_key(next, capacities, locks))) continue;
      if (visited.length > limit) return true;
      queue.add(next);
    }
  }
  return false;
}

Iterable<List<List<int>>> _nextStates(List<List<int>> state, List<int> capacities, _Locks locks) sync* {
  final locked = _locked(state, capacities, locks);
  for (int from = 0; from < state.length; from++) {
    final src = state[from];
    if (src.isEmpty || locked.contains(from)) continue;
    final color = src.last;
    var run = 0;
    for (int k = src.length - 1; k >= 0 && src[k] == color; k--) {
      run++;
    }
    final srcIsSingleColor = run == src.length;
    // A full single-color tube is solved (capped) and can't be poured from.
    if (srcIsSingleColor && src.length == capacities[from]) continue;

    var triedEmpty = false;
    for (int to = 0; to < state.length; to++) {
      if (to == from || locked.contains(to)) continue;
      final dst = state[to];
      final space = capacities[to] - dst.length;
      if (space <= 0) continue;
      if (dst.isEmpty) {
        // Pouring into any empty tube gives the same board up to tube order.
        if (srcIsSingleColor || triedEmpty) continue;
        triedEmpty = true;
      } else if (dst.last != color) {
        continue;
      }
      final count = min(run, space);
      final next = List<List<int>>.of(state);
      next[from] = src.sublist(0, src.length - count);
      next[to] = [...dst, for (int i = 0; i < count; i++) color];
      yield next;
    }
  }
}

bool _isComplete(List<List<int>> state, List<int> capacities) {
  for (int i = 0; i < state.length; i++) {
    final t = state[i];
    if (t.isEmpty) continue;
    if (!_isTubeSolved(t, capacities[i])) return false;
  }
  return true;
}

bool _isTubeSolved(List<int> tube, int capacity) =>
    tube.length == capacity && tube.every((c) => c == tube.first);

/// Tubes that started frozen, and tubes that started covered with the colour id
/// on each cloth.
typedef _Locks = ({Set<int> ice, Map<int, int> covers});

/// The tubes still frozen or covered in [state].
Set<int> _locked(List<List<int>> state, List<int> capacities, _Locks locks) {
  if (locks.ice.isEmpty && locks.covers.isEmpty) return const {};
  final solved = {
    for (int i = 0; i < state.length; i++)
      if (_isTubeSolved(state[i], capacities[i])) state[i].first,
  };
  return {
    if (solved.isEmpty) ...locks.ice,
    for (final e in locks.covers.entries)
      if (!solved.contains(e.value)) e.key,
  };
}

/// Tube order doesn't matter, so tubes are sorted to merge equivalent boards.
/// A locked tube is marked: it isn't interchangeable with one that can be used.
String _key(List<List<int>> state, List<int> capacities, _Locks locks) {
  final locked = _locked(state, capacities, locks);
  final parts = [for (int i = 0; i < state.length; i++) '${locked.contains(i) ? '*' : ''}${capacities[i]}:${state[i].join(',')}']..sort();
  return parts.join('|');
}
