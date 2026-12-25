import 'package:flutter/foundation.dart';
import 'package:hive_ce_flutter/hive_flutter.dart';
import 'package:watersort/domain/models/daily_puzzle.dart';
import 'package:watersort/domain/models/saved_game.dart';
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

  /// Leaves room for the longest key made from a profile id: Hive keys can be
  /// 255 characters.
  static const int _maxProfileIdLength = 200;

  late Box<UserProgress> _progressBox;
  late Box<UserProfile> _profilesBox;
  late Box<dynamic> _settingsBox;

  /// Opens the boxes. [inMemory] keeps them in memory only, starting empty,
  /// so tests never touch the app's saved data or the file system. [path]
  /// keeps them in that folder instead of the app's own, so tests can close
  /// and reopen a save.
  Future<void> init({
    @visibleForTesting bool inMemory = false,
    @visibleForTesting String? path,
  }) async {
    if (path != null) {
      Hive.init(path);
    } else if (!inMemory) {
      await Hive.initFlutter();
    }
    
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

  /// Erases what the reset dialog promises: completed levels, stars and the
  /// unfinished games. Settings, extra-tube charges and daily records stay.
  Future<void> clearProgress(String profileId) async {
    await _progressBox.delete('progress_$profileId');
    await _settingsBox.deleteAll([
      '${profileId}_level_stars',
      '${profileId}_saved_level_state',
      '${profileId}_daily_state',
    ]);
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

  /// For a backup; null while no extra tube was ever used, which means full.
  Map<String, int>? _extraTubesOf(String profileId) {
    final charges = _settingsBox.get('${profileId}_extra_tube_charges');
    final anchor = _settingsBox.get('${profileId}_extra_tube_anchor');
    if (charges is! int || anchor is! int) return null;
    return {'charges': charges, 'anchor': anchor};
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

  /// Last random puzzle choice on the home screen (#81).
  String getRandomDifficulty() {
    final profileId = _getActiveProfileIdSync();
    final v = _settingsBox.get('${profileId}_random_difficulty');
    return v is String ? v : 'Easy';
  }

  Future<void> setRandomDifficulty(String difficulty) async {
    final profileId = _getActiveProfileIdSync();
    await _settingsBox.put('${profileId}_random_difficulty', difficulty);
  }

  int? getRandomCapacity() {
    final profileId = _getActiveProfileIdSync();
    final v = _settingsBox.get('${profileId}_random_capacity');
    return v is int ? v : null;
  }

  Future<void> setRandomCapacity(int capacity) async {
    final profileId = _getActiveProfileIdSync();
    await _settingsBox.put('${profileId}_random_capacity', capacity);
  }

  bool isRandomIceEnabled() => _randomOption('ice');
  Future<void> setRandomIceEnabled(bool enabled) => _setRandomOption('ice', enabled);

  bool isRandomCoverEnabled() => _randomOption('cover');
  Future<void> setRandomCoverEnabled(bool enabled) => _setRandomOption('cover', enabled);

  bool isRandomHiddenWaterEnabled() => _randomOption('hidden_water');
  Future<void> setRandomHiddenWaterEnabled(bool enabled) =>
      _setRandomOption('hidden_water', enabled);

  /// Special rules of random puzzles (#143, #146), off until switched on.
  bool _randomOption(String name) =>
      _settingsBox.get('${_getActiveProfileIdSync()}_random_$name') == true;

  Future<void> _setRandomOption(String name, bool enabled) =>
      _settingsBox.put('${_getActiveProfileIdSync()}_random_$name', enabled);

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
    // Keep the best result: replaying a level must never lower its stars.
    final previous = starsMap[levelNumber] ?? starsMap[levelNumber.toString()];
    if (previous is int && previous >= stars) return;
    starsMap.remove(levelNumber.toString());
    starsMap[levelNumber] = stars;
    await _settingsBox.put('${profileId}_level_stars', starsMap);
  }

  /// Everything saved, for a file that [importBackup] reads. The app and the
  /// web share the format. Only add to it: files made earlier must still be
  /// restored, and older versions skip what they do not know.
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
        // Null when there is none, so that restoring removes a later one (#169).
        'saved_level_state': SavedGame.read(_settingsBox.get('${profile.id}_saved_level_state')),
        'daily_state': SavedGame.read(_settingsBox.get('${profile.id}_daily_state')),
        'extra_tubes': _extraTubesOf(profile.id),
        'settings': {
          'super_hard_mode': _settingsBox.get('${profile.id}_super_hard_mode'),
          'instant_pouring': _settingsBox.get('${profile.id}_instant_pouring'),
          'hint_helper': _settingsBox.get('${profile.id}_hint_helper'),
          'solvability_indicator': _settingsBox.get('${profile.id}_solvability_indicator'),
          'pour_target_hint': _settingsBox.get('${profile.id}_pour_target_hint'),
          'idle_hint': _settingsBox.get('${profile.id}_idle_hint'),
          'undo_decrements_moves': _settingsBox.get('${profile.id}_undo_decrements_moves'),
          'sound_effects': _settingsBox.get('${profile.id}_sound_effects'),
          'locale': _settingsBox.get('${profile.id}_locale'),
          'random_difficulty': _settingsBox.get('${profile.id}_random_difficulty'),
          'random_capacity': _settingsBox.get('${profile.id}_random_capacity'),
          'random_ice': _settingsBox.get('${profile.id}_random_ice'),
          'random_cover': _settingsBox.get('${profile.id}_random_cover'),
          'random_hidden_water': _settingsBox.get('${profile.id}_random_hidden_water'),
        },
      });
    }
    return {
      'version': 1,
      'exportedAt': DateTime.now().toIso8601String(),
      'activeProfileId': activeProfileId,
      'profiles': profilesData,
    };
  }

  /// Restores [data] from [exportBackup]. The whole backup is read before
  /// anything is saved, so one that is refused (false) or cannot be read
  /// (throws) leaves the save as it was.
  Future<bool> importBackup(Map<String, dynamic> data) async {
    final rawProfiles = data['profiles'];
    if (rawProfiles is! List || rawProfiles.isEmpty) {
      return false;
    }
    final profiles = <String, UserProfile>{};
    final progress = <String, UserProgress>{};
    final settings = <String, dynamic>{};
    final removedSettings = <String>[];
    for (final item in rawProfiles) {
      if (item is! Map) return false;
      final profMap = item['profile'];
      if (profMap is! Map) return false;
      final id = profMap['id']?.toString();
      final name = profMap['name']?.toString() ?? 'Player';
      if (id == null || id.isEmpty || id.length > _maxProfileIdLength) return false;
      DateTime createdAt = DateTime.now();
      if (profMap['createdAt'] != null) {
        createdAt = DateTime.tryParse(profMap['createdAt'].toString()) ?? DateTime.now();
      }
      final avatarEmoji = profMap['avatarEmoji']?.toString() ?? '🧪';
      profiles[id] = UserProfile(
        id: id,
        name: name,
        createdAt: createdAt,
        avatarEmoji: avatarEmoji,
      );

      final progMap = item['progress'];
      if (progMap is Map) {
        progress['progress_$id'] = UserProgress(
          currentLevel: (progMap['currentLevel'] as num?)?.toInt() ?? 1,
          highestLevelCompleted: (progMap['highestLevelCompleted'] as num?)?.toInt() ?? 0,
          totalMoves: (progMap['totalMoves'] as num?)?.toInt() ?? 0,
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
        settings['${id}_level_stars'] = stars;
      }

      final dailyMap = item['daily_records'];
      if (dailyMap is Map) {
        settings['${id}_daily_records'] = <dynamic, dynamic>{
          for (final e in _parseDailyRecords(dailyMap).entries) e.key: e.value.toMap(),
        };
      }

      final settMap = item['settings'];
      if (settMap is Map) {
        for (final entry in settMap.entries) {
          if (entry.value != null) {
            settings['${id}_${entry.key}'] = entry.value;
          }
        }
      }

      // Files from before #169 have none of these, and leave them as they are.
      for (final key in ['saved_level_state', 'daily_state']) {
        if (!item.containsKey(key)) continue;
        // The rest of the backup is worth restoring without an unreadable game.
        final game = SavedGame.read(item[key]);
        if (game != null) {
          settings['${id}_$key'] = game;
        } else {
          removedSettings.add('${id}_$key');
        }
      }
      if (item.containsKey('extra_tubes')) {
        final tubes = item['extra_tubes'];
        final charges = tubes is Map ? tubes['charges'] : null;
        final anchor = tubes is Map ? tubes['anchor'] : null;
        if (charges is num && anchor is num) {
          settings['${id}_extra_tube_charges'] = charges.toInt();
          settings['${id}_extra_tube_anchor'] = anchor.toInt();
        } else {
          removedSettings.addAll(['${id}_extra_tube_charges', '${id}_extra_tube_anchor']);
        }
      }
    }

    // Settings go first: their keys come from the file, and Hive refuses one
    // it cannot store before writing any of them.
    await _settingsBox.putAll(settings);
    await _settingsBox.deleteAll(removedSettings);
    await _progressBox.putAll(progress);
    await _profilesBox.putAll(profiles);

    final activeId = data['activeProfileId']?.toString();
    if (activeId != null && _profilesBox.containsKey(activeId)) {
      await setActiveProfileId(activeId);
    } else if (_profilesBox.isNotEmpty) {
      await setActiveProfileId(_profilesBox.keys.first.toString());
    }
    return true;
  }
}


