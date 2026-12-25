import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:hive_ce/hive.dart';
import 'package:watersort/data/repositories/progress_repository.dart';
import 'package:watersort/data/services/hive_service.dart';
import 'package:watersort/domain/models/user_profile.dart';
import 'package:watersort/domain/models/user_progress.dart';

/// Writes [fields] the way an older app version did, field by field.
class _RawAdapter<T> extends TypeAdapter<T> {
  _RawAdapter(this.typeId, this.fields);

  @override
  final int typeId;
  final Map<int, dynamic> fields;

  @override
  T read(BinaryReader reader) => throw UnimplementedError();

  @override
  void write(BinaryWriter writer, T obj) {
    writer.writeByte(fields.length);
    fields.forEach((key, value) {
      writer.writeByte(key);
      writer.write(value);
    });
  }
}

/// Saves go to real files here, and are read back after closing them, as when
/// the app restarts.
void main() {
  late Directory dir;

  setUp(() async {
    Hive.resetAdapters();
    dir = await Directory.systemTemp.createTemp('watersort_test_');
  });
  tearDown(() async {
    await Hive.close();
    Hive.resetAdapters();
    await dir.delete(recursive: true);
  });

  Future<ProgressRepository> open() async {
    final service = HiveService();
    await service.init(path: dir.path);
    return ProgressRepository(hiveService: service);
  }

  Future<ProgressRepository> restart() async {
    await Hive.close();
    Hive.resetAdapters();
    return open();
  }

  /// Leaves [fields] on disk as [key] in [box], then forgets the adapter.
  Future<void> writeRaw<T>(
      String box, int typeId, String key, T value, Map<int, dynamic> fields) async {
    Hive.init(dir.path);
    Hive.registerAdapter<T>(_RawAdapter<T>(typeId, fields));
    final b = await Hive.openBox<T>(box);
    await b.put(key, value);
    await Hive.close();
    Hive.resetAdapters();
  }

  test('a saved game survives a restart', () async {
    var repo = await open();
    await repo.completeLevel(34, 120);
    await repo.saveLevelStars(34, 2);
    await repo.saveActiveLevelState({
      'levelNumber': 35,
      'tubes': [
        [1, 2],
        <int>[],
      ],
    });

    repo = await restart();
    final progress = await repo.getProgress();
    expect(progress.currentLevel, 35);
    expect(progress.highestLevelCompleted, 34);
    expect(progress.totalMoves, 120);
    expect(repo.getAllLevelStars(), {34: 2});
    expect(repo.getSavedLevelState(), {
      'levelNumber': 35,
      'tubes': [
        [1, 2],
        <int>[],
      ],
    });
  });

  test('profiles survive a restart, each with its own progress', () async {
    var repo = await open();
    await repo.completeLevel(3, 10);
    await repo.createProfile('둘째', '🐱');
    await repo.completeLevel(7, 20);
    final before = (await repo.getActiveProfile())!;

    repo = await restart();
    final active = (await repo.getActiveProfile())!;
    expect(active.id, before.id);
    expect(active.name, '둘째');
    expect(active.avatarEmoji, '🐱');
    expect(active.createdAt.millisecondsSinceEpoch, before.createdAt.millisecondsSinceEpoch);
    expect((await repo.getProgress()).highestLevelCompleted, 7);

    final other = (await repo.getProfiles()).singleWhere((p) => p.id != active.id);
    expect(other.name, 'Player 1');
    await repo.switchProfile(other.id);
    expect((await repo.getProgress()).highestLevelCompleted, 3);
  });

  test('a reset is still there after a restart (#126)', () async {
    var repo = await open();
    await repo.completeLevel(5, 10);
    await repo.saveLevelStars(5, 3);
    await repo.saveActiveLevelState({'levelNumber': 6, 'tubes': <dynamic>[]});
    await repo.resetProgress();

    repo = await restart();
    expect((await repo.getProgress()).highestLevelCompleted, 0);
    expect(repo.getAllLevelStars(), isEmpty);
    expect(repo.getSavedLevelState(), isNull);
  });

  group('older saves', () {
    // Box and key names as the shipped app has them on disk.
    const progressBox = 'user_progress';
    const profilesBox = 'user_profiles';

    Future<UserProgress> readProgress(Map<int, dynamic> fields) async {
      await writeRaw<UserProgress>(
          progressBox, 0, 'progress_default_profile', const UserProgress(), fields);
      return (await open()).getProgress();
    }

    test('total moves are also read from field 3', () async {
      final p = await readProgress({0: 12, 1: 11, 2: null, 3: 400});
      expect((p.currentLevel, p.highestLevelCompleted, p.totalMoves), (12, 11, 400));
    });

    test('numbers saved as text or doubles are still read', () async {
      final p = await readProgress({0: '12', 1: 11.0, 2: 400.0});
      expect((p.currentLevel, p.highestLevelCompleted, p.totalMoves), (12, 11, 400));
    });

    test('missing or broken fields fall back to a new game', () async {
      final p = await readProgress({0: 'x'});
      expect((p.currentLevel, p.highestLevelCompleted, p.totalMoves), (1, 0, 0));
    });

    test('a save from before profiles moves to the default profile', () async {
      await writeRaw<UserProgress>(
          progressBox, 0, 'progress', const UserProgress(), {0: 9, 1: 8, 2: 70});
      var repo = await open();
      expect((await repo.getProgress()).highestLevelCompleted, 8);
      repo = await restart();
      expect((await repo.getProgress()).highestLevelCompleted, 8);
    });

    test('a profile with missing fields gets defaults', () async {
      await writeRaw<UserProfile>(profilesBox, 1, 'old',
          UserProfile(id: 'old', name: '', createdAt: DateTime(2026)), {0: 'old'});
      final profile = (await (await open()).getProfiles()).single;
      expect(profile.id, 'old');
      expect(profile.name, 'Player 1');
      expect(profile.avatarEmoji, '🧪');
    });
  });
}
