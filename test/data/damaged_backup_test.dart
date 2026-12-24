import 'dart:convert';

import 'package:flutter_test/flutter_test.dart';
import 'package:watersort/data/repositories/progress_repository.dart';
import 'package:watersort/domain/models/user_progress.dart';
import 'package:watersort/ui/features/home/view_models/home_view_model.dart';

import '../helpers/test_hive.dart';

/// A backup that cannot be read must leave the save as it was (#132).
void main() {
  late TestHive hive;
  late ProgressRepository repo;
  late HomeViewModel vm;

  setUp(() async {
    hive = await TestHive.open();
    repo = hive.repository();
    vm = HomeViewModel(progressRepository: repo);
    await vm.loadProgress();
  });
  tearDown(() async {
    vm.dispose();
    await hive.dispose();
  });

  Future<void> playTo(int level, {required int stars}) async {
    await repo.saveProgress(
        UserProgress(currentLevel: level + 1, highestLevelCompleted: level, totalMoves: level * 10));
    await repo.saveLevelStars(level, stars);
    await repo.recordDailyCompletion(20261200 + level, moves: level, stars: stars);
  }

  /// Everything a backup covers, without the time it was made.
  Future<Map<String, dynamic>> save() async =>
      (await repo.exportBackup())..remove('exportedAt');

  /// Backs up two profiles, plays on, and damages the second one in the file.
  Future<Map<String, dynamic>> backupThenPlayOn() async {
    final first = vm.state.activeProfile!;
    await playTo(5, stars: 3);
    await vm.createProfile('둘째', '🐱');
    await playTo(2, stars: 1);
    final backup = jsonDecode(await vm.exportBackupJson()) as Map<String, dynamic>;

    await repo.setSoundEffectsEnabled(false);
    await playTo(4, stars: 2);
    await vm.switchProfile(first.id);
    await vm.updateProfile(first.copyWith(name: '새 이름'));
    await playTo(9, stars: 2);
    return backup;
  }

  Map<String, dynamic> last(Map<String, dynamic> backup) =>
      (backup['profiles'] as List).last as Map<String, dynamic>;

  final damages = <String, void Function(Map<String, dynamic> backup)>{
    'a level that is not a number': (b) => (last(b)['progress'] as Map)['currentLevel'] = 'x',
    'moves that are not a number': (b) => (last(b)['progress'] as Map)['totalMoves'] = <int>[],
    'a profile without an id': (b) => (last(b)['profile'] as Map).remove('id'),
    'a profile entry without a profile': (b) => last(b).remove('profile'),
    'a profile entry that is not an object': (b) => (b['profiles'] as List).last = 1,
    'an id too long to store': (b) => (last(b)['profile'] as Map)['id'] = 'x' * 300,
  };

  damages.forEach((name, damage) {
    test('$name changes nothing', () async {
      final backup = await backupThenPlayOn();
      damage(backup);
      final before = await save();

      expect(await vm.importBackupJson(jsonEncode(backup)), isFalse);
      expect(await save(), before);
      await vm.loadProgress();
      expect(vm.state.activeProfile!.name, '새 이름');
      expect(vm.state.progress!.highestLevelCompleted, 9);
    });
  });

  test('the same backup without damage is restored', () async {
    final backup = await backupThenPlayOn();
    expect(await vm.importBackupJson(jsonEncode(backup)), isTrue);

    final restored = jsonDecode(jsonEncode(await save())) as Map<String, dynamic>;
    // Settings the backup had not set yet are kept, so compare the rest.
    for (final b in [restored, backup..remove('exportedAt')]) {
      for (final p in b['profiles'] as List) {
        (p as Map).remove('settings');
      }
    }
    expect(restored, backup);
  });
}
