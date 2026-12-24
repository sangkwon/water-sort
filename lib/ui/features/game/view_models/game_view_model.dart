import 'dart:async';
import 'dart:math';

import 'package:material_ui/material_ui.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'package:watersort/data/repositories/progress_repository.dart';
import 'package:watersort/domain/models/color_only_tubes.dart';
import 'package:watersort/domain/models/covered_tubes.dart';
import 'package:watersort/domain/models/daily_puzzle.dart';
import 'package:watersort/domain/models/extra_tube_charges.dart';
import 'package:watersort/domain/models/game_level.dart';
import 'package:watersort/domain/models/hidden_water.dart';
import 'package:watersort/domain/models/ice_tubes.dart';
import 'package:watersort/domain/models/long_tube.dart';
import 'package:watersort/domain/models/tube.dart';
import 'package:watersort/domain/use_cases/level_generator.dart';
import 'package:watersort/domain/use_cases/level_solver.dart';
import 'package:watersort/domain/use_cases/stuck_detector.dart';

@immutable
class MoveSnapshot {
  const MoveSnapshot({required this.tubes, required this.moveCount});
  final List<Tube> tubes;
  final int moveCount;
}

/// A committed pour, emitted so the game view can animate it.
/// The move is applied to the level immediately; the animation is visual only,
/// so several pours can be in flight at the same time.
@immutable
class PourEvent {
  const PourEvent({
    required this.id,
    required this.fromIndex,
    required this.toIndex,
    required this.color,
    required this.count,
  });
  final int id;
  final int fromIndex;
  final int toIndex;
  final Color color;
  final int count;
}

/// A tap that was refused (on a completed, capped tube or a locked one), emitted so the
/// game view can play the error feedback.
@immutable
class BlockedTapEvent {
  const BlockedTapEvent({required this.id, required this.tubeIndex});
  final int id;
  final int tubeIndex;
}

/// The outcome of finishing a daily puzzle, for the complete dialog (#76).
@immutable
class DailyCompletion {
  const DailyCompletion({required this.summary, required this.isFirstClear, required this.isNewBest});

  final DailySummary summary;

  /// This completion was the day's first (a replay doesn't change the record).
  final bool isFirstClear;

  /// The streak just beat the previous best.
  final bool isNewBest;
}

@immutable
class GameViewModelState {
  const GameViewModelState({
    this.level,
    this.hiddenCounts = const [],
    this.isLoading = false,
    this.isComplete = false,
    this.selectedTubeIndex,
    this.lastPour,
    this.lastBlockedTap,
    this.isStuck = false,
    this.extraTubesAdded = 0,
    this.extraTubeCharges = ExtraTubeCharges.max,
    this.nextExtraTubeIn,
    this.moveCount = 0,
    this.hintsUsed = 0,
    this.error,
    this.isRandomMode = false,
    this.randomDifficulty,
    this.randomSeed,
    this.randomColorCount,
    this.randomCapacity,
    this.randomIce = false,
    this.randomCover = false,
    this.randomHiddenWater = false,
    this.dailyDate,
    this.dailyResult,
    this.moveHistory = const [],
    this.isProgressSaved = false,
    this.isSuperHardModeEnabled = false,
    this.isInstantPouringEnabled = false,
    this.isHintHelperEnabled = false,
    this.isSolvabilityIndicatorEnabled = false,
    this.isPourTargetHintEnabled = false,
    this.isIdleHintEnabled = false,
    this.isUndoDecrementsMovesEnabled = false,
    this.isSoundEffectsEnabled = true,
    this.isHolidayModeEnabled = false,
    this.isSolving = false,
  });

  final GameLevel? level;

  /// How many of the lowest cells of each tube still show `?` (#137). Empty
  /// in modes without hidden water.
  final List<int> hiddenCounts;

  /// Hidden cells at the bottom of tube [index].
  int hiddenCountOf(int index) => index < hiddenCounts.length ? hiddenCounts[index] : 0;

  final bool isLoading;
  final bool isComplete;
  final int? selectedTubeIndex;
  final PourEvent? lastPour;
  final BlockedTapEvent? lastBlockedTap;

  /// No useful move is left (see [isLevelStuck]).
  final bool isStuck;

  /// Empty tubes added to the current level (capped per level).
  final int extraTubesAdded;

  /// Add-tube charges available now, and time until the next one (null when full).
  final int extraTubeCharges;
  final Duration? nextExtraTubeIn;

  bool get isExtraTubeLimitReached => extraTubesAdded >= ExtraTubeCharges.perLevelLimit;

  bool get canAddTube =>
      level != null &&
      !isComplete &&
      !isExtraTubeLimitReached &&
      extraTubeCharges > 0;
  final int moveCount;

  /// Hints used on this board; they lower the stars (#110). Undo keeps them.
  final int hintsUsed;

  /// Stars this game earns with its moves, hints and added tubes so far.
  int get earnedStars =>
      level?.calculateStars(
        moveCount,
        hintsUsed: hintsUsed,
        extraTubesAdded: extraTubesAdded,
      ) ??
      1;
  final String? error;
  final bool isRandomMode;
  final String? randomDifficulty;
  final int? randomSeed;
  final int? randomColorCount;
  final int? randomCapacity;

  /// Special rules this random puzzle was started with (#143, #146).
  final bool randomIce;
  final bool randomCover;
  final bool randomHiddenWater;

  /// YYYYMMDD of the daily puzzle being played (#76); null in other modes.
  /// A daily game is also a random-mode game with that date as its seed.
  final int? dailyDate;

  /// Set once a daily puzzle is completed and recorded.
  final DailyCompletion? dailyResult;

  bool get isDailyMode => dailyDate != null;
  final List<MoveSnapshot> moveHistory;
  final bool isProgressSaved;
  final bool isSuperHardModeEnabled;
  final bool isInstantPouringEnabled;
  final bool isHintHelperEnabled;
  final bool isSolvabilityIndicatorEnabled;

  /// Hint Helper sub-option (#78): highlight where the picked-up tube can pour.
  final bool isPourTargetHintEnabled;

  /// Hint Helper sub-option (#78): after a pause, point at a tube to pick up.
  final bool isIdleHintEnabled;
  final bool isUndoDecrementsMovesEnabled;
  final bool isSoundEffectsEnabled;
  final bool isHolidayModeEnabled;
  final bool isSolving;

  bool get canUndo => moveHistory.isNotEmpty && !isComplete;

  /// Tubes the selected tube can pour into, when [isPourTargetHintEnabled].
  Set<int> get pourTargetIndices {
    final from = selectedTubeIndex;
    final tubes = level?.tubes;
    if (!isPourTargetHintEnabled || from == null || tubes == null || isComplete) return const {};
    if (from < 0 || from >= tubes.length) return const {};
    final color = tubes[from].topColor;
    if (color == null) return const {};
    return {
      for (int i = 0; i < tubes.length; i++)
        if (i != from && level!.canReceive(i, color)) i,
    };
  }


  GameViewModelState copyWith({
    GameLevel? level,
    List<int>? hiddenCounts,
    bool? isLoading,
    bool? isComplete,
    int? Function()? selectedTubeIndex,
    PourEvent? Function()? lastPour,
    BlockedTapEvent? Function()? lastBlockedTap,
    bool? isStuck,
    int? extraTubesAdded,
    int? extraTubeCharges,
    Duration? Function()? nextExtraTubeIn,
    int? moveCount,
    int? hintsUsed,
    String? error,
    bool? isRandomMode,
    String? randomDifficulty,
    int? randomSeed,
    int? randomColorCount,
    int? randomCapacity,
    int? dailyDate,
    DailyCompletion? Function()? dailyResult,
    List<MoveSnapshot>? moveHistory,
    bool? isProgressSaved,
    bool? isSuperHardModeEnabled,
    bool? isInstantPouringEnabled,
    bool? isHintHelperEnabled,
    bool? isSolvabilityIndicatorEnabled,
    bool? isPourTargetHintEnabled,
    bool? isIdleHintEnabled,
    bool? isUndoDecrementsMovesEnabled,
    bool? isSoundEffectsEnabled,
    bool? isHolidayModeEnabled,
    bool? isSolving,
  }) {
    return GameViewModelState(
      level: level ?? this.level,
      hiddenCounts: hiddenCounts ?? this.hiddenCounts,
      isLoading: isLoading ?? this.isLoading,
      isComplete: isComplete ?? this.isComplete,
      selectedTubeIndex:
          selectedTubeIndex != null ? selectedTubeIndex() : this.selectedTubeIndex,
      lastPour: lastPour != null ? lastPour() : this.lastPour,
      lastBlockedTap: lastBlockedTap != null ? lastBlockedTap() : this.lastBlockedTap,
      isStuck: isStuck ?? this.isStuck,
      extraTubesAdded: extraTubesAdded ?? this.extraTubesAdded,
      extraTubeCharges: extraTubeCharges ?? this.extraTubeCharges,
      nextExtraTubeIn: nextExtraTubeIn != null ? nextExtraTubeIn() : this.nextExtraTubeIn,
      moveCount: moveCount ?? this.moveCount,
      hintsUsed: hintsUsed ?? this.hintsUsed,
      error: error,
      isRandomMode: isRandomMode ?? this.isRandomMode,
      randomDifficulty: randomDifficulty ?? this.randomDifficulty,
      randomSeed: randomSeed ?? this.randomSeed,
      randomColorCount: randomColorCount ?? this.randomColorCount,
      randomCapacity: randomCapacity ?? this.randomCapacity,
      randomIce: randomIce,
      randomCover: randomCover,
      randomHiddenWater: randomHiddenWater,
      dailyDate: dailyDate ?? this.dailyDate,
      dailyResult: dailyResult != null ? dailyResult() : this.dailyResult,
      moveHistory: moveHistory ?? this.moveHistory,
      isProgressSaved: isProgressSaved ?? this.isProgressSaved,
      isSuperHardModeEnabled: isSuperHardModeEnabled ?? this.isSuperHardModeEnabled,
      isInstantPouringEnabled: isInstantPouringEnabled ?? this.isInstantPouringEnabled,
      isHintHelperEnabled: isHintHelperEnabled ?? this.isHintHelperEnabled,
      isSolvabilityIndicatorEnabled:
          isSolvabilityIndicatorEnabled ?? this.isSolvabilityIndicatorEnabled,
      isPourTargetHintEnabled: isPourTargetHintEnabled ?? this.isPourTargetHintEnabled,
      isIdleHintEnabled: isIdleHintEnabled ?? this.isIdleHintEnabled,
      isUndoDecrementsMovesEnabled: isUndoDecrementsMovesEnabled ?? this.isUndoDecrementsMovesEnabled,
      isSoundEffectsEnabled: isSoundEffectsEnabled ?? this.isSoundEffectsEnabled,
      isHolidayModeEnabled: isHolidayModeEnabled ?? this.isHolidayModeEnabled,
      isSolving: isSolving ?? this.isSolving,
    );
  }
}

class GameViewModel extends StateNotifier<GameViewModelState> {
  GameViewModel({
    required this._progressRepository,
    required this._levelGenerator,
    this.idleHintDelay = const Duration(seconds: 20),
  }) : super(const GameViewModelState()) {
    addListener(_onStateForIdleHint, fireImmediately: false);
  }

  final ProgressRepository _progressRepository;
  final LevelGenerator _levelGenerator;

  /// How long the board must sit untouched before the auto hint shows (#78).
  final Duration idleHintDelay;

  Timer? _idleHintTimer;
  Object? _idleActivityKey;

  /// Restarts the auto-hint countdown whenever the player does something:
  /// a move, a selection, an undo, an added tube or a new level.
  void _onStateForIdleHint(GameViewModelState s) {
    if (s.selectedTubeIndex != _autoHintTube) _autoHintTube = null;
    if (s.isLoading) _hintedBoard = null;
    final key = (s.level, s.selectedTubeIndex, s.isComplete, s.isLoading);
    if (key == _idleActivityKey) return;
    _idleActivityKey = key;
    _idleHintTimer?.cancel();
    _idleHintTimer = null;
    if (!s.isIdleHintEnabled || s.level == null || s.isLoading || s.isComplete) return;
    if (s.selectedTubeIndex != null) return;
    _idleHintTimer = Timer(idleHintDelay, _showIdleHint);
  }

  /// Picks up the next tube to move for the player, as if they had tapped it:
  /// their next tap on another tube pours into it. Where to pour isn't shown.
  Future<void> _showIdleHint() async {
    _idleHintTimer = null;
    if (!state.isIdleHintEnabled || state.isComplete || state.isSolving) return;
    if (state.selectedTubeIndex != null) return;
    final move = await _nextSolverMove();
    if (!mounted || move == null) return;
    if (state.selectedTubeIndex != null || state.isComplete) return;
    _pickUpHintTube(move);
    _autoHintTube = move.fromIndex;
  }

  /// Picks up the tube a hint's [move] starts from, as if the player had
  /// tapped it. Shared by the hint button and the auto hint, so their next
  /// tap on another tube pours into it.
  void _pickUpHintTube(WaterSortMove move) {
    HapticFeedback.lightImpact();
    state = state.copyWith(selectedTubeIndex: () => move.fromIndex);
  }

  /// The tube the auto hint picked up, while it is still held. The player
  /// didn't ask for it, so it counts as a hint only once poured (#110).
  int? _autoHintTube;

  /// The board the hint button was last counted on: asking again before the
  /// board changes shows the same hint, so it isn't counted twice.
  List<Tube>? _hintedBoard;

  bool get _isBoardHinted => listEquals(state.level?.tubes, _hintedBoard);

  void _countButtonHint() {
    if (_isBoardHinted) return;
    _hintedBoard = state.level!.tubes;
    state = state.copyWith(hintsUsed: state.hintsUsed + 1);
    // Save right away, so leaving without a move doesn't lose the hint. Before
    // the first move another game may still own the Continue slot (#95).
    if (state.isDailyMode || !_isOtherGameSaved()) _saveCurrentState();
  }

  @override
  void dispose() {
    _idleHintTimer?.cancel();
    super.dispose();
  }

  /// Opening a level leaves another game in the Continue slot alone: the first
  /// move replaces it (#95).
  Future<void> loadLevel(int levelNumber) => _openLevel(levelNumber);

  /// [seenHidden] carries what a restarted game had already revealed (#137).
  Future<void> _openLevel(int levelNumber, {List<int>? seenHidden}) async {
    await _loadLevel(levelNumber, seenHidden: seenHidden);
    refreshExtraTubeCharges();
  }

  Future<void> _loadLevel(int levelNumber, {List<int>? seenHidden}) async {
    state = const GameViewModelState(isLoading: true);

    try {
      final savedMap = _progressRepository.getSavedLevelState();
      if (savedMap != null &&
          savedMap['levelNumber'] == levelNumber &&
          savedMap['isRandomMode'] == false) {
        final savedTubes = (savedMap['tubes'] as List).map((t) {
          final tMap = Map<dynamic, dynamic>.from(t as Map);
          return Tube(
            colors: (tMap['colors'] as List).map((c) => Color(c as int)).toList(),
            capacity: tMap['capacity'] as int,
          );
        }).toList();

        final savedHistory = (savedMap['moveHistory'] as List).map((h) {
          final hMap = Map<dynamic, dynamic>.from(h as Map);
          final tubes = (hMap['tubes'] as List).map((t) {
            final tMap = Map<dynamic, dynamic>.from(t as Map);
            return Tube(
              colors: (tMap['colors'] as List).map((c) => Color(c as int)).toList(),
              capacity: tMap['capacity'] as int,
            );
          }).toList();
          return MoveSnapshot(
            tubes: tubes,
            moveCount: hMap['moveCount'] as int,
          );
        }).toList();

        final level = GameLevel(
          levelNumber: levelNumber,
          tubes: savedTubes,
          optimalMoves: savedMap['optimalMoves'] as int,
          iceTubes: IceTubes.fromSaved(savedMap['iceTubes'], savedTubes),
          covers: CoveredTubes.fromSaved(savedMap['covers'], savedTubes),
          onlyColors: ColorOnlyTubes.fromSaved(
            savedMap['onlyColors'],
            savedTubes,
            start: savedHistory.isEmpty ? savedTubes : savedHistory.first.tubes,
          ),
        );

        final isSuperHard = _progressRepository.isSuperHardModeEnabled();
        final isInstantPouring = _progressRepository.isInstantPouringEnabled();
        final isHintHelper = _progressRepository.isHintHelperEnabled();
        final isSolvabilityIndicator =
            isHintHelper && _progressRepository.isSolvabilityIndicatorEnabled();
        final isUndoDecrementsMoves = _progressRepository.isUndoDecrementsMovesEnabled();
        final isSoundEffects = _progressRepository.isSoundEffectsEnabled();
        final isHolidayMode = _progressRepository.isHolidayModeEnabled();

        state = GameViewModelState(
          level: level,
          hiddenCounts: HiddenWater.fromSaved(savedMap['hiddenCounts'], savedTubes),
          moveCount: savedMap['moveCount'] as int,
          hintsUsed: savedMap['hintsUsed'] as int? ?? 0,
          moveHistory: savedHistory,
          isStuck: (isHintHelper && isSolvabilityIndicator) ? isLevelStuck(level) : false,
          extraTubesAdded: savedMap['extraTubesAdded'] as int? ?? 0,
          isSuperHardModeEnabled: isSuperHard,
          isInstantPouringEnabled: isInstantPouring,
          isHintHelperEnabled: isHintHelper,
          isSolvabilityIndicatorEnabled: isSolvabilityIndicator,
          isPourTargetHintEnabled: isHintHelper && _progressRepository.isPourTargetHintEnabled(),
          isIdleHintEnabled: isHintHelper && _progressRepository.isIdleHintEnabled(),
          isUndoDecrementsMovesEnabled: isUndoDecrementsMoves,
          isSoundEffectsEnabled: isSoundEffects,
          isHolidayModeEnabled: isHolidayMode,
        );
        return;
      }

      final level = _levelGenerator.generate(levelNumber);
      final isSuperHard = _progressRepository.isSuperHardModeEnabled();
      final isInstantPouring = _progressRepository.isInstantPouringEnabled();
      final isHintHelper = _progressRepository.isHintHelperEnabled();
      final isSolvabilityIndicator =
          isHintHelper && _progressRepository.isSolvabilityIndicatorEnabled();
      final isUndoDecrementsMoves = _progressRepository.isUndoDecrementsMovesEnabled();
      final isSoundEffects = _progressRepository.isSoundEffectsEnabled();
      final isHolidayMode = _progressRepository.isHolidayModeEnabled();
      debugPrint('LOAD LEVEL: isSuperHard = $isSuperHard');
      final freshHidden = HiddenWater.initial(levelNumber, level.tubes);
      final hidden = _keepSeen(freshHidden, seenHidden);
      state = GameViewModelState(
        level: level,
        hiddenCounts: hidden,
        isSuperHardModeEnabled: isSuperHard,
        isInstantPouringEnabled: isInstantPouring,
        isHintHelperEnabled: isHintHelper,
        isSolvabilityIndicatorEnabled: isSolvabilityIndicator,
        isPourTargetHintEnabled: isHintHelper && _progressRepository.isPourTargetHintEnabled(),
        isIdleHintEnabled: isHintHelper && _progressRepository.isIdleHintEnabled(),
        isUndoDecrementsMovesEnabled: isUndoDecrementsMoves,
        isSoundEffectsEnabled: isSoundEffects,
        isHolidayModeEnabled: isHolidayMode,
      );
      _saveSeenHidden(hidden, freshHidden);
    } catch (e) {
      state = state.copyWith(isLoading: false, error: 'Failed to load level: $e');
    }
  }

  /// [fresh] hidden cells less what a restarted game had already shown. An
  /// added tube is gone after a restart, so [seen] can be longer.
  static List<int> _keepSeen(List<int> fresh, List<int>? seen) => seen == null
      ? fresh
      : [
          for (int i = 0; i < fresh.length; i++)
            i < seen.length ? min(fresh[i], seen[i]) : fresh[i],
        ];

  /// Keeps what was seen even when the player leaves before the first move.
  void _saveSeenHidden(List<int> hidden, List<int> fresh) {
    if (!listEquals(hidden, fresh) && !_isOtherGameSaved()) _saveCurrentState();
  }

  Future<void> loadRandomLevel(
    String difficulty, {
    int? colorCount,
    int? capacity,
    int? seed,
    bool ice = false,
    bool cover = false,
    bool hiddenWater = false,
    List<int>? seenHidden,
  }) async {
    await _loadRandomLevel(
      difficulty,
      colorCount: colorCount,
      capacity: capacity,
      seed: seed,
      ice: ice,
      cover: cover,
      hiddenWater: hiddenWater,
      seenHidden: seenHidden,
    );
    refreshExtraTubeCharges();
  }

  Future<void> _loadRandomLevel(
    String difficulty, {
    int? colorCount,
    int? capacity,
    int? seed,
    required bool ice,
    required bool cover,
    required bool hiddenWater,
    List<int>? seenHidden,
  }) async {
    final int levelSeed = seed ?? DateTime.now().millisecondsSinceEpoch;
    final isSuperHard = _progressRepository.isSuperHardModeEnabled();
    final isInstantPouring = _progressRepository.isInstantPouringEnabled();
    final isHintHelper = _progressRepository.isHintHelperEnabled();
    final isSolvabilityIndicator =
        isHintHelper && _progressRepository.isSolvabilityIndicatorEnabled();
    final isUndoDecrementsMoves = _progressRepository.isUndoDecrementsMovesEnabled();
    final isSoundEffects = _progressRepository.isSoundEffectsEnabled();
    final isHolidayMode = _progressRepository.isHolidayModeEnabled();
    state = GameViewModelState(
      isLoading: true,
      isRandomMode: true,
      randomDifficulty: difficulty,
      randomSeed: levelSeed,
      randomColorCount: colorCount,
      randomCapacity: capacity,
      randomIce: ice,
      randomCover: cover,
      randomHiddenWater: hiddenWater,
      isSuperHardModeEnabled: isSuperHard,
      isInstantPouringEnabled: isInstantPouring,
      isHintHelperEnabled: isHintHelper,
      isSolvabilityIndicatorEnabled: isSolvabilityIndicator,
      isPourTargetHintEnabled: isHintHelper && _progressRepository.isPourTargetHintEnabled(),
      isIdleHintEnabled: isHintHelper && _progressRepository.isIdleHintEnabled(),
      isUndoDecrementsMovesEnabled: isUndoDecrementsMoves,
      isSoundEffectsEnabled: isSoundEffects,
      isHolidayModeEnabled: isHolidayMode,
    );

    try {
      final savedMap = _progressRepository.getSavedLevelState();
      final savedColorCount = savedMap?['randomColorCount'] as int?;
      final savedCapacity = savedMap?['randomCapacity'] as int?;
      if (savedMap != null &&
          savedMap['isRandomMode'] == true &&
          savedMap['randomDifficulty'] == difficulty &&
          savedColorCount == colorCount &&
          savedCapacity == capacity &&
          (savedMap['randomIce'] == true) == ice &&
          (savedMap['randomCover'] == true) == cover &&
          (savedMap['randomHiddenWater'] == true) == hiddenWater &&
          (seed == null || savedMap['randomSeed'] == seed)) {
        final savedTubes = (savedMap['tubes'] as List).map((t) {
          final tMap = Map<dynamic, dynamic>.from(t as Map);
          return Tube(
            colors: (tMap['colors'] as List).map((c) => Color(c as int)).toList(),
            capacity: tMap['capacity'] as int,
          );
        }).toList();

        final savedHistory = (savedMap['moveHistory'] as List).map((h) {
          final hMap = Map<dynamic, dynamic>.from(h as Map);
          final tubes = (hMap['tubes'] as List).map((t) {
            final tMap = Map<dynamic, dynamic>.from(t as Map);
            return Tube(
              colors: (tMap['colors'] as List).map((c) => Color(c as int)).toList(),
              capacity: tMap['capacity'] as int,
            );
          }).toList();
          return MoveSnapshot(
            tubes: tubes,
            moveCount: hMap['moveCount'] as int,
          );
        }).toList();

        final level = GameLevel(
          levelNumber: savedMap['levelNumber'] as int? ?? -1,
          tubes: savedTubes,
          optimalMoves: savedMap['optimalMoves'] as int? ?? 10,
          iceTubes: IceTubes.fromSaved(savedMap['iceTubes'], savedTubes),
          covers: CoveredTubes.fromSaved(savedMap['covers'], savedTubes),
        );

        state = GameViewModelState(
          level: level,
          hiddenCounts: hiddenWater
              ? HiddenWater.fromSaved(savedMap['hiddenCounts'], savedTubes)
              : const [],
          isRandomMode: true,
          randomDifficulty: difficulty,
          randomSeed: savedMap['randomSeed'] as int?,
          randomColorCount: savedColorCount,
          randomCapacity: savedCapacity,
          randomIce: ice,
          randomCover: cover,
          randomHiddenWater: hiddenWater,
          moveCount: savedMap['moveCount'] as int,
          hintsUsed: savedMap['hintsUsed'] as int? ?? 0,
          moveHistory: savedHistory,
          isStuck: (isHintHelper && isSolvabilityIndicator) ? isLevelStuck(level) : false,
          extraTubesAdded: savedMap['extraTubesAdded'] as int? ?? 0,
          isSuperHardModeEnabled: isSuperHard,
          isInstantPouringEnabled: isInstantPouring,
          isHintHelperEnabled: isHintHelper,
          isSolvabilityIndicatorEnabled: isSolvabilityIndicator,
          isPourTargetHintEnabled: isHintHelper && _progressRepository.isPourTargetHintEnabled(),
          isIdleHintEnabled: isHintHelper && _progressRepository.isIdleHintEnabled(),
          isUndoDecrementsMovesEnabled: isUndoDecrementsMoves,
          isSoundEffectsEnabled: isSoundEffects,
          isHolidayModeEnabled: isHolidayMode,
        );
        return;
      }

      int finalColorCount = colorCount ?? 3;
      int finalCapacity = capacity ?? 4;
      if (colorCount == null && capacity == null) {
        if (difficulty == 'Medium') {
          finalColorCount = 6;
          finalCapacity = 4;
        } else if (difficulty == 'Hard') {
          finalColorCount = 9;
          finalCapacity = 5;
        } else if (difficulty == 'Super Hard') {
          finalColorCount = 12;
          finalCapacity = 5;
        } else if (difficulty == 'Super Duper Hard') {
          finalColorCount = 16;
          finalCapacity = 6;
        }
      } else {
        if (colorCount == null) {
          if (difficulty == 'Easy') finalColorCount = 3;
          else if (difficulty == 'Medium') finalColorCount = 6;
          else if (difficulty == 'Hard') finalColorCount = 9;
          else if (difficulty == 'Super Hard') finalColorCount = 12;
          else if (difficulty == 'Super Duper Hard') finalColorCount = 16;
        }
        if (capacity == null) {
          if (difficulty == 'Easy') finalCapacity = 4;
          else if (difficulty == 'Medium') finalCapacity = 4;
          else if (difficulty == 'Hard') finalCapacity = 5;
          else if (difficulty == 'Super Hard') finalCapacity = 5;
          else if (difficulty == 'Super Duper Hard') finalCapacity = 6;
        }
      }

      if (ice && cover) {
        finalColorCount = max(finalColorCount, LevelGenerator.minColorsForIceAndCover);
      }

      final level = _levelGenerator.generateRandom(
        colorCount: finalColorCount,
        seed: levelSeed,
        capacity: finalCapacity,
        iceCount: ice ? 1 : 0,
        covered: cover,
      );
      final freshHidden = hiddenWater
          ? HiddenWater.initialRandom(finalColorCount, level.tubes, covered: level.covers.keys)
          : const <int>[];
      final hidden = _keepSeen(freshHidden, seenHidden);

      state = state.copyWith(
        level: level,
        hiddenCounts: hidden,
        isLoading: false,
        randomColorCount: finalColorCount,
        randomCapacity: finalCapacity,
      );
      _saveSeenHidden(hidden, freshHidden);
    } catch (e) {
      state = state.copyWith(
        isLoading: false,
        error: 'Failed to load random level: $e',
      );
    }
  }

  /// Opens the daily puzzle of [dateKey] (#76), resuming its own save slot.
  Future<void> loadDailyPuzzle(int dateKey) async {
    await _loadDailyPuzzle(dateKey);
    refreshExtraTubeCharges();
  }

  Future<void> _loadDailyPuzzle(int dateKey) async {
    final puzzle = DailyPuzzle.forKey(dateKey);
    final isHintHelper = _progressRepository.isHintHelperEnabled();
    final isSolvabilityIndicator =
        isHintHelper && _progressRepository.isSolvabilityIndicatorEnabled();
    GameViewModelState base() => GameViewModelState(
          isRandomMode: true,
          randomDifficulty: puzzle.difficulty,
          randomSeed: puzzle.seed,
          randomColorCount: puzzle.colorCount,
          randomCapacity: puzzle.capacity,
          dailyDate: dateKey,
          isSuperHardModeEnabled: _progressRepository.isSuperHardModeEnabled(),
          isInstantPouringEnabled: _progressRepository.isInstantPouringEnabled(),
          isHintHelperEnabled: isHintHelper,
          isSolvabilityIndicatorEnabled: isSolvabilityIndicator,
          isPourTargetHintEnabled: isHintHelper && _progressRepository.isPourTargetHintEnabled(),
          isIdleHintEnabled: isHintHelper && _progressRepository.isIdleHintEnabled(),
          isUndoDecrementsMovesEnabled: _progressRepository.isUndoDecrementsMovesEnabled(),
          isSoundEffectsEnabled: _progressRepository.isSoundEffectsEnabled(),
          isHolidayModeEnabled: _progressRepository.isHolidayModeEnabled(),
        );
    state = base().copyWith(isLoading: true);

    try {
      final saved = _progressRepository.getDailySavedState();
      if (saved != null && saved['dailyDate'] == dateKey && saved['tubes'] is List) {
        final level = GameLevel(
          levelNumber: -1,
          tubes: _tubesFrom(saved['tubes'] as List),
          optimalMoves: saved['optimalMoves'] as int? ?? 10,
        );
        state = base().copyWith(
          level: level,
          moveCount: saved['moveCount'] as int? ?? 0,
          hintsUsed: saved['hintsUsed'] as int? ?? 0,
          moveHistory: _historyFrom(saved['moveHistory'] as List? ?? const []),
          extraTubesAdded: saved['extraTubesAdded'] as int? ?? 0,
          isStuck: isSolvabilityIndicator ? isLevelStuck(level) : false,
        );
        return;
      }
      // A save of another day is stale: the daily slot holds one day only.
      if (saved != null) _progressRepository.clearDailyState();

      final level = _levelGenerator.generateRandom(
        colorCount: puzzle.colorCount,
        seed: puzzle.seed,
        capacity: puzzle.capacity,
      );
      state = base().copyWith(level: level);
    } catch (e) {
      state = state.copyWith(isLoading: false, error: 'Failed to load daily puzzle: $e');
    }
  }

  static List<Tube> _tubesFrom(List raw) => raw.map((t) {
        final tMap = Map<dynamic, dynamic>.from(t as Map);
        return Tube(
          colors: (tMap['colors'] as List).map((c) => Color(c as int)).toList(),
          capacity: tMap['capacity'] as int,
        );
      }).toList();

  static List<MoveSnapshot> _historyFrom(List raw) => raw.map((h) {
        final hMap = Map<dynamic, dynamic>.from(h as Map);
        return MoveSnapshot(
          tubes: _tubesFrom(hMap['tubes'] as List),
          moveCount: hMap['moveCount'] as int,
        );
      }).toList();

  /// Whether the Continue slot holds another game than the open one, which
  /// stays there until the first move (#95).
  bool _isOtherGameSaved() {
    final level = state.level;
    final saved = _progressRepository.getSavedLevelState();
    if (level == null || saved == null) return false;
    if (state.isRandomMode != (saved['isRandomMode'] == true)) return true;
    return state.isRandomMode
        ? saved['randomSeed'] != state.randomSeed ||
            (saved['randomIce'] == true) != state.randomIce ||
            (saved['randomCover'] == true) != state.randomCover ||
            (saved['randomHiddenWater'] == true) != state.randomHiddenWater
        : saved['levelNumber'] != level.levelNumber;
  }

  /// Clears the save slot of the current mode.
  void _clearSavedState() {
    if (state.isDailyMode) {
      _progressRepository.clearDailyState();
    } else {
      _progressRepository.clearActiveLevelState();
    }
  }

  bool isValidPour(int fromIndex, int toIndex) {
    if (state.level == null) return false;
    if (fromIndex == toIndex) return false;
    if (fromIndex < 0 || fromIndex >= state.level!.tubes.length) return false;
    if (toIndex < 0 || toIndex >= state.level!.tubes.length) return false;
    if (!state.level!.canPourFrom(fromIndex)) return false;

    final fromTube = state.level!.tubes[fromIndex];
    final toTube = state.level!.tubes[toIndex];

    if (toTube.isFull) return false;

    final colorToMove = fromTube.topColor!;
    return state.level!.canReceive(toIndex, colorToMove);
  }

  int _blockedTapSeq = 0;

  void selectTube(int index) {
    if (state.isComplete || state.level == null) return;
    if (index < 0 || index >= state.level!.tubes.length) return;

    // A completed (capped), frozen (#138) or covered (#139) tube can't be picked up or poured
    // into: refuse the tap with error feedback and leave the current selection as it is.
    // So is an empty colour-only tube (#140), or the long one however full (#149),
    // unless water of its colour is held.
    final tapped = state.level!.tubes[index];
    final held = state.selectedTubeIndex;
    final refusesColor = (LongTube.isLong(tapped) ||
            tapped.isEmpty && state.level!.onlyColors.containsKey(index)) &&
        (held == null || !isValidPour(held, index));
    if (state.level!.isCompleted(index) || state.level!.isLocked(index) || refusesColor) {
      HapticFeedback.heavyImpact();
      state = state.copyWith(
        lastBlockedTap: () => BlockedTapEvent(id: ++_blockedTapSeq, tubeIndex: index),
      );
      return;
    }

    if (state.selectedTubeIndex == null) {
      if (!tapped.isEmpty) {
        HapticFeedback.lightImpact();
        state = state.copyWith(selectedTubeIndex: () => index);
      }
    } else {
      if (state.selectedTubeIndex == index) {
        HapticFeedback.lightImpact();
        state = state.copyWith(selectedTubeIndex: () => null);
      } else {
        if (isValidPour(state.selectedTubeIndex!, index)) {
          _pourWater(state.selectedTubeIndex!, index);
        } else {
          // If tap on another non-empty tube and we can't pour there, select that one instead
          if (!state.level!.tubes[index].isEmpty) {
            HapticFeedback.lightImpact();
            state = state.copyWith(selectedTubeIndex: () => index);
          } else {
            HapticFeedback.lightImpact();
            state = state.copyWith(selectedTubeIndex: () => null);
          }
        }
      }
    }
  }

  int _pourSeq = 0;

  /// Applies the pour to the level immediately. Animation (if enabled) is
  /// driven by the game view from [GameViewModelState.lastPour], so input stays
  /// open and further pours can start while earlier ones are still animating.
  Future<void> _pourWater(int fromIndex, int toIndex) async {
    if (state.level == null) return;

    final fromTube = state.level!.tubes[fromIndex];
    final toTube = state.level!.tubes[toIndex];
    final colorToMove = fromTube.topColor;
    if (colorToMove == null) return;

    int countToMove = 0;
    for (int i = fromTube.colors.length - 1; i >= 0; i--) {
      if (fromTube.colors[i] == colorToMove) {
        countToMove++;
      } else {
        break;
      }
    }

    final availableSpace = toTube.capacity - toTube.colors.length;
    final pourCount = countToMove.clamp(0, availableSpace);

    if (pourCount == 0) {
      state = state.copyWith(selectedTubeIndex: () => null);
      return;
    }

    HapticFeedback.mediumImpact();

    final snapshot = MoveSnapshot(
      tubes: state.level!.tubes.map((t) => Tube(colors: List<Color>.from(t.colors), capacity: t.capacity)).toList(),
      moveCount: state.moveCount,
    );

    final newFromColors = List<Color>.from(fromTube.colors)
      ..removeRange(fromTube.colors.length - pourCount, fromTube.colors.length);
    final newToColors = List<Color>.from(toTube.colors)
      ..addAll(List.filled(pourCount, colorToMove));

    final newTubes = List<Tube>.from(state.level!.tubes);
    newTubes[fromIndex] = fromTube.copyWith(colors: newFromColors);
    newTubes[toIndex] = toTube.copyWith(colors: newToColors);

    final newLevel = state.level!.copyWith(tubes: newTubes);
    final isComplete = newLevel.isComplete;

    if (isComplete) {
      HapticFeedback.heavyImpact();
    }

    if (_cachedSolution != null && _cachedSolution!.isNotEmpty) {
      final expectedMove = _cachedSolution!.first;
      if (expectedMove.fromIndex == fromIndex && expectedMove.toIndex == toIndex) {
        _cachedSolution!.removeAt(0);
      } else {
        _cachedSolution = null;
      }
    }

    // Pouring the tube the auto hint picked up is following it. When the hint
    // button already counted this board, it is the same hint.
    final followsAutoHint = fromIndex == _autoHintTube && !_isBoardHinted;

    state = state.copyWith(
      level: newLevel,
      hiddenCounts: state.hiddenCounts.isEmpty
          ? null
          : HiddenWater.reveal(newTubes, state.hiddenCounts),
      moveCount: state.moveCount + 1,
      hintsUsed: followsAutoHint ? state.hintsUsed + 1 : state.hintsUsed,
      selectedTubeIndex: () => null,
      lastPour: () => PourEvent(
        id: ++_pourSeq,
        fromIndex: fromIndex,
        toIndex: toIndex,
        color: colorToMove,
        count: pourCount,
      ),
      isComplete: isComplete,
      isStuck: _shouldDetectStuck ? isLevelStuck(newLevel) : false,
      moveHistory: [...state.moveHistory, snapshot],
    );

    _saveCurrentState();

    if (isComplete) {
      await completeLevel();
    }
  }

    Future<void> completeLevel() async {
      if (state.level == null || !state.isComplete || state.isProgressSaved) return;
      state = state.copyWith(isProgressSaved: true);
      _clearSavedState();
      final filledStars = state.earnedStars;
      if (state.isDailyMode) {
        await _completeDaily(filledStars);
        return;
      }
      await _progressRepository.saveLevelStars(state.level!.levelNumber, filledStars);
      if (state.isRandomMode) {
        await _progressRepository.addRandomLevelMoves(state.moveCount);
      } else {
        await _progressRepository.completeLevel(state.level!.levelNumber, state.moveCount);
      }
    }

    Future<void> _completeDaily(int stars) async {
      final dateKey = state.dailyDate!;
      final bestBefore = _progressRepository.getDailySummary().bestStreak;
      final isFirst = await _progressRepository.recordDailyCompletion(
        dateKey,
        moves: state.moveCount,
        stars: stars,
      );
      await _progressRepository.addRandomLevelMoves(state.moveCount);
      // The puzzle's own day, which is yesterday when finished past midnight.
      final summary = _progressRepository.getDailySummary(dateKey);
      state = state.copyWith(
        dailyResult: () => DailyCompletion(
          summary: summary,
          isFirstClear: isFirst,
          isNewBest: isFirst && summary.bestStreak > bestBefore && summary.streak == summary.bestStreak,
        ),
      );
    }

    void resetLevel() {
      _solveGeneration++;
      _cachedSolution = null;
      if (state.isDailyMode || !_isOtherGameSaved()) _clearSavedState();
      if (state.level != null) {
        if (state.isDailyMode) {
          loadDailyPuzzle(state.dailyDate!);
        } else if (state.isRandomMode) {
          loadRandomLevel(
            state.randomDifficulty ?? 'Easy',
            colorCount: state.randomColorCount,
            capacity: state.randomCapacity,
            seed: state.randomSeed,
            ice: state.randomIce,
            cover: state.randomCover,
            hiddenWater: state.randomHiddenWater,
            seenHidden: state.hiddenCounts,
          );
        } else {
          _openLevel(state.level!.levelNumber, seenHidden: state.hiddenCounts);
        }
      }
    }

    void undoMove() {
      if (!state.canUndo || state.level == null) return;

      _solveGeneration++;
      _cachedSolution = null;
      HapticFeedback.lightImpact();

      final snapshot = state.moveHistory.last;
      final newHistory = List<MoveSnapshot>.from(state.moveHistory)..removeLast();

      final restoredLevel = state.level!.copyWith(tubes: snapshot.tubes);
      state = state.copyWith(
        level: restoredLevel,
        moveCount: state.isUndoDecrementsMovesEnabled
            ? (state.moveCount > 0 ? state.moveCount - 1 : 0)
            : state.moveCount,
        selectedTubeIndex: () => null,
        isComplete: false,
        isStuck: _shouldDetectStuck ? isLevelStuck(restoredLevel) : false,
        moveHistory: newHistory,
      );

    _saveCurrentState();
  }

  /// Re-reads add-tube charges (they recharge over time) into state.
  void refreshExtraTubeCharges() {
    final now = DateTime.now();
    final charges = _progressRepository.getExtraTubeCharges(now);
    final next = charges.timeToNext(now);
    if (charges.charges == state.extraTubeCharges && next == state.nextExtraTubeIn) return;
    state = state.copyWith(extraTubeCharges: charges.charges, nextExtraTubeIn: () => next);
  }

  /// Adds an empty tube to the current level, spending one charge.
  /// Returns false when it isn't allowed (no charge, per-level limit, level over).
  bool addEmptyTube() {
    refreshExtraTubeCharges();
    if (!state.canAddTube) return false;
    final level = state.level!;

    final now = DateTime.now();
    final spent = _progressRepository.getExtraTubeCharges(now).spend(now);
    if (spent == null) return false;
    _progressRepository.saveExtraTubeCharges(spent);

    final capacity = level.tubes.isNotEmpty ? level.tubes.first.capacity : 4;
    Tube emptyTube() => Tube(colors: const [], capacity: capacity);
    final newLevel = level.copyWith(tubes: [...level.tubes, emptyTube()]);

    // The added tube is not undone: keep it in every earlier snapshot too.
    final newHistory = state.moveHistory
        .map((s) => MoveSnapshot(tubes: [...s.tubes, emptyTube()], moveCount: s.moveCount))
        .toList();

    _solveGeneration++;
    _cachedSolution = null;
    HapticFeedback.mediumImpact();

    state = state.copyWith(
      level: newLevel,
      hiddenCounts: state.hiddenCounts.isEmpty ? null : [...state.hiddenCounts, 0],
      moveHistory: newHistory,
      selectedTubeIndex: () => null,
      isStuck: _shouldDetectStuck ? isLevelStuck(newLevel) : false,
      extraTubesAdded: state.extraTubesAdded + 1,
      extraTubeCharges: spent.charges,
      nextExtraTubeIn: () => spent.timeToNext(now),
    );
    _saveCurrentState();
    return true;
  }

  void _saveCurrentState() {
    if (state.level == null || state.isComplete) {
      _clearSavedState();
      return;
    }
    final level = state.level!;
    final stateMap = <String, dynamic>{
      'levelNumber': level.levelNumber,
      'isRandomMode': state.isRandomMode,
      'randomDifficulty': state.randomDifficulty,
      'randomSeed': state.randomSeed,
      'randomColorCount': state.randomColorCount,
      'randomCapacity': state.randomCapacity,
      if (state.randomIce) 'randomIce': true,
      if (state.randomCover) 'randomCover': true,
      if (state.randomHiddenWater) 'randomHiddenWater': true,
      if (state.isDailyMode) 'dailyDate': state.dailyDate,
      'moveCount': state.moveCount,
      'hintsUsed': state.hintsUsed,
      'optimalMoves': level.optimalMoves,
      'extraTubesAdded': state.extraTubesAdded,
      if (state.hiddenCounts.any((n) => n > 0)) 'hiddenCounts': state.hiddenCounts,
      if (level.iceTubes.isNotEmpty) 'iceTubes': level.iceTubes.toList(),
      if (level.covers.isNotEmpty) 'covers': CoveredTubes.toSaved(level.covers),
      if (level.onlyColors.isNotEmpty) 'onlyColors': ColorOnlyTubes.toSaved(level.onlyColors),
      'tubes': level.tubes.map((t) => {
        'colors': t.colors.map((c) => c.value).toList(),
        'capacity': t.capacity,
      }).toList(),
      'moveHistory': state.moveHistory.map((s) => {
        'moveCount': s.moveCount,
        'tubes': s.tubes.map((t) => {
          'colors': t.colors.map((c) => c.value).toList(),
          'capacity': t.capacity,
        }).toList(),
      }).toList(),
    };
    if (state.isDailyMode) {
      _progressRepository.saveDailyState(stateMap);
    } else {
      _progressRepository.saveActiveLevelState(stateMap);
    }
  }

  int _solveGeneration = 0;
  List<WaterSortMove>? _cachedSolution;

  static Future<List<WaterSortMove>?> _solveBoard(GameLevel level) => LevelSolver.solveAsync(
        level.tubes,
        iceTubes: level.iceTubes,
        covers: level.covers,
        onlyColors: level.onlyColors,
      );

  /// The next move of a solution for the current board, or null if none is
  /// found (or the board changed while solving). Reuses the cached solution.
  Future<WaterSortMove?> _nextSolverMove() async {
    if (state.level == null) return null;
    final currentGen = ++_solveGeneration;
    if (_cachedSolution == null || _cachedSolution!.isEmpty) {
      _cachedSolution = await _solveBoard(state.level!);
    }
    if (currentGen != _solveGeneration) return null;

    if (_cachedSolution != null && _cachedSolution!.isNotEmpty) {
      final firstMove = _cachedSolution!.first;
      if (!isValidPour(firstMove.fromIndex, firstMove.toIndex)) {
        _cachedSolution = await _solveBoard(state.level!);
      }
    }
    if (currentGen != _solveGeneration) return null;

    if (_cachedSolution != null && _cachedSolution!.isNotEmpty) return _cachedSolution!.first;
    return null;
  }

  Future<bool> showHint() async {
    if (state.level == null || state.isComplete || state.isSolving) return false;
    state = state.copyWith(isSolving: true);
    final gen = _solveGeneration + 1;

    try {
      final nextMove = await _nextSolverMove();
      if (gen != _solveGeneration) return false;
      if (nextMove != null) {
        state = state.copyWith(isSolving: false);
        _pickUpHintTube(nextMove);
        _countButtonHint();
        return true;
      }
      state = state.copyWith(isSolving: false);
      return false;
    } catch (_) {
      if (gen == _solveGeneration) {
        state = state.copyWith(isSolving: false);
      }
      return false;
    }
  }

  bool get _shouldDetectStuck =>
      state.isHintHelperEnabled && state.isSolvabilityIndicatorEnabled;
}
