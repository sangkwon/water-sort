import 'dart:async';
import 'dart:convert';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'package:watersort/data/repositories/progress_repository.dart';
import 'package:watersort/domain/models/daily_puzzle.dart';
import 'package:watersort/domain/models/extra_tube_charges.dart';
import 'package:watersort/domain/models/user_progress.dart';
import 'package:watersort/domain/models/user_profile.dart';
import 'package:watersort/ui/core/theme/app_colors.dart';

/// What the Continue button will open: the saved unfinished game if there is
/// one, otherwise the player's current level (#59).
class ContinueTarget {
  const ContinueTarget({required this.level, this.isRandom = false, this.isSaved = false});

  /// Mirrors [GameView.continueFrom] so the badge matches what opens.
  factory ContinueTarget.from(Map<dynamic, dynamic>? saved, int currentLevel) {
    if (saved != null && saved['tubes'] is List) {
      if (saved['isRandomMode'] == true && saved['randomDifficulty'] is String) {
        return ContinueTarget(
          level: saved['levelNumber'] as int? ?? 0,
          isRandom: true,
          isSaved: true,
        );
      }
      final level = saved['levelNumber'];
      if (saved['isRandomMode'] == false && level is int && level >= 1) {
        return ContinueTarget(level: level, isSaved: true);
      }
    }
    return ContinueTarget(level: currentLevel);
  }

  final int level;
  final bool isRandom;

  /// True when an unfinished game is saved (Continue resumes it).
  final bool isSaved;
}

/// Random puzzle difficulties in menu order (#81).
const randomDifficulties = ['Easy', 'Medium', 'Hard', 'Super Hard', 'Super Duper Hard'];

int defaultRandomCapacity(String difficulty) => switch (difficulty) {
      'Hard' || 'Super Hard' => 5,
      'Super Duper Hard' => 6,
      _ => 4,
    };

class HomeViewModelState {
  const HomeViewModelState({
    this.progress,
    this.activeProfile,
    this.profiles = const [],
    this.isLoading = false,
    this.isSuperHardModeEnabled = false,
    this.isInstantPouringEnabled = false,
    this.isHintHelperEnabled = false,
    this.isSolvabilityIndicatorEnabled = false,
    this.isPourTargetHintEnabled = false,
    this.isIdleHintEnabled = false,
    this.isUndoDecrementsMovesEnabled = false,
    this.isSoundEffectsEnabled = true,
    this.levelStars = const {},
    this.isHolidayModeEnabled = false,
    this.shouldShowHolidayGreeting = false,
    this.localeCode,
    this.continueTarget,
    this.daily,
    this.randomDifficulty = 'Easy',
    this.randomCapacity = 4,
    this.randomIce = false,
    this.randomCover = false,
    this.randomHiddenWater = false,
  });

  final UserProgress? progress;
  final UserProfile? activeProfile;
  final List<UserProfile> profiles;
  final bool isLoading;
  final bool isSuperHardModeEnabled;
  final bool isInstantPouringEnabled;
  final bool isHintHelperEnabled;
  final bool isSolvabilityIndicatorEnabled;

  /// Hint Helper sub-options (#78).
  final bool isPourTargetHintEnabled;
  final bool isIdleHintEnabled;
  final bool isUndoDecrementsMovesEnabled;
  final bool isSoundEffectsEnabled;
  final Map<dynamic, dynamic> levelStars;
  final bool isHolidayModeEnabled;
  final bool shouldShowHolidayGreeting;
  final String? localeCode;
  final ContinueTarget? continueTarget;

  /// Today's puzzle and streak for the home entry (#76).
  final DailySummary? daily;

  /// Random puzzle choice on the home screen, kept between visits (#81).
  final String randomDifficulty;
  final int randomCapacity;

  /// Special rules for random puzzles (#143, #146).
  final bool randomIce;
  final bool randomCover;
  final bool randomHiddenWater;

  HomeViewModelState copyWith({
    UserProgress? progress,
    UserProfile? Function()? activeProfile,
    List<UserProfile>? profiles,
    bool? isLoading,
    bool? isSuperHardModeEnabled,
    bool? isInstantPouringEnabled,
    bool? isHintHelperEnabled,
    bool? isSolvabilityIndicatorEnabled,
    bool? isPourTargetHintEnabled,
    bool? isIdleHintEnabled,
    bool? isUndoDecrementsMovesEnabled,
    bool? isSoundEffectsEnabled,
    Map<dynamic, dynamic>? levelStars,
    bool? isHolidayModeEnabled,
    bool? shouldShowHolidayGreeting,
    String? Function()? localeCode,
    ContinueTarget? continueTarget,
    DailySummary? daily,
    String? randomDifficulty,
    int? randomCapacity,
    bool? randomIce,
    bool? randomCover,
    bool? randomHiddenWater,
  }) {
    return HomeViewModelState(
      progress: progress ?? this.progress,
      activeProfile: activeProfile != null ? activeProfile() : this.activeProfile,
      profiles: profiles ?? this.profiles,
      isLoading: isLoading ?? this.isLoading,
      isSuperHardModeEnabled:
          isSuperHardModeEnabled ?? this.isSuperHardModeEnabled,
      isInstantPouringEnabled:
          isInstantPouringEnabled ?? this.isInstantPouringEnabled,
      isHintHelperEnabled: isHintHelperEnabled ?? this.isHintHelperEnabled,
      isSolvabilityIndicatorEnabled:
          isSolvabilityIndicatorEnabled ?? this.isSolvabilityIndicatorEnabled,
      isPourTargetHintEnabled: isPourTargetHintEnabled ?? this.isPourTargetHintEnabled,
      isIdleHintEnabled: isIdleHintEnabled ?? this.isIdleHintEnabled,
      isUndoDecrementsMovesEnabled:
          isUndoDecrementsMovesEnabled ?? this.isUndoDecrementsMovesEnabled,
      isSoundEffectsEnabled:
          isSoundEffectsEnabled ?? this.isSoundEffectsEnabled,
      levelStars: levelStars ?? this.levelStars,
      isHolidayModeEnabled: isHolidayModeEnabled ?? this.isHolidayModeEnabled,
      shouldShowHolidayGreeting:
          shouldShowHolidayGreeting ?? this.shouldShowHolidayGreeting,
      localeCode: localeCode != null ? localeCode() : this.localeCode,
      continueTarget: continueTarget ?? this.continueTarget,
      daily: daily ?? this.daily,
      randomDifficulty: randomDifficulty ?? this.randomDifficulty,
      randomCapacity: randomCapacity ?? this.randomCapacity,
      randomIce: randomIce ?? this.randomIce,
      randomCover: randomCover ?? this.randomCover,
      randomHiddenWater: randomHiddenWater ?? this.randomHiddenWater,
    );
  }
}

class HomeViewModel extends StateNotifier<HomeViewModelState> {
  HomeViewModel({required this._progressRepository})
      : super(HomeViewModelState(
          localeCode: _progressRepository.getLocale(),
        )) {
    _progressSubscription = _progressRepository.onProgressChanged.listen((progress) {
      final levelStars = _progressRepository.getAllLevelStars();
      state = state.copyWith(
        progress: progress,
        levelStars: levelStars,
        continueTarget: _continueTarget(progress),
        daily: _progressRepository.getDailySummary(),
      );
    });
  }

  final ProgressRepository _progressRepository;
  StreamSubscription<UserProgress>? _progressSubscription;

  @override
  void dispose() {
    _progressSubscription?.cancel();
    super.dispose();
  }

  /// The unfinished game saved last, if any (#36).
  Map<dynamic, dynamic>? savedGame() => _progressRepository.getSavedLevelState();

  ContinueTarget _continueTarget(UserProgress? progress) =>
      ContinueTarget.from(savedGame(), progress?.currentLevel ?? 1);

  Future<void> loadProgress() async {
    state = state.copyWith(isLoading: true);
    try {
      final progress = await _progressRepository.getProgress();
      final activeProfile = await _progressRepository.getActiveProfile();
      final profiles = await _progressRepository.getProfiles();
      final isSuperHardModeEnabled = _progressRepository.isSuperHardModeEnabled();
      final isInstantPouringEnabled = _progressRepository.isInstantPouringEnabled();
      final isHintHelperEnabled = _progressRepository.isHintHelperEnabled();
      final isSolvabilityIndicatorEnabled =
          isHintHelperEnabled && _progressRepository.isSolvabilityIndicatorEnabled();
      final isPourTargetHintEnabled =
          isHintHelperEnabled && _progressRepository.isPourTargetHintEnabled();
      final isIdleHintEnabled = isHintHelperEnabled && _progressRepository.isIdleHintEnabled();
      final isUndoDecrementsMovesEnabled = _progressRepository.isUndoDecrementsMovesEnabled();
      final isSoundEffectsEnabled = _progressRepository.isSoundEffectsEnabled();
      final levelStars = _progressRepository.getAllLevelStars();
      final isHolidayMode = _progressRepository.isHolidayModeEnabled();
      final shouldShowGreeting =
          isHolidaySeason() &&
          !isHolidayMode &&
          !_progressRepository.hasShownHolidayGreeting();
      final localeCode = _progressRepository.getLocale();
      final randomDifficulty = randomDifficulties.contains(_progressRepository.getRandomDifficulty())
          ? _progressRepository.getRandomDifficulty()
          : randomDifficulties.first;
      state = state.copyWith(
        progress: progress,
        activeProfile: () => activeProfile,
        profiles: profiles,
        isSuperHardModeEnabled: isSuperHardModeEnabled,
        isInstantPouringEnabled: isInstantPouringEnabled,
        isHintHelperEnabled: isHintHelperEnabled,
        isSolvabilityIndicatorEnabled: isSolvabilityIndicatorEnabled,
        isPourTargetHintEnabled: isPourTargetHintEnabled,
        isIdleHintEnabled: isIdleHintEnabled,
        isUndoDecrementsMovesEnabled: isUndoDecrementsMovesEnabled,
        isSoundEffectsEnabled: isSoundEffectsEnabled,
        levelStars: levelStars,
        isHolidayModeEnabled: isHolidayMode,
        shouldShowHolidayGreeting: shouldShowGreeting,
        localeCode: () => localeCode,
        continueTarget: _continueTarget(progress),
        daily: _progressRepository.getDailySummary(),
        randomDifficulty: randomDifficulty,
        randomCapacity: _progressRepository.getRandomCapacity() ??
            defaultRandomCapacity(randomDifficulty),
        randomIce: _progressRepository.isRandomIceEnabled(),
        randomCover: _progressRepository.isRandomCoverEnabled(),
        randomHiddenWater: _progressRepository.isRandomHiddenWaterEnabled(),
        isLoading: false,
      );
    } catch (e) {
      state = state.copyWith(isLoading: false);
    }
  }

  /// Moves the daily card on to today's puzzle if the date has changed.
  void refreshDaily() {
    final shown = state.daily;
    if (shown == null || shown.puzzle.dateKey == DailyPuzzle.today().dateKey) return;
    state = state.copyWith(daily: _progressRepository.getDailySummary());
  }

  /// Picking a difficulty also resets the tube capacity to its default,
  /// as the old difficulty dialog did.
  Future<void> selectRandomDifficulty(String difficulty) async {
    final capacity = defaultRandomCapacity(difficulty);
    await _progressRepository.setRandomDifficulty(difficulty);
    await _progressRepository.setRandomCapacity(capacity);
    state = state.copyWith(randomDifficulty: difficulty, randomCapacity: capacity);
  }

  Future<void> selectRandomCapacity(int capacity) async {
    await _progressRepository.setRandomCapacity(capacity);
    state = state.copyWith(randomCapacity: capacity);
  }

  Future<void> toggleRandomIce() async {
    final newValue = !state.randomIce;
    await _progressRepository.setRandomIceEnabled(newValue);
    state = state.copyWith(randomIce: newValue);
  }

  Future<void> toggleRandomCover() async {
    final newValue = !state.randomCover;
    await _progressRepository.setRandomCoverEnabled(newValue);
    state = state.copyWith(randomCover: newValue);
  }

  Future<void> toggleRandomHiddenWater() async {
    final newValue = !state.randomHiddenWater;
    await _progressRepository.setRandomHiddenWaterEnabled(newValue);
    state = state.copyWith(randomHiddenWater: newValue);
  }

  Future<void> toggleHolidayMode() async {
    final newValue = !state.isHolidayModeEnabled;
    await _progressRepository.setHolidayModeEnabled(newValue);
    state = state.copyWith(isHolidayModeEnabled: newValue);
  }

  Future<void> markHolidayGreetingShown() async {
    await _progressRepository.setHolidayGreetingShown();
    state = state.copyWith(shouldShowHolidayGreeting: false);
  }

  Future<void> toggleSuperHardMode() async {
    final newValue = !state.isSuperHardModeEnabled;
    await _progressRepository.setSuperHardModeEnabled(newValue);
    state = state.copyWith(isSuperHardModeEnabled: newValue);
  }

  Future<void> toggleInstantPouring() async {
    final newValue = !state.isInstantPouringEnabled;
    await _progressRepository.setInstantPouringEnabled(newValue);
    state = state.copyWith(isInstantPouringEnabled: newValue);
  }

  Future<void> toggleHintHelper() async {
    final newValue = !state.isHintHelperEnabled;
    await _progressRepository.setHintHelperEnabled(newValue);
    await _progressRepository.setSolvabilityIndicatorEnabled(false);
    await _progressRepository.setPourTargetHintEnabled(false);
    await _progressRepository.setIdleHintEnabled(false);
    state = state.copyWith(
      isHintHelperEnabled: newValue,
      isSolvabilityIndicatorEnabled: false,
      isPourTargetHintEnabled: false,
      isIdleHintEnabled: false,
    );
  }

  Future<void> togglePourTargetHint() async {
    final newValue = !state.isPourTargetHintEnabled;
    await _progressRepository.setPourTargetHintEnabled(newValue);
    state = state.copyWith(isPourTargetHintEnabled: newValue);
  }

  Future<void> toggleIdleHint() async {
    final newValue = !state.isIdleHintEnabled;
    await _progressRepository.setIdleHintEnabled(newValue);
    state = state.copyWith(isIdleHintEnabled: newValue);
  }

  Future<void> toggleSolvabilityIndicator() async {
    final newValue = !state.isSolvabilityIndicatorEnabled;
    await _progressRepository.setSolvabilityIndicatorEnabled(newValue);
    state = state.copyWith(isSolvabilityIndicatorEnabled: newValue);
  }

  Future<void> toggleUndoDecrementsMoves() async {
    final newValue = !state.isUndoDecrementsMovesEnabled;
    await _progressRepository.setUndoDecrementsMovesEnabled(newValue);
    state = state.copyWith(isUndoDecrementsMovesEnabled: newValue);
  }

  Future<void> toggleSoundEffects() async {
    final newValue = !state.isSoundEffectsEnabled;
    await _progressRepository.setSoundEffectsEnabled(newValue);
    state = state.copyWith(isSoundEffectsEnabled: newValue);
  }

  Future<void> setLocale(String? localeCode) async {
    state = state.copyWith(localeCode: () => localeCode);
    await _progressRepository.setLocale(localeCode);
  }

  /// Refills the add-tube charges to the maximum.
  Future<void> resetExtraTubeCharges() async {
    await _progressRepository.saveExtraTubeCharges(ExtraTubeCharges.full(DateTime.now()));
  }

  Future<void> resetProgress() async {
    await _progressRepository.resetProgress();
    await loadProgress();
  }

  Future<void> createProfile(String name, String emoji) async {
    state = state.copyWith(isLoading: true);
    await _progressRepository.createProfile(name, emoji);
    await loadProgress();
  }

  Future<void> switchProfile(String profileId) async {
    state = state.copyWith(isLoading: true);
    await _progressRepository.switchProfile(profileId);
    await loadProgress();
  }

  Future<void> deleteProfile(String profileId) async {
    state = state.copyWith(isLoading: true);
    await _progressRepository.deleteProfile(profileId);
    await loadProgress();
  }

  Future<void> updateProfile(UserProfile profile) async {
    state = state.copyWith(isLoading: true);
    await _progressRepository.updateProfile(profile);
    await loadProgress();
  }

  Future<String> exportBackupJson() async {
    final map = await _progressRepository.exportBackup();
    return jsonEncode(map);
  }

  Future<bool> importBackupJson(String jsonString) async {
    try {
      final decoded = jsonDecode(jsonString);
      if (decoded is! Map<String, dynamic>) {
        if (decoded is Map) {
          final converted = decoded.cast<String, dynamic>();
          final success = await _progressRepository.importBackup(converted);
          if (success) await loadProgress();
          return success;
        }
        return false;
      }
      final success = await _progressRepository.importBackup(decoded);
      if (success) await loadProgress();
      return success;
    } catch (_) {
      return false;
    }
  }
}


