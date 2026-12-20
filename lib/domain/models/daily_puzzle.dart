import 'package:material_ui/material_ui.dart';

/// The daily puzzle (#76): one puzzle per local calendar day, the same for
/// every player, made offline from the date.
@immutable
class DailyPuzzle {
  const DailyPuzzle({
    required this.dateKey,
    required this.difficulty,
    required this.colorCount,
    required this.capacity,
  });

  /// The puzzle for the local date of [date].
  factory DailyPuzzle.forDate(DateTime date) {
    final key = keyOf(date);
    switch (date.weekday) {
      case DateTime.monday:
      case DateTime.tuesday:
        return DailyPuzzle(dateKey: key, difficulty: 'Easy', colorCount: 3, capacity: 4);
      case DateTime.wednesday:
      case DateTime.thursday:
        return DailyPuzzle(dateKey: key, difficulty: 'Medium', colorCount: 6, capacity: 4);
      case DateTime.friday:
      case DateTime.saturday:
        return DailyPuzzle(dateKey: key, difficulty: 'Hard', colorCount: 9, capacity: 5);
      default:
        return DailyPuzzle(dateKey: key, difficulty: 'Super Hard', colorCount: 12, capacity: 5);
    }
  }

  factory DailyPuzzle.forKey(int dateKey) => DailyPuzzle.forDate(dateOf(dateKey));

  /// The local date as YYYYMMDD; also the puzzle's seed.
  final int dateKey;

  /// One of the random-puzzle difficulty names ('Easy', 'Medium', ...).
  final String difficulty;
  final int colorCount;
  final int capacity;

  int get seed => dateKey;

  DateTime get date => dateOf(dateKey);

  /// Where "now" comes from; tests replace it.
  static DateTime Function() clock = DateTime.now;

  static DailyPuzzle today() => DailyPuzzle.forDate(clock());

  static int keyOf(DateTime d) => d.year * 10000 + d.month * 100 + d.day;

  static DateTime dateOf(int key) => DateTime(key ~/ 10000, key ~/ 100 % 100, key % 100);

  /// The key of the day before [key].
  static int previousKey(int key) {
    final d = dateOf(key);
    return keyOf(DateTime(d.year, d.month, d.day - 1));
  }
}

/// A finished daily puzzle: the first completion of that day counts.
@immutable
class DailyRecord {
  const DailyRecord({required this.moves, required this.stars, required this.completedAtMs});

  final int moves;
  final int stars;
  final int completedAtMs;

  Map<String, int> toMap() => {'moves': moves, 'stars': stars, 'completedAt': completedAtMs};

  static DailyRecord? fromMap(Object? raw) {
    if (raw is! Map) return null;
    final moves = raw['moves'];
    final stars = raw['stars'];
    if (moves is! num || stars is! num) return null;
    final at = raw['completedAt'];
    return DailyRecord(
      moves: moves.toInt(),
      stars: stars.toInt(),
      completedAtMs: at is num ? at.toInt() : 0,
    );
  }
}

/// Streak counting over the days that have a [DailyRecord].
class DailyStreak {
  DailyStreak._();

  /// Days in a row up to [todayKey]. If today isn't solved yet, a run that
  /// ended yesterday still counts (the player can extend it today).
  static int current(Set<int> solvedKeys, int todayKey) {
    var key = solvedKeys.contains(todayKey) ? todayKey : DailyPuzzle.previousKey(todayKey);
    var count = 0;
    while (solvedKeys.contains(key)) {
      count++;
      key = DailyPuzzle.previousKey(key);
    }
    return count;
  }

  /// The longest run of consecutive days in [solvedKeys].
  static int longest(Set<int> solvedKeys) {
    var best = 0;
    for (final key in solvedKeys) {
      // Count only from the start of each run.
      if (solvedKeys.contains(DailyPuzzle.previousKey(key))) continue;
      var run = 0;
      var d = DailyPuzzle.dateOf(key);
      while (solvedKeys.contains(DailyPuzzle.keyOf(d))) {
        run++;
        d = DateTime(d.year, d.month, d.day + 1);
      }
      if (run > best) best = run;
    }
    return best;
  }
}

/// What the home card and the complete dialog show.
@immutable
class DailySummary {
  const DailySummary({
    required this.puzzle,
    required this.todayRecord,
    required this.streak,
    required this.bestStreak,
    required this.solvedKeys,
    required this.hasSavedGame,
  });

  final DailyPuzzle puzzle;
  final DailyRecord? todayRecord;
  final int streak;
  final int bestStreak;
  final Set<int> solvedKeys;

  /// An unfinished game of today's puzzle is saved.
  final bool hasSavedGame;

  bool get isSolvedToday => todayRecord != null;

  /// Keys of this week, Monday first, for the attendance row.
  List<int> get weekKeys {
    final d = puzzle.date;
    final monday = DateTime(d.year, d.month, d.day - (d.weekday - DateTime.monday));
    return List.generate(7, (i) => DailyPuzzle.keyOf(DateTime(monday.year, monday.month, monday.day + i)));
  }
}
