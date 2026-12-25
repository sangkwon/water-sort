/// An unfinished game as the game screen saves it, on its way through a backup
/// file (#169).
abstract final class SavedGame {
  static const _requiredInts = ['moveCount', 'optimalMoves'];
  static const _optionalInts = [
    'levelNumber',
    'randomSeed',
    'randomColorCount',
    'randomCapacity',
    'dailyDate',
    'hintsUsed',
    'extraTubesAdded',
  ];

  /// A copy of [raw] the game screen can open, or null when it could not. A
  /// game that does not open would leave Continue on an error screen.
  static Map<String, dynamic>? read(Object? raw) {
    if (raw is! Map) return null;
    final game = _copy(raw) as Map<String, dynamic>;
    final history = game['moveHistory'];
    final isValid = _requiredInts.every((key) => game[key] is int) &&
        _optionalInts.every((key) => game[key] is int?) &&
        game['isRandomMode'] is bool &&
        game['randomDifficulty'] is String? &&
        // A random game may have no level number, a level always has one.
        (game['isRandomMode'] == true || game['levelNumber'] is int) &&
        _isBoard(game['tubes']) &&
        history is List &&
        history.every((move) => move is Map && move['moveCount'] is int && _isBoard(move['tubes']));
    return isValid ? game : null;
  }

  static bool _isBoard(Object? tubes) => tubes is List && tubes.isNotEmpty && tubes.every(_isTube);

  static bool _isTube(Object? tube) {
    if (tube is! Map) return false;
    final colors = tube['colors'];
    final capacity = tube['capacity'];
    return colors is List &&
        colors.every((color) => color is int) &&
        capacity is int &&
        colors.length <= capacity;
  }

  /// JSON only has text keys and one kind of number.
  static Object? _copy(Object? value) => switch (value) {
        final Map<dynamic, dynamic> map => <String, dynamic>{
            for (final e in map.entries) e.key.toString(): _copy(e.value),
          },
        final List<dynamic> list => <dynamic>[for (final e in list) _copy(e)],
        final double number when number == number.truncateToDouble() => number.toInt(),
        _ => value,
      };
}
