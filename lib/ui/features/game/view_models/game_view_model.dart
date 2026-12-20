import 'dart:async';

import 'package:material_ui/material_ui.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'package:watersort/data/repositories/progress_repository.dart';
import 'package:watersort/domain/models/daily_puzzle.dart';
import 'package:watersort/domain/models/extra_tube_charges.dart';
import 'package:watersort/domain/models/game_level.dart';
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

/// A tap that was refused (e.g. on a completed, capped tube), emitted so the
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
    this.error,
    this.isRandomMode = false,
    this.randomDifficulty,
    this.randomSeed,
    this.randomColorCount,
    this.randomCapacity,
    this.dailyDate,
    this.dailyResult,
    this.moveHistory = const [],
    this.isProgressSaved = false,
    this.isSuperHardModeEnabled = false,
    this.isBlurSolvedTubesEnabled = false,
    this.isInstantPouringEnabled = false,
    this.isHintHelperEnabled = false,
    this.isSolvabilityIndicatorEnabled = false,
    this.isPourTargetHintEnabled = false,
    this.isIdleHintEnabled = false,
    this.isUndoDecrementsMovesEnabled = false,
    this.isSoundEffectsEnabled = true,
    this.tubeSize = 'medium',
    this.hintFromIndex,
    this.hintToIndex,
    this.customBackgroundImagePath,
    this.isHolidayModeEnabled = false,
    this.isSolving = false,
  });

  final GameLevel? level;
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
  final String? error;
  final bool isRandomMode;
  final String? randomDifficulty;
  final int? randomSeed;
  final int? randomColorCount;
  final int? randomCapacity;

  /// YYYYMMDD of the daily puzzle being played (#76); null in other modes.
  /// A daily game is also a random-mode game with that date as its seed.
  final int? dailyDate;

  /// Set once a daily puzzle is completed and recorded.
  final DailyCompletion? dailyResult;

  bool get isDailyMode => dailyDate != null;
  final List<MoveSnapshot> moveHistory;
  final bool isProgressSaved;
  final bool isSuperHardModeEnabled;
  final bool isBlurSolvedTubesEnabled;
  final bool isInstantPouringEnabled;
  final bool isHintHelperEnabled;
  final bool isSolvabilityIndicatorEnabled;

  /// Hint Helper sub-option (#78): highlight where the picked-up tube can pour.
  final bool isPourTargetHintEnabled;

  /// Hint Helper sub-option (#78): after a pause, point at a tube to pick up.
  final bool isIdleHintEnabled;
  final bool isUndoDecrementsMovesEnabled;
  final bool isSoundEffectsEnabled;
  final String tubeSize;
  final int? hintFromIndex;
  final int? hintToIndex;
  final String? customBackgroundImagePath;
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
        if (i != from && tubes[i].canReceive(color)) i,
    };
  }


  GameViewModelState copyWith({
    GameLevel? level,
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
    bool? isBlurSolvedTubesEnabled,
    bool? isInstantPouringEnabled,
    bool? isHintHelperEnabled,
    bool? isSolvabilityIndicatorEnabled,
    bool? isPourTargetHintEnabled,
    bool? isIdleHintEnabled,
    bool? isUndoDecrementsMovesEnabled,
    bool? isSoundEffectsEnabled,
    String? tubeSize,
    int? Function()? hintFromIndex,
    int? Function()? hintToIndex,
    String? Function()? customBackgroundImagePath,
    bool? isHolidayModeEnabled,
    bool? isSolving,
  }) {
    return GameViewModelState(
      level: level ?? this.level,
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
      error: error,
      isRandomMode: isRandomMode ?? this.isRandomMode,
      randomDifficulty: randomDifficulty ?? this.randomDifficulty,
      randomSeed: randomSeed ?? this.randomSeed,
      randomColorCount: randomColorCount ?? this.randomColorCount,
      randomCapacity: randomCapacity ?? this.randomCapacity,
      dailyDate: dailyDate ?? this.dailyDate,
      dailyResult: dailyResult != null ? dailyResult() : this.dailyResult,
      moveHistory: moveHistory ?? this.moveHistory,
      isProgressSaved: isProgressSaved ?? this.isProgressSaved,
      isSuperHardModeEnabled: isSuperHardModeEnabled ?? this.isSuperHardModeEnabled,
      isBlurSolvedTubesEnabled: isBlurSolvedTubesEnabled ?? this.isBlurSolvedTubesEnabled,
      isInstantPouringEnabled: isInstantPouringEnabled ?? this.isInstantPouringEnabled,
      isHintHelperEnabled: isHintHelperEnabled ?? this.isHintHelperEnabled,
      isSolvabilityIndicatorEnabled:
          isSolvabilityIndicatorEnabled ?? this.isSolvabilityIndicatorEnabled,
      isPourTargetHintEnabled: isPourTargetHintEnabled ?? this.isPourTargetHintEnabled,
      isIdleHintEnabled: isIdleHintEnabled ?? this.isIdleHintEnabled,
      isUndoDecrementsMovesEnabled: isUndoDecrementsMovesEnabled ?? this.isUndoDecrementsMovesEnabled,
      isSoundEffectsEnabled: isSoundEffectsEnabled ?? this.isSoundEffectsEnabled,
      tubeSize: tubeSize ?? this.tubeSize,
      hintFromIndex:
          hintFromIndex != null ? hintFromIndex() : this.hintFromIndex,
      hintToIndex:
          hintToIndex != null ? hintToIndex() : this.hintToIndex,
      customBackgroundImagePath: customBackgroundImagePath != null
          ? customBackgroundImagePath()
          : this.customBackgroundImagePath,
      isHolidayModeEnabled: isHolidayModeEnabled ?? this.isHolidayModeEnabled,
      isSolving: isSolving ?? this.isSolving,
    );
  }
}

class GameViewModel extends StateNotifier<GameViewModelState> {
  GameViewModel({
    required this._progressRepository,
    required this._levelGenerator,
    this.idleHintDelay = const Duration(seconds: 10),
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
    HapticFeedback.lightImpact();
    state = state.copyWith(
      selectedTubeIndex: () => move.fromIndex,
      hintFromIndex: () => null,
      hintToIndex: () => null,
    );
  }

  @override
  void dispose() {
    _idleHintTimer?.cancel();
    super.dispose();
  }

  Future<void> loadLevel(int levelNumber) async {
    await _loadLevel(levelNumber);
    refreshExtraTubeCharges();
  }

  Future<void> _loadLevel(int levelNumber) async {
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
        );

        final isSuperHard = _progressRepository.isSuperHardModeEnabled();
        final isBlurSolved = _progressRepository.isBlurSolvedTubesEnabled();
        final isInstantPouring = _progressRepository.isInstantPouringEnabled();
        final isHintHelper = _progressRepository.isHintHelperEnabled();
        final isSolvabilityIndicator =
            isHintHelper && _progressRepository.isSolvabilityIndicatorEnabled();
        final isUndoDecrementsMoves = _progressRepository.isUndoDecrementsMovesEnabled();
        final isSoundEffects = _progressRepository.isSoundEffectsEnabled();
        final tubeSize = _progressRepository.getTubeSize();
        final customBgPath = _progressRepository.getCustomBackgroundImagePath();
        final isHolidayMode = _progressRepository.isHolidayModeEnabled();

        state = GameViewModelState(
          level: level,
          moveCount: savedMap['moveCount'] as int,
          moveHistory: savedHistory,
          isStuck: (isHintHelper && isSolvabilityIndicator) ? isLevelStuck(level) : false,
          extraTubesAdded: savedMap['extraTubesAdded'] as int? ?? 0,
          isSuperHardModeEnabled: isSuperHard,
          isBlurSolvedTubesEnabled: isBlurSolved,
          isInstantPouringEnabled: isInstantPouring,
          isHintHelperEnabled: isHintHelper,
          isSolvabilityIndicatorEnabled: isSolvabilityIndicator,
          isPourTargetHintEnabled: isHintHelper && _progressRepository.isPourTargetHintEnabled(),
          isIdleHintEnabled: isHintHelper && _progressRepository.isIdleHintEnabled(),
          isUndoDecrementsMovesEnabled: isUndoDecrementsMoves,
          isSoundEffectsEnabled: isSoundEffects,
          tubeSize: tubeSize,
          customBackgroundImagePath: customBgPath,
          isHolidayModeEnabled: isHolidayMode,
        );
        return;
      }

      final level = _levelGenerator.generate(levelNumber);
      final isSuperHard = _progressRepository.isSuperHardModeEnabled();
      final isBlurSolved = _progressRepository.isBlurSolvedTubesEnabled();
      final isInstantPouring = _progressRepository.isInstantPouringEnabled();
      final isHintHelper = _progressRepository.isHintHelperEnabled();
      final isSolvabilityIndicator =
          isHintHelper && _progressRepository.isSolvabilityIndicatorEnabled();
      final isUndoDecrementsMoves = _progressRepository.isUndoDecrementsMovesEnabled();
      final isSoundEffects = _progressRepository.isSoundEffectsEnabled();
      final tubeSize = _progressRepository.getTubeSize();
      final customBgPath = _progressRepository.getCustomBackgroundImagePath();
      final isHolidayMode = _progressRepository.isHolidayModeEnabled();
      debugPrint('LOAD LEVEL: isSuperHard = $isSuperHard');
      state = GameViewModelState(
        level: level,
        isSuperHardModeEnabled: isSuperHard,
        isBlurSolvedTubesEnabled: isBlurSolved,
        isInstantPouringEnabled: isInstantPouring,
        isHintHelperEnabled: isHintHelper,
        isSolvabilityIndicatorEnabled: isSolvabilityIndicator,
        isPourTargetHintEnabled: isHintHelper && _progressRepository.isPourTargetHintEnabled(),
        isIdleHintEnabled: isHintHelper && _progressRepository.isIdleHintEnabled(),
        isUndoDecrementsMovesEnabled: isUndoDecrementsMoves,
        isSoundEffectsEnabled: isSoundEffects,
        tubeSize: tubeSize,
        customBackgroundImagePath: customBgPath,
        isHolidayModeEnabled: isHolidayMode,
      );

      _progressRepository.clearActiveLevelState();
    } catch (e) {
      state = state.copyWith(isLoading: false, error: 'Failed to load level: $e');
    }
  }

  Future<void> loadRandomLevel(
    String difficulty, {
    int? colorCount,
    int? capacity,
    int? seed,
  }) async {
    await _loadRandomLevel(difficulty, colorCount: colorCount, capacity: capacity, seed: seed);
    refreshExtraTubeCharges();
  }

  Future<void> _loadRandomLevel(
    String difficulty, {
    int? colorCount,
    int? capacity,
    int? seed,
  }) async {
    final int levelSeed = seed ?? DateTime.now().millisecondsSinceEpoch;
    final isSuperHard = _progressRepository.isSuperHardModeEnabled();
    final isBlurSolved = _progressRepository.isBlurSolvedTubesEnabled();
    final isInstantPouring = _progressRepository.isInstantPouringEnabled();
    final isHintHelper = _progressRepository.isHintHelperEnabled();
    final isSolvabilityIndicator =
        isHintHelper && _progressRepository.isSolvabilityIndicatorEnabled();
    final isUndoDecrementsMoves = _progressRepository.isUndoDecrementsMovesEnabled();
    final isSoundEffects = _progressRepository.isSoundEffectsEnabled();
    final tubeSize = _progressRepository.getTubeSize();
    final customBgPath = _progressRepository.getCustomBackgroundImagePath();
    final isHolidayMode = _progressRepository.isHolidayModeEnabled();
    state = GameViewModelState(
      isLoading: true,
      isRandomMode: true,
      randomDifficulty: difficulty,
      randomSeed: levelSeed,
      randomColorCount: colorCount,
      randomCapacity: capacity,
      isSuperHardModeEnabled: isSuperHard,
      isBlurSolvedTubesEnabled: isBlurSolved,
      isInstantPouringEnabled: isInstantPouring,
      isHintHelperEnabled: isHintHelper,
      isSolvabilityIndicatorEnabled: isSolvabilityIndicator,
      isPourTargetHintEnabled: isHintHelper && _progressRepository.isPourTargetHintEnabled(),
      isIdleHintEnabled: isHintHelper && _progressRepository.isIdleHintEnabled(),
      isUndoDecrementsMovesEnabled: isUndoDecrementsMoves,
      isSoundEffectsEnabled: isSoundEffects,
      tubeSize: tubeSize,
      customBackgroundImagePath: customBgPath,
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
        );

        state = GameViewModelState(
          level: level,
          isRandomMode: true,
          randomDifficulty: difficulty,
          randomSeed: savedMap['randomSeed'] as int?,
          randomColorCount: savedColorCount,
          randomCapacity: savedCapacity,
          moveCount: savedMap['moveCount'] as int,
          moveHistory: savedHistory,
          isStuck: (isHintHelper && isSolvabilityIndicator) ? isLevelStuck(level) : false,
          extraTubesAdded: savedMap['extraTubesAdded'] as int? ?? 0,
          isSuperHardModeEnabled: isSuperHard,
          isBlurSolvedTubesEnabled: isBlurSolved,
          isInstantPouringEnabled: isInstantPouring,
          isHintHelperEnabled: isHintHelper,
          isSolvabilityIndicatorEnabled: isSolvabilityIndicator,
          isPourTargetHintEnabled: isHintHelper && _progressRepository.isPourTargetHintEnabled(),
          isIdleHintEnabled: isHintHelper && _progressRepository.isIdleHintEnabled(),
          isUndoDecrementsMovesEnabled: isUndoDecrementsMoves,
          isSoundEffectsEnabled: isSoundEffects,
          tubeSize: tubeSize,
          customBackgroundImagePath: customBgPath,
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

      final level = _levelGenerator.generateRandom(
        colorCount: finalColorCount,
        seed: levelSeed,
        capacity: finalCapacity,
      );

      state = state.copyWith(
        level: level,
        isLoading: false,
        randomColorCount: finalColorCount,
        randomCapacity: finalCapacity,
      );

      _progressRepository.clearActiveLevelState();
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
          isBlurSolvedTubesEnabled: _progressRepository.isBlurSolvedTubesEnabled(),
          isInstantPouringEnabled: _progressRepository.isInstantPouringEnabled(),
          isHintHelperEnabled: isHintHelper,
          isSolvabilityIndicatorEnabled: isSolvabilityIndicator,
          isPourTargetHintEnabled: isHintHelper && _progressRepository.isPourTargetHintEnabled(),
          isIdleHintEnabled: isHintHelper && _progressRepository.isIdleHintEnabled(),
          isUndoDecrementsMovesEnabled: _progressRepository.isUndoDecrementsMovesEnabled(),
          isSoundEffectsEnabled: _progressRepository.isSoundEffectsEnabled(),
          tubeSize: _progressRepository.getTubeSize(),
          customBackgroundImagePath: _progressRepository.getCustomBackgroundImagePath(),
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

    final fromTube = state.level!.tubes[fromIndex];
    final toTube = state.level!.tubes[toIndex];

    if (fromTube.isEmpty || toTube.isFull) return false;

    final colorToMove = fromTube.topColor!;
    return toTube.canReceive(colorToMove);
  }

  int _blockedTapSeq = 0;

  void selectTube(int index) {
    if (state.isComplete || state.level == null) return;
    if (index < 0 || index >= state.level!.tubes.length) return;

    // A completed (capped) tube can't be picked up or poured into: refuse the
    // tap with error feedback and leave the current selection as it is.
    final tapped = state.level!.tubes[index];
    if (tapped.isSolved && !tapped.isEmpty) {
      HapticFeedback.heavyImpact();
      state = state.copyWith(
        lastBlockedTap: () => BlockedTapEvent(id: ++_blockedTapSeq, tubeIndex: index),
      );
      return;
    }

    if (state.hintFromIndex != null || state.hintToIndex != null) {
      state = state.copyWith(
        hintFromIndex: () => null,
        hintToIndex: () => null,
      );
    }

    if (state.selectedTubeIndex == null) {
      if (!state.level!.tubes[index].isEmpty) {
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

    state = state.copyWith(
      level: newLevel,
      moveCount: state.moveCount + 1,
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
      final filledStars = state.level!.calculateStars(state.moveCount);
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
      final summary = _progressRepository.getDailySummary();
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
      _clearSavedState();
      if (state.level != null) {
        if (state.isDailyMode) {
          loadDailyPuzzle(state.dailyDate!);
        } else if (state.isRandomMode) {
          loadRandomLevel(
            state.randomDifficulty ?? 'Easy',
            colorCount: state.randomColorCount,
            capacity: state.randomCapacity,
            seed: state.randomSeed,
          );
        } else {
          loadLevel(state.level!.levelNumber);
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
        hintFromIndex: () => null,
        hintToIndex: () => null,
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
      moveHistory: newHistory,
      selectedTubeIndex: () => null,
      hintFromIndex: () => null,
      hintToIndex: () => null,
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
      if (state.isDailyMode) 'dailyDate': state.dailyDate,
      'moveCount': state.moveCount,
      'optimalMoves': level.optimalMoves,
      'extraTubesAdded': state.extraTubesAdded,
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

  /// The next move of a solution for the current board, or null if none is
  /// found (or the board changed while solving). Reuses the cached solution.
  Future<WaterSortMove?> _nextSolverMove() async {
    if (state.level == null) return null;
    final currentGen = ++_solveGeneration;
    if (_cachedSolution == null || _cachedSolution!.isEmpty) {
      _cachedSolution = await LevelSolver.solveAsync(state.level!.tubes);
    }
    if (currentGen != _solveGeneration) return null;

    if (_cachedSolution != null && _cachedSolution!.isNotEmpty) {
      final firstMove = _cachedSolution!.first;
      if (!isValidPour(firstMove.fromIndex, firstMove.toIndex)) {
        _cachedSolution = await LevelSolver.solveAsync(state.level!.tubes);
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
        HapticFeedback.lightImpact();
        state = state.copyWith(
          isSolving: false,
          selectedTubeIndex: () => null,
          hintFromIndex: () => nextMove.fromIndex,
          hintToIndex: () => nextMove.toIndex,
        );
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
