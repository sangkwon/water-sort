import 'package:flutter_test/flutter_test.dart';
import 'package:watersort/data/repositories/progress_repository.dart';
import 'package:watersort/domain/models/extra_tube_charges.dart';

import '../helpers/test_hive.dart';

void main() {
  late TestHive hive;
  late ProgressRepository repo;

  setUp(() async {
    hive = await TestHive.open();
    repo = hive.repository();
  });
  tearDown(() async => hive.dispose());

  Future<void> play() async {
    await repo.completeLevel(1, 5);
    await repo.saveLevelStars(1, 3);
    await repo.saveActiveLevelState({'levelNumber': 2, 'tubes': <dynamic>[]});
    await repo.saveDailyState({'dailyDate': 20261220, 'tubes': <dynamic>[]});
  }

  test('reset erases levels, stars and unfinished games (#126)', () async {
    await play();
    await repo.resetProgress();

    // A fresh repository reads the store, not the cache.
    for (final r in [repo, hive.repository()]) {
      final progress = await r.getProgress();
      expect(progress.currentLevel, 1);
      expect(progress.highestLevelCompleted, 0);
      expect(progress.totalMoves, 0);
      expect(r.getAllLevelStars(), isEmpty);
      expect(r.getSavedLevelState(), isNull);
      expect(r.getDailySavedState(), isNull);
    }
  });

  test('listeners see the cleared stars and saved game (#126)', () async {
    await play();
    final seen = <(int, int, bool)>[];
    final sub = repo.onProgressChanged.listen((p) => seen.add((
          p.highestLevelCompleted,
          repo.getAllLevelStars().length,
          repo.getSavedLevelState() != null,
        )));
    await repo.resetProgress();
    await pumpEventQueue();
    await sub.cancel();
    expect(seen, [(0, 0, false)]);
  });

  test('reset keeps settings, tube charges and daily records (#126)', () async {
    final now = DateTime(2026, 12, 20, 12);
    await play();
    await repo.setSoundEffectsEnabled(false);
    await repo.setLocale('ko');
    await repo.saveExtraTubeCharges(ExtraTubeCharges(charges: 1, anchor: now));
    await repo.recordDailyCompletion(20261219, moves: 9, stars: 2);
    await repo.resetProgress();

    expect(repo.isSoundEffectsEnabled(), isFalse);
    expect(repo.getLocale(), 'ko');
    expect(repo.getExtraTubeCharges(now).charges, 1);
    expect(repo.getDailyRecords().keys, [20261219]);
  });

  test("reset leaves other profiles' games alone (#126)", () async {
    final first = (await repo.getActiveProfile())!.id;
    await play();
    await repo.createProfile('Second', '🐱');
    await play();
    await repo.resetProgress();
    expect(repo.getAllLevelStars(), isEmpty);

    await repo.switchProfile(first);
    expect((await repo.getProgress()).highestLevelCompleted, 1);
    expect(repo.getAllLevelStars(), {1: 3});
    expect(repo.getSavedLevelState(), isNotNull);
    expect(repo.getDailySavedState(), isNotNull);
  });
}
