import 'dart:convert';

import 'package:flutter_test/flutter_test.dart';
import 'package:watersort/data/repositories/progress_repository.dart';
import 'package:watersort/domain/models/user_profile.dart';
import 'package:watersort/domain/models/user_progress.dart';
import 'package:watersort/ui/features/home/view_models/home_view_model.dart';

import '../helpers/test_hive.dart';

void main() {
  late TestHive hive;
  late ProgressRepository repo;
  late HomeViewModel vm;

  Future<void> openEmpty() async {
    hive = await TestHive.open();
    repo = hive.repository();
    vm = HomeViewModel(progressRepository: repo);
    await vm.loadProgress();
  }

  setUp(openEmpty);
  tearDown(() async {
    vm.dispose();
    await hive.dispose();
  });

  /// A different phone: a new, empty store.
  Future<void> moveToNewPhone() async {
    vm.dispose();
    await hive.dispose();
    await openEmpty();
  }

  String activeId() => vm.state.activeProfile!.id;

  Future<void> playTo(int level, {required int stars}) async {
    await repo.saveProgress(
        UserProgress(currentLevel: level + 1, highestLevelCompleted: level, totalMoves: level * 10));
    await repo.saveLevelStars(level, stars);
  }

  /// Player 1 has finished level 5; the new profile, now active, level 2.
  Future<({String first, String second})> twoProfiles() async {
    final first = activeId();
    await playTo(5, stars: 3);
    await vm.createProfile('둘째', '🐱');
    await playTo(2, stars: 1);
    await vm.loadProgress();
    return (first: first, second: activeId());
  }

  group('profiles (#127)', () {
    test('a new profile becomes active and starts from level 1', () async {
      final first = activeId();
      await playTo(5, stars: 3);
      await repo.saveActiveLevelState({'levelNumber': 6, 'tubes': <dynamic>[]});
      await vm.createProfile('둘째', '🐱');

      expect(vm.state.isLoading, isFalse);
      expect(activeId(), isNot(first));
      expect(vm.state.activeProfile!.name, '둘째');
      expect(vm.state.activeProfile!.avatarEmoji, '🐱');
      expect(vm.state.profiles, hasLength(2));
      expect(vm.state.progress!.currentLevel, 1);
      expect(vm.state.levelStars, isEmpty);
      expect(vm.savedGame(), isNull);
    });

    test('switching brings back that profile only', () async {
      final ids = await twoProfiles();
      await repo.saveActiveLevelState({'levelNumber': 3, 'tubes': <dynamic>[]});
      await repo.setSoundEffectsEnabled(false);

      await vm.switchProfile(ids.first);
      expect(vm.state.progress!.highestLevelCompleted, 5);
      expect(vm.state.levelStars, {5: 3});
      expect(vm.savedGame(), isNull);
      expect(vm.state.isSoundEffectsEnabled, isTrue);

      // Progress made now goes to this profile, not the other one.
      await repo.completeLevel(6, 10);
      await vm.switchProfile(ids.second);
      expect(vm.state.progress!.highestLevelCompleted, 2);
      expect(vm.state.levelStars, {2: 1});
      expect(vm.savedGame()!['levelNumber'], 3);
      expect(vm.state.isSoundEffectsEnabled, isFalse);
    });

    test('deleting the active profile falls back to a remaining one', () async {
      final ids = await twoProfiles();
      await vm.deleteProfile(ids.second);
      expect(activeId(), ids.first);
      expect(vm.state.profiles.map((p) => p.id), [ids.first]);
      expect(vm.state.progress!.highestLevelCompleted, 5);
      expect(vm.state.levelStars, {5: 3});
    });

    test('deleting another profile leaves the active one as it is', () async {
      final ids = await twoProfiles();
      await vm.deleteProfile(ids.first);
      expect(activeId(), ids.second);
      expect(vm.state.profiles.map((p) => p.id), [ids.second]);
      expect(vm.state.progress!.highestLevelCompleted, 2);
      expect(vm.state.levelStars, {2: 1});
    });

    test('editing a profile keeps its progress', () async {
      await playTo(5, stars: 3);
      await vm.updateProfile(vm.state.activeProfile!.copyWith(name: '새 이름', avatarEmoji: '🦊'));
      expect(vm.state.profiles, hasLength(1));
      expect(vm.state.activeProfile!.name, '새 이름');
      expect(vm.state.activeProfile!.avatarEmoji, '🦊');
      expect(vm.state.progress!.highestLevelCompleted, 5);
    });
  });

  group('backup (#127)', () {
    test('restores every profile on a new phone', () async {
      final ids = await twoProfiles();
      await repo.setSoundEffectsEnabled(false);
      await repo.setLocale('de');
      final json = await vm.exportBackupJson();

      await moveToNewPhone();
      expect(await vm.importBackupJson(json), isTrue);

      expect(activeId(), ids.second);
      expect(vm.state.activeProfile!.name, '둘째');
      expect(vm.state.activeProfile!.avatarEmoji, '🐱');
      expect(vm.state.progress!.currentLevel, 3);
      expect(vm.state.progress!.highestLevelCompleted, 2);
      expect(vm.state.progress!.totalMoves, 20);
      expect(vm.state.levelStars, {2: 1});
      expect(vm.state.isSoundEffectsEnabled, isFalse);
      expect(vm.state.localeCode, 'de');

      await vm.switchProfile(ids.first);
      expect(vm.state.progress!.highestLevelCompleted, 5);
      expect(vm.state.levelStars, {5: 3});
      expect(vm.state.isSoundEffectsEnabled, isTrue);
    });

    test('replaces newer progress of the same profile', () async {
      await playTo(5, stars: 3);
      final json = await vm.exportBackupJson();
      await playTo(9, stars: 2);
      expect(await vm.importBackupJson(json), isTrue);
      expect(vm.state.progress!.highestLevelCompleted, 5);
      expect(vm.state.levelStars, {5: 3});
    });

    test('keeps profiles that are not in the backup', () async {
      final json = await vm.exportBackupJson();
      final ids = await twoProfiles();
      expect(await vm.importBackupJson(json), isTrue);
      expect(vm.state.profiles.map((p) => p.id), containsAll([ids.first, ids.second]));
      await vm.switchProfile(ids.second);
      expect(vm.state.progress!.highestLevelCompleted, 2);
    });

    test('an unknown active profile falls back to an existing one', () async {
      await playTo(5, stars: 3);
      final backup = jsonDecode(await vm.exportBackupJson()) as Map<String, dynamic>;
      backup['activeProfileId'] = 'gone';
      expect(await vm.importBackupJson(jsonEncode(backup)), isTrue);
      expect(vm.state.activeProfile, isA<UserProfile>());
      expect(vm.state.progress!.highestLevelCompleted, 5);
    });

    for (final (name, content) in [
      ('text that is not JSON', 'hello'),
      ('an empty file', ''),
      ('a JSON list', '[1, 2]'),
      ('JSON without profiles', '{"version": 1}'),
      ('an empty profile list', '{"profiles": []}'),
    ]) {
      test('refuses $name and keeps the progress', () async {
        await playTo(5, stars: 3);
        await vm.loadProgress();
        expect(await vm.importBackupJson(content), isFalse);
        await vm.loadProgress();
        expect(vm.state.progress!.highestLevelCompleted, 5);
        expect(vm.state.levelStars, {5: 3});
      });
    }
  });
}
