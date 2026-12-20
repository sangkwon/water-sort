import 'package:flutter/foundation.dart';
import 'package:hive_flutter/hive_flutter.dart';
import 'package:watersort/domain/models/daily_puzzle.dart';
import 'package:watersort/domain/models/user_progress.dart';
import 'package:watersort/domain/models/user_profile.dart';
import 'user_progress_adapter.dart';
import 'user_profile_adapter.dart';

class HiveService {
  static const String _progressBoxName = 'user_progress';
  static const String _profilesBoxName = 'user_profiles';
  static const String _settingsBoxName = 'game_settings';
  static const String _activeProfileKey = 'active_profile_id';
  static const String _legacyProgressKey = 'progress';

  late Box<UserProgress> _progressBox;
  late Box<UserProfile> _profilesBox;
  late Box<dynamic> _settingsBox;

  /// Opens the boxes. [inMemory] keeps them in memory only, starting empty,
  /// so tests never touch the app's saved data or the file system.
  Future<void> init({@visibleForTesting bool inMemory = false}) async {
    if (!inMemory) await Hive.initFlutter();
    
    if (!Hive.isAdapterRegistered(0)) {
      Hive.registerAdapter(UserProgressAdapter());
    }
    if (!Hive.isAdapterRegistered(1)) {
      Hive.registerAdapter(UserProfileAdapter());
    }

    final bytes = inMemory ? Uint8List(0) : null;
    _progressBox = await Hive.openBox<UserProgress>(_progressBoxName, bytes: bytes);
    _profilesBox = await Hive.openBox<UserProfile>(_profilesBoxName, bytes: bytes);
    _settingsBox = await Hive.openBox<dynamic>(_settingsBoxName, bytes: bytes);

    // Migration / Initialization of default profile
    if (_profilesBox.isEmpty) {
      const defaultProfileId = 'default_profile';
      final defaultProfile = UserProfile(
        id: defaultProfileId,
        name: 'Player 1',
        createdAt: DateTime.now(),
        avatarEmoji: '🧪',
      );
      await _profilesBox.put(defaultProfileId, defaultProfile);

      final legacyProgress = _progressBox.get(_legacyProgressKey);
      if (legacyProgress != null) {
        await _progressBox.put('progress_$defaultProfileId', legacyProgress);
        await _progressBox.delete(_legacyProgressKey);
      }
      
      await _settingsBox.put(_activeProfileKey, defaultProfileId);
    }
  }

  Future<List<UserProfile>> getProfiles() async {
    return _profilesBox.values.toList();
  }

  Future<void> saveProfile(UserProfile profile) async {
    await _profilesBox.put(profile.id, profile);
  }

  Future<void> deleteProfile(String profileId) async {
    await _profilesBox.delete(profileId);
    await _progressBox.delete('progress_$profileId');
    
    final activeId = await getActiveProfileId();
    if (activeId == profileId) {
      final remains = await getProfiles();
      if (remains.isNotEmpty) {
        await setActiveProfileId(remains.first.id);
      } else {
        await _settingsBox.delete(_activeProfileKey);
      }
    }
  }

  Future<String?> getActiveProfileId() async {
    return _settingsBox.get(_activeProfileKey) as String?;
  }

  Future<void> setActiveProfileId(String profileId) async {
    await _settingsBox.put(_activeProfileKey, profileId);
  }

  Future<UserProgress> getProgress(String profileId) async {
    return _progressBox.get('progress_$profileId') ?? const UserProgress();
  }

  Future<void> saveProgress(String profileId, UserProgress progress) async {
    await _progressBox.put('progress_$profileId', progress);
  }

  Future<void> clearProgress(String profileId) async {
    await _progressBox.delete('progress_$profileId');
  }

  String _getActiveProfileIdSync() {
    return _settingsBox.get(_activeProfileKey)?.toString() ?? 'default_profile';
  }

  /// Raw extra-tube charge data: (charges, anchor epoch ms), or null if unset.
  (int, int)? getExtraTubeCharges() {
    final profileId = _getActiveProfileIdSync();
    final charges = _settingsBox.get('${profileId}_extra_tube_charges');
    final anchor = _settingsBox.get('${profileId}_extra_tube_anchor');
    if (charges is! int || anchor is! int) return null;
    return (charges, anchor);
  }

  Future<void> setExtraTubeCharges(int charges, int anchorMs) async {
    final profileId = _getActiveProfileIdSync();
    await _settingsBox.put('${profileId}_extra_tube_charges', charges);
    await _settingsBox.put('${profileId}_extra_tube_anchor', anchorMs);
  }

  bool isSuperHardModeEnabled() {
    final profileId = _getActiveProfileIdSync();
    final val = _settingsBox.get('${profileId}_super_hard_mode');
    return val == true;
  }

  Future<void> setSuperHardModeEnabled(bool enabled) async {
    final profileId = _getActiveProfileIdSync();
    await _settingsBox.put('${profileId}_super_hard_mode', enabled);
  }

  bool isBlurSolvedTubesEnabled() {
    final profileId = _getActiveProfileIdSync();
    final val = _settingsBox.get('${profileId}_blur_solved_tubes');
    return val == true;
  }

  Future<void> setBlurSolvedTubesEnabled(bool enabled) async {
    final profileId = _getActiveProfileIdSync();
    await _settingsBox.put('${profileId}_blur_solved_tubes', enabled);
  }

  bool isInstantPouringEnabled() {
    final profileId = _getActiveProfileIdSync();
    final val = _settingsBox.get('${profileId}_instant_pouring');
    return val == true;
  }

  Future<void> setInstantPouringEnabled(bool enabled) async {
    final profileId = _getActiveProfileIdSync();
    await _settingsBox.put('${profileId}_instant_pouring', enabled);
  }

  bool isHintHelperEnabled() {
    final profileId = _getActiveProfileIdSync();
    final val = _settingsBox.get('${profileId}_hint_helper');
    return val == true;
  }

  Future<void> setHintHelperEnabled(bool enabled) async {
    final profileId = _getActiveProfileIdSync();
    await _settingsBox.put('${profileId}_hint_helper', enabled);
  }

  bool isSolvabilityIndicatorEnabled() {
    final profileId = _getActiveProfileIdSync();
    final val = _settingsBox.get('${profileId}_solvability_indicator');
    return val == true;
  }

  Future<void> setSolvabilityIndicatorEnabled(bool enabled) async {
    final profileId = _getActiveProfileIdSync();
    await _settingsBox.put('${profileId}_solvability_indicator', enabled);
  }

  bool isPourTargetHintEnabled() {
    final profileId = _getActiveProfileIdSync();
    return _settingsBox.get('${profileId}_pour_target_hint') == true;
  }

  Future<void> setPourTargetHintEnabled(bool enabled) async {
    final profileId = _getActiveProfileIdSync();
    await _settingsBox.put('${profileId}_pour_target_hint', enabled);
  }

  bool isIdleHintEnabled() {
    final profileId = _getActiveProfileIdSync();
    return _settingsBox.get('${profileId}_idle_hint') == true;
  }

  Future<void> setIdleHintEnabled(bool enabled) async {
    final profileId = _getActiveProfileIdSync();
    await _settingsBox.put('${profileId}_idle_hint', enabled);
  }

  bool isUndoDecrementsMovesEnabled() {
    final profileId = _getActiveProfileIdSync();
    final val = _settingsBox.get('${profileId}_undo_decrements_moves');
    return val == true;
  }

  Future<void> setUndoDecrementsMovesEnabled(bool enabled) async {
    final profileId = _getActiveProfileIdSync();
    await _settingsBox.put('${profileId}_undo_decrements_moves', enabled);
  }

  bool isSoundEffectsEnabled() {
    final profileId = _getActiveProfileIdSync();
    final val = _settingsBox.get('${profileId}_sound_effects');
    return val == null ? true : val == true;
  }

  Future<void> setSoundEffectsEnabled(bool enabled) async {
    final profileId = _getActiveProfileIdSync();
    await _settingsBox.put('${profileId}_sound_effects', enabled);
  }

  String getTubeSize() {
    final profileId = _getActiveProfileIdSync();
    return _settingsBox.get('${profileId}_tube_size')?.toString() ?? 'medium';
  }

  Future<void> setTubeSize(String size) async {
    final profileId = _getActiveProfileIdSync();
    await _settingsBox.put('${profileId}_tube_size', size);
  }

  String? getLocale() {
    final profileId = _getActiveProfileIdSync();
    return _settingsBox.get('${profileId}_locale')?.toString();
  }

  Future<void> setLocale(String? localeCode) async {
    final profileId = _getActiveProfileIdSync();
    if (localeCode == null) {
      await _settingsBox.delete('${profileId}_locale');
    } else {
      await _settingsBox.put('${profileId}_locale', localeCode);
    }
  }

  Map<dynamic, dynamic>? getSavedLevelState() {
    final profileId = _getActiveProfileIdSync();
    final raw = _settingsBox.get('${profileId}_saved_level_state');
    if (raw is Map) {
      return Map<dynamic, dynamic>.from(raw);
    }
    return null;
  }

  Future<void> saveActiveLevelState(Map<dynamic, dynamic> stateMap) async {
    final profileId = _getActiveProfileIdSync();
    await _settingsBox.put('${profileId}_saved_level_state', stateMap);
  }

  Future<void> clearActiveLevelState() async {
    final profileId = _getActiveProfileIdSync();
    await _settingsBox.delete('${profileId}_saved_level_state');
  }

  /// The unfinished daily puzzle (#76). Kept apart from the Continue slot so
  /// opening the daily puzzle never discards a level in progress.
  Map<dynamic, dynamic>? getDailySavedState() {
    final profileId = _getActiveProfileIdSync();
    final raw = _settingsBox.get('${profileId}_daily_state');
    if (raw is Map) {
      return Map<dynamic, dynamic>.from(raw);
    }
    return null;
  }

  Future<void> saveDailyState(Map<dynamic, dynamic> stateMap) async {
    final profileId = _getActiveProfileIdSync();
    await _settingsBox.put('${profileId}_daily_state', stateMap);
  }

  Future<void> clearDailyState() async {
    final profileId = _getActiveProfileIdSync();
    await _settingsBox.delete('${profileId}_daily_state');
  }

  /// First completion of each day's puzzle, by YYYYMMDD key (#76).
  Map<int, DailyRecord> getDailyRecords() {
    final profileId = _getActiveProfileIdSync();
    return _parseDailyRecords(_settingsBox.get('${profileId}_daily_records'));
  }

  Future<void> saveDailyRecord(int dateKey, DailyRecord record) async {
    final profileId = _getActiveProfileIdSync();
    final raw = _settingsBox.get('${profileId}_daily_records');
    final map = raw is Map ? Map<dynamic, dynamic>.from(raw) : <dynamic, dynamic>{};
    map[dateKey] = record.toMap();
    await _settingsBox.put('${profileId}_daily_records', map);
  }

  static Map<int, DailyRecord> _parseDailyRecords(Object? raw) {
    final result = <int, DailyRecord>{};
    if (raw is Map) {
      raw.forEach((k, v) {
        final key = int.tryParse(k.toString());
        final record = DailyRecord.fromMap(v);
        if (key != null && record != null) result[key] = record;
      });
    }
    return result;
  }

  Map<dynamic, dynamic> getAllLevelStars() {
    final profileId = _getActiveProfileIdSync();
    final raw = _settingsBox.get('${profileId}_level_stars');
    if (raw is Map) {
      return Map<dynamic, dynamic>.from(raw);
    }
    return <dynamic, dynamic>{};
  }

  Future<void> saveLevelStars(int levelNumber, int stars) async {
    final profileId = _getActiveProfileIdSync();
    final starsMap = Map<dynamic, dynamic>.from(getAllLevelStars());
    starsMap[levelNumber] = stars;
    await _settingsBox.put('${profileId}_level_stars', starsMap);
  }

  String getThemePack() {
    final profileId = _getActiveProfileIdSync();
    return _settingsBox.get('${profileId}_theme_pack')?.toString() ?? 'cafe';
  }

  Future<void> setThemePack(String themeName) async {
    final profileId = _getActiveProfileIdSync();
    await _settingsBox.put('${profileId}_theme_pack', themeName);
  }

  bool areThemesUnlocked() {
    final profileId = _getActiveProfileIdSync();
    final val = _settingsBox.get('themes_unlocked') ?? _settingsBox.get('${profileId}_themes_unlocked');
    return val == true;
  }

  Future<void> setThemesUnlocked(bool unlocked) async {
    final profileId = _getActiveProfileIdSync();
    await _settingsBox.put('themes_unlocked', unlocked);
    await _settingsBox.put('${profileId}_themes_unlocked', unlocked);
  }

  String? getCustomBackgroundImagePath() {
    final profileId = _getActiveProfileIdSync();
    return _settingsBox.get('${profileId}_custom_bg_path')?.toString();
  }

  Future<void> setCustomBackgroundImagePath(String? path) async {
    final profileId = _getActiveProfileIdSync();
    if (path == null || path.isEmpty) {
      await _settingsBox.delete('${profileId}_custom_bg_path');
    } else {
      await _settingsBox.put('${profileId}_custom_bg_path', path);
    }
  }

  bool isHolidayModeEnabled() {
    final profileId = _getActiveProfileIdSync();
    return _settingsBox.get('${profileId}_holiday_mode') == true;
  }

  Future<void> setHolidayModeEnabled(bool enabled) async {
    final profileId = _getActiveProfileIdSync();
    await _settingsBox.put('${profileId}_holiday_mode', enabled);
  }

  bool hasShownHolidayGreeting() {
    return _settingsBox.get('holiday_greeting_shown_2026') == true;
  }

  Future<void> setHolidayGreetingShown() async {
    await _settingsBox.put('holiday_greeting_shown_2026', true);
  }

  List<int>? getCustomWaterColors() {
    final profileId = _getActiveProfileIdSync();
    final val = _settingsBox.get('${profileId}_custom_water_colors');
    if (val is List) {
      return val.cast<int>();
    }
    return null;
  }

  Future<void> setCustomWaterColors(List<int>? colors) async {
    final profileId = _getActiveProfileIdSync();
    if (colors == null) {
      await _settingsBox.delete('${profileId}_custom_water_colors');
    } else {
      await _settingsBox.put('${profileId}_custom_water_colors', colors);
    }
  }

  List<int>? getCustomWaterIconColors() {
    final profileId = _getActiveProfileIdSync();
    final val = _settingsBox.get('${profileId}_custom_water_icon_colors');
    if (val is List) {
      return val.cast<int>();
    }
    return null;
  }

  Future<void> setCustomWaterIconColors(List<int>? colors) async {
    final profileId = _getActiveProfileIdSync();
    if (colors == null) {
      await _settingsBox.delete('${profileId}_custom_water_icon_colors');
    } else {
      await _settingsBox.put('${profileId}_custom_water_icon_colors', colors);
    }
  }

  Future<Map<String, dynamic>> exportBackup() async {
    final profiles = await getProfiles();
    final activeProfileId = await getActiveProfileId();
    final profilesData = <Map<String, dynamic>>[];
    for (final profile in profiles) {
      final progress = await getProgress(profile.id);
      final rawStars = _settingsBox.get('${profile.id}_level_stars');
      final Map<String, int> stars = {};
      if (rawStars is Map) {
        rawStars.forEach((k, v) {
          final intVal = (v is num) ? v.toInt() : int.tryParse(v.toString());
          if (intVal != null) {
            stars[k.toString()] = intVal;
          }
        });
      }
      profilesData.add({
        'profile': {
          'id': profile.id,
          'name': profile.name,
          'createdAt': profile.createdAt.toIso8601String(),
          'avatarEmoji': profile.avatarEmoji,
        },
        'progress': {
          'currentLevel': progress.currentLevel,
          'highestLevelCompleted': progress.highestLevelCompleted,
          'totalMoves': progress.totalMoves,
        },
        'stars': stars,
        'daily_records': {
          for (final e in _parseDailyRecords(_settingsBox.get('${profile.id}_daily_records')).entries)
            e.key.toString(): e.value.toMap(),
        },
        'settings': {
          'super_hard_mode': _settingsBox.get('${profile.id}_super_hard_mode'),
          'blur_solved_tubes': _settingsBox.get('${profile.id}_blur_solved_tubes'),
          'instant_pouring': _settingsBox.get('${profile.id}_instant_pouring'),
          'hint_helper': _settingsBox.get('${profile.id}_hint_helper'),
          'solvability_indicator': _settingsBox.get('${profile.id}_solvability_indicator'),
          'pour_target_hint': _settingsBox.get('${profile.id}_pour_target_hint'),
          'idle_hint': _settingsBox.get('${profile.id}_idle_hint'),
          'undo_decrements_moves': _settingsBox.get('${profile.id}_undo_decrements_moves'),
          'sound_effects': _settingsBox.get('${profile.id}_sound_effects'),
          'tube_size': _settingsBox.get('${profile.id}_tube_size'),
          'theme_pack': _settingsBox.get('${profile.id}_theme_pack'),
          'themes_unlocked': _settingsBox.get('${profile.id}_themes_unlocked'),
          'locale': _settingsBox.get('${profile.id}_locale'),
        },
      });
    }
    return {
      'version': 1,
      'exportedAt': DateTime.now().toIso8601String(),
      'activeProfileId': activeProfileId,
      'themes_unlocked': _settingsBox.get('themes_unlocked'),
      'profiles': profilesData,
    };
  }

  Future<bool> importBackup(Map<String, dynamic> data) async {
    final rawProfiles = data['profiles'];
    if (rawProfiles is! List || rawProfiles.isEmpty) {
      return false;
    }
    for (final item in rawProfiles) {
      if (item is! Map) continue;
      final profMap = item['profile'];
      if (profMap is! Map) continue;
      final id = profMap['id']?.toString();
      final name = profMap['name']?.toString() ?? 'Player';
      if (id == null || id.isEmpty) continue;
      DateTime createdAt = DateTime.now();
      if (profMap['createdAt'] != null) {
        createdAt = DateTime.tryParse(profMap['createdAt'].toString()) ?? DateTime.now();
      }
      final avatarEmoji = profMap['avatarEmoji']?.toString() ?? '🧪';
      await saveProfile(UserProfile(
        id: id,
        name: name,
        createdAt: createdAt,
        avatarEmoji: avatarEmoji,
      ));

      final progMap = item['progress'];
      if (progMap is Map) {
        await saveProgress(
          id,
          UserProgress(
            currentLevel: (progMap['currentLevel'] as num?)?.toInt() ?? 1,
            highestLevelCompleted: (progMap['highestLevelCompleted'] as num?)?.toInt() ?? 0,
            totalMoves: (progMap['totalMoves'] as num?)?.toInt() ?? 0,
          ),
        );
      }

      final starsMap = item['stars'];
      if (starsMap is Map) {
        final Map<dynamic, dynamic> stars = {};
        starsMap.forEach((k, v) {
          final kInt = int.tryParse(k.toString());
          if (kInt != null && v is num) {
            stars[kInt] = v.toInt();
          }
        });
        await _settingsBox.put('${id}_level_stars', stars);
      }

      final dailyMap = item['daily_records'];
      if (dailyMap is Map) {
        final records = <dynamic, dynamic>{
          for (final e in _parseDailyRecords(dailyMap).entries) e.key: e.value.toMap(),
        };
        await _settingsBox.put('${id}_daily_records', records);
      }

      final settMap = item['settings'];
      if (settMap is Map) {
        for (final entry in settMap.entries) {
          if (entry.value != null) {
            await _settingsBox.put('${id}_${entry.key}', entry.value);
          }
        }
      }
    }

    if (data['themes_unlocked'] == true) {
      await _settingsBox.put('themes_unlocked', true);
    }

    final activeId = data['activeProfileId']?.toString();
    if (activeId != null && _profilesBox.containsKey(activeId)) {
      await setActiveProfileId(activeId);
    } else if (_profilesBox.isNotEmpty) {
      await setActiveProfileId(_profilesBox.keys.first.toString());
    }
    return true;
  }
}


