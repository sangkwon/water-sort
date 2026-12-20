import 'dart:async';
import 'dart:convert';
import 'dart:io';
import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:path_provider/path_provider.dart';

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

class HomeViewModelState {
  const HomeViewModelState({
    this.progress,
    this.activeProfile,
    this.profiles = const [],
    this.isLoading = false,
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
    this.levelStars = const {},
    this.activeTheme = ThemePack.cafe,
    this.areThemesUnlocked = false,
    this.customBackgroundImagePath,
    this.isHolidayModeEnabled = false,
    this.shouldShowHolidayGreeting = false,
    this.customWaterColors = AppColors.defaultWaterColors,
    this.customWaterIconColors = const [],
    this.localeCode,
    this.continueTarget,
    this.daily,
  });

  final UserProgress? progress;
  final UserProfile? activeProfile;
  final List<UserProfile> profiles;
  final bool isLoading;
  final bool isSuperHardModeEnabled;
  final bool isBlurSolvedTubesEnabled;
  final bool isInstantPouringEnabled;
  final bool isHintHelperEnabled;
  final bool isSolvabilityIndicatorEnabled;

  /// Hint Helper sub-options (#78).
  final bool isPourTargetHintEnabled;
  final bool isIdleHintEnabled;
  final bool isUndoDecrementsMovesEnabled;
  final bool isSoundEffectsEnabled;
  final String tubeSize;
  final Map<dynamic, dynamic> levelStars;
  final ThemePack activeTheme;
  final bool areThemesUnlocked;
  final String? customBackgroundImagePath;
  final bool isHolidayModeEnabled;
  final bool shouldShowHolidayGreeting;
  final List<Color> customWaterColors;
  final List<Color> customWaterIconColors;
  final String? localeCode;
  final ContinueTarget? continueTarget;

  /// Today's puzzle and streak for the home entry (#76).
  final DailySummary? daily;

  HomeViewModelState copyWith({
    UserProgress? progress,
    UserProfile? Function()? activeProfile,
    List<UserProfile>? profiles,
    bool? isLoading,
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
    Map<dynamic, dynamic>? levelStars,
    ThemePack? activeTheme,
    bool? areThemesUnlocked,
    String? Function()? customBackgroundImagePath,
    bool? isHolidayModeEnabled,
    bool? shouldShowHolidayGreeting,
    List<Color>? customWaterColors,
    List<Color>? customWaterIconColors,
    String? Function()? localeCode,
    ContinueTarget? continueTarget,
    DailySummary? daily,
  }) {
    return HomeViewModelState(
      progress: progress ?? this.progress,
      activeProfile: activeProfile != null ? activeProfile() : this.activeProfile,
      profiles: profiles ?? this.profiles,
      isLoading: isLoading ?? this.isLoading,
      isSuperHardModeEnabled:
          isSuperHardModeEnabled ?? this.isSuperHardModeEnabled,
      isBlurSolvedTubesEnabled:
          isBlurSolvedTubesEnabled ?? this.isBlurSolvedTubesEnabled,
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
      tubeSize: tubeSize ?? this.tubeSize,
      levelStars: levelStars ?? this.levelStars,
      activeTheme: activeTheme ?? this.activeTheme,
      areThemesUnlocked: areThemesUnlocked ?? this.areThemesUnlocked,
      customBackgroundImagePath: customBackgroundImagePath != null
          ? customBackgroundImagePath()
          : this.customBackgroundImagePath,
      isHolidayModeEnabled: isHolidayModeEnabled ?? this.isHolidayModeEnabled,
      shouldShowHolidayGreeting:
          shouldShowHolidayGreeting ?? this.shouldShowHolidayGreeting,
      customWaterColors: customWaterColors ?? this.customWaterColors,
      customWaterIconColors:
          customWaterIconColors ?? this.customWaterIconColors,
      localeCode: localeCode != null ? localeCode() : this.localeCode,
      continueTarget: continueTarget ?? this.continueTarget,
      daily: daily ?? this.daily,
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
      final isBlurSolvedTubesEnabled = _progressRepository.isBlurSolvedTubesEnabled();
      final isInstantPouringEnabled = _progressRepository.isInstantPouringEnabled();
      final isHintHelperEnabled = _progressRepository.isHintHelperEnabled();
      final isSolvabilityIndicatorEnabled =
          isHintHelperEnabled && _progressRepository.isSolvabilityIndicatorEnabled();
      final isPourTargetHintEnabled =
          isHintHelperEnabled && _progressRepository.isPourTargetHintEnabled();
      final isIdleHintEnabled = isHintHelperEnabled && _progressRepository.isIdleHintEnabled();
      final isUndoDecrementsMovesEnabled = _progressRepository.isUndoDecrementsMovesEnabled();
      final isSoundEffectsEnabled = _progressRepository.isSoundEffectsEnabled();
      final tubeSize = _progressRepository.getTubeSize();
      final levelStars = _progressRepository.getAllLevelStars();
      final themeName = _progressRepository.getThemePack();
      final areThemesUnlocked = _progressRepository.areThemesUnlocked();
      final customBgPath = _progressRepository.getCustomBackgroundImagePath();
      final isHolidayMode = _progressRepository.isHolidayModeEnabled();
      final shouldShowGreeting =
          isHolidaySeason() &&
          !isHolidayMode &&
          !_progressRepository.hasShownHolidayGreeting();
      final localeCode = _progressRepository.getLocale();
      final theme = ThemePack.values.firstWhere(
        (t) => t.name == themeName,
        orElse: () => ThemePack.cafe,
      );
      AppColors.setTheme(theme);
      final waterColors = _progressRepository.getWaterColors();
      final waterIconColors = _progressRepository.getWaterIconColors();
      AppColors.setWaterColors(waterColors);
      AppColors.setWaterIconColors(waterIconColors);
      state = state.copyWith(
        progress: progress,
        activeProfile: () => activeProfile,
        profiles: profiles,
        isSuperHardModeEnabled: isSuperHardModeEnabled,
        isBlurSolvedTubesEnabled: isBlurSolvedTubesEnabled,
        isInstantPouringEnabled: isInstantPouringEnabled,
        isHintHelperEnabled: isHintHelperEnabled,
        isSolvabilityIndicatorEnabled: isSolvabilityIndicatorEnabled,
        isPourTargetHintEnabled: isPourTargetHintEnabled,
        isIdleHintEnabled: isIdleHintEnabled,
        isUndoDecrementsMovesEnabled: isUndoDecrementsMovesEnabled,
        isSoundEffectsEnabled: isSoundEffectsEnabled,
        tubeSize: tubeSize,
        levelStars: levelStars,
        activeTheme: theme,
        areThemesUnlocked: areThemesUnlocked,
        customBackgroundImagePath: () => customBgPath,
        isHolidayModeEnabled: isHolidayMode,
        shouldShowHolidayGreeting: shouldShowGreeting,
        customWaterColors: waterColors,
        customWaterIconColors: waterIconColors,
        localeCode: () => localeCode,
        continueTarget: _continueTarget(progress),
        daily: _progressRepository.getDailySummary(),
        isLoading: false,
      );
    } catch (e) {
      state = state.copyWith(isLoading: false);
    }
  }

  Future<void> _deleteOldCustomBgIfLocal(String? path) async {
    if (path != null && !path.startsWith('asset:')) {
      try {
        final oldFile = File(path);
        if (await oldFile.exists()) {
          await oldFile.delete();
        }
      } catch (_) {}
    }
  }

  Future<void> setCustomBackgroundImage(String sourcePath) async {
    final appDir = await getApplicationDocumentsDirectory();
    final fileName = 'custom_bg_${DateTime.now().millisecondsSinceEpoch}.png';
    final savedFile = await File(sourcePath).copy('${appDir.path}/$fileName');
    await _deleteOldCustomBgIfLocal(state.customBackgroundImagePath);
    await _progressRepository.setCustomBackgroundImagePath(savedFile.path);
    state = state.copyWith(customBackgroundImagePath: () => savedFile.path);
  }

  Future<void> setPresetBackgroundImage(String assetPath) async {
    await _deleteOldCustomBgIfLocal(state.customBackgroundImagePath);
    await _progressRepository.setCustomBackgroundImagePath(assetPath);
    state = state.copyWith(customBackgroundImagePath: () => assetPath);
  }

  Future<void> removeCustomBackgroundImage() async {
    await _deleteOldCustomBgIfLocal(state.customBackgroundImagePath);
    await _progressRepository.setCustomBackgroundImagePath(null);
    state = state.copyWith(customBackgroundImagePath: () => null);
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

  Future<void> toggleBlurSolvedTubes() async {
    final newValue = !state.isBlurSolvedTubesEnabled;
    await _progressRepository.setBlurSolvedTubesEnabled(newValue);
    state = state.copyWith(isBlurSolvedTubesEnabled: newValue);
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

  Future<void> setTubeSize(String size) async {
    await _progressRepository.setTubeSize(size);
    state = state.copyWith(tubeSize: size);
  }

  Future<void> setLocale(String? localeCode) async {
    state = state.copyWith(localeCode: () => localeCode);
    await _progressRepository.setLocale(localeCode);
  }

  Future<void> setThemePack(ThemePack theme) async {
    await _progressRepository.setThemePack(theme.name);
    AppColors.setTheme(theme);
    state = state.copyWith(activeTheme: theme);
  }

  Future<bool> unlockThemesWithCode(String inputCode) async {
    final cleanCode = inputCode.replaceAll(' ', '').trim().toUpperCase();
    if (cleanCode == 'THANKYOU') {
      await _progressRepository.setThemesUnlocked(true);
      state = state.copyWith(areThemesUnlocked: true);
      return true;
    }
    return false;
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

  Future<void> setWaterColor(int index, Color color, [Color? iconColor]) async {
    final list = List<Color>.of(state.customWaterColors);
    final iconList = List<Color>.of(
      state.customWaterIconColors.isEmpty
          ? AppColors.waterIconColors
          : state.customWaterIconColors,
    );
    if (index >= 0 && index < list.length) {
      list[index] = color;
      if (iconColor != null && index < iconList.length) {
        iconList[index] = iconColor;
        await _progressRepository.saveWaterIconColors(iconList);
        AppColors.setWaterIconColors(iconList);
      }
      await _progressRepository.saveWaterColors(list);
      AppColors.setWaterColors(list);
      state = state.copyWith(
        customWaterColors: list,
        customWaterIconColors: iconList,
      );
    }
  }

  Future<void> setAllWaterColors(List<Color> colors) async {
    if (colors.length == AppColors.defaultWaterColors.length) {
      await _progressRepository.saveWaterColors(colors);
      AppColors.setWaterColors(colors);
      state = state.copyWith(customWaterColors: List<Color>.of(colors));
    }
  }

  Future<void> resetWaterColors() async {
    await _progressRepository.resetWaterColors();
    final defaults = List<Color>.of(AppColors.defaultWaterColors);
    final defaultIcons = List.generate(
      defaults.length,
      (i) => defaults[i].computeLuminance() > 0.5 ? Colors.black : Colors.white,
    );
    AppColors.setWaterColors(defaults);
    AppColors.setWaterIconColors(defaultIcons);
    state = state.copyWith(
      customWaterColors: defaults,
      customWaterIconColors: defaultIcons,
    );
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


