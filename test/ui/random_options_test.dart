import 'package:flutter/foundation.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:watersort/data/repositories/progress_repository.dart';
import 'package:watersort/domain/use_cases/level_generator.dart';
import 'package:watersort/domain/use_cases/level_solver.dart';
import 'package:watersort/ui/features/game/view_models/game_view_model.dart';
import 'package:watersort/ui/features/game/views/game_view.dart';

import '../helpers/test_hive.dart';

Future<void> settle() => Future<void>.delayed(const Duration(milliseconds: 20));

/// The ice, cloth and hidden colour options of random puzzles (#143, #146).
void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  late TestHive hive;
  late ProgressRepository repo;
  late GameViewModel vm;

  GameViewModel newViewModel() {
    final model = GameViewModel(progressRepository: repo, levelGenerator: LevelGenerator());
    addTearDown(model.dispose);
    return model;
  }

  setUp(() async {
    hive = await TestHive.open();
    repo = hive.repository();
    vm = newViewModel();
  });
  tearDown(() => hive.dispose());

  Future<void> start({bool ice = false, bool cover = false, bool hidden = false}) =>
      vm.loadRandomLevel('Medium',
          capacity: 4, seed: 7, ice: ice, cover: cover, hiddenWater: hidden);

  /// Follows the solution until the cloth has come off.
  void uncover() {
    final level = vm.state.level!;
    final moves = LevelSolver.solveSync(level.tubes, iceTubes: level.iceTubes, covers: level.covers);
    for (final m in moves!) {
      vm.selectTube(m.fromIndex);
      vm.selectTube(m.toIndex);
      if (!vm.state.level!.isCovered(level.covers.keys.single)) return;
    }
    fail('the cloth never came off');
  }

  /// Follows the solution until the ice has melted.
  void meltIce() {
    final level = vm.state.level!;
    for (final m in LevelSolver.solveSync(level.tubes, iceTubes: level.iceTubes)!) {
      vm.selectTube(m.fromIndex);
      vm.selectTube(m.toIndex);
      if (!vm.state.level!.isFrozen(level.iceTubes.single)) return;
    }
    fail('the ice never melted');
  }

  /// Opens the saved game the way Continue does.
  Future<GameViewModel> resume() async {
    await settle();
    final view = GameView.continueFrom(repo.getSavedLevelState(), currentLevel: 1);
    final model = newViewModel();
    await model.loadRandomLevel(
      view.randomDifficulty,
      colorCount: view.randomColorCount,
      capacity: view.randomCapacity,
      seed: view.randomSeed,
      ice: view.randomIce,
      cover: view.randomCover,
      hiddenWater: view.randomHiddenWater,
    );
    return model;
  }

  test('with both off the puzzle and its save are as before', () async {
    await start();
    final plain = LevelGenerator().generateRandom(colorCount: 6, seed: 7);
    expect(vm.state.level!.tubes, plain.tubes);
    expect(vm.state.level!.iceTubes, isEmpty);
    expect(vm.state.hiddenCounts, isEmpty);
    final move = LevelSolver.solveSync(plain.tubes)!.first;
    vm.selectTube(move.fromIndex);
    vm.selectTube(move.toIndex);
    await settle();
    final saved = repo.getSavedLevelState()!;
    expect(vm.state.level!.covers, isEmpty);
    for (final key in [
      'randomIce',
      'randomCover',
      'randomHiddenWater',
      'iceTubes',
      'covers',
      'hiddenCounts',
    ]) {
      expect(saved.containsKey(key), isFalse, reason: key);
    }
    expect((await resume()).state.moveCount, 1);
  });

  test('each option works on its own', () async {
    await start(ice: true);
    expect(vm.state.level!.iceTubes, hasLength(1));
    expect(vm.state.hiddenCounts, isEmpty);
    await start(hidden: true);
    expect(vm.state.level!.iceTubes, isEmpty);
    expect(vm.state.level!.covers, isEmpty);
    expect(vm.state.hiddenCounts, contains(1));
    await start(cover: true);
    expect(vm.state.level!.covers, hasLength(1));
    expect(vm.state.level!.iceTubes, isEmpty);
    expect(vm.state.hiddenCounts, isEmpty);
  });

  test('together: ice and cloth on two tubes, no ? under the cloth', () async {
    await start(ice: true, cover: true, hidden: true);
    final level = vm.state.level!;
    final covered = level.covers.keys.single;
    expect(level.iceTubes, hasLength(1));
    expect(level.iceTubes, isNot(contains(covered)));
    expect(vm.state.hiddenCounts, contains(1));
    expect(vm.state.hiddenCounts[covered], 0);
    uncover();
    expect(vm.state.hiddenCounts[covered], 0);
  });

  test('Easy gets a fourth colour only with both ice and cloth', () async {
    for (final (ice, cover, colors) in [(false, false, 3), (true, false, 3), (false, true, 3), (true, true, 4)]) {
      await vm.loadRandomLevel('Easy', capacity: 4, seed: 7, ice: ice, cover: cover);
      expect(vm.state.error, isNull);
      expect(vm.state.level!.colorCount, colors, reason: 'ice $ice, cover $cover');
      expect(vm.state.randomColorCount, colors);
    }
    final level = vm.state.level!;
    uncover();
    final again = await resume();
    expect(again.state.moveCount, vm.state.moveCount);
    again.resetLevel();
    await settle();
    expect(again.state.level!.tubes, level.tubes);
    expect(again.state.level!.covers, level.covers);
  });

  test('continuing, undoing and restarting keep the cloth', () async {
    await start(cover: true);
    final level = vm.state.level!;
    final covered = level.covers.keys.single;
    uncover();
    final again = await resume();
    expect(again.state.randomCover, isTrue);
    expect(again.state.moveCount, vm.state.moveCount);
    expect(again.state.level!.covers, level.covers);
    expect(again.state.level!.isCovered(covered), isFalse);
    again.undoMove();
    expect(again.state.level!.isCovered(covered), isTrue);
    again.resetLevel();
    await settle();
    expect(again.state.moveCount, 0);
    expect(again.state.level!.tubes, level.tubes);
    expect(again.state.level!.isCovered(covered), isTrue);
  });

  test('continuing keeps the options, the ice and what was seen', () async {
    await start(ice: true, hidden: true);
    final ice = vm.state.level!.iceTubes;
    meltIce();
    final again = await resume();
    expect(again.state.moveCount, vm.state.moveCount);
    expect(again.state.randomIce, isTrue);
    expect(again.state.randomHiddenWater, isTrue);
    expect(again.state.hiddenCounts, vm.state.hiddenCounts);
    expect(again.state.level!.isFrozen(ice.single), isFalse);
    again.undoMove();
    expect(again.state.level!.isFrozen(ice.single), isTrue);
  });

  test('a restart keeps the options: frozen again, seen colours still shown', () async {
    await start(ice: true, hidden: true);
    final level = vm.state.level!;
    final fresh = vm.state.hiddenCounts;
    meltIce();
    final seen = vm.state.hiddenCounts;
    vm.resetLevel();
    await settle();
    expect(vm.state.moveCount, 0);
    expect(vm.state.level!.tubes, level.tubes);
    expect(vm.state.level!.isFrozen(level.iceTubes.single), isTrue);
    for (int i = 0; i < fresh.length; i++) {
      expect(vm.state.hiddenCounts[i], lessThanOrEqualTo(seen[i] < fresh[i] ? seen[i] : fresh[i]));
    }
    expect(listEquals(fresh, vm.state.hiddenCounts), listEquals(fresh, seen));
  });

  test('the same seed with other options is another game', () async {
    await start(ice: true);
    meltIce();
    await settle();
    final other = newViewModel();
    await other.loadRandomLevel('Medium', colorCount: 6, capacity: 4, seed: 7);
    expect(other.state.moveCount, 0);
    expect(other.state.level!.iceTubes, isEmpty);
    // Restarting it leaves the ice game in the Continue slot.
    other.resetLevel();
    await settle();
    expect(repo.getSavedLevelState()!['randomIce'], isTrue);
  });

  test('the same seed without the cloth leaves the cloth game saved', () async {
    await start(cover: true);
    uncover();
    await settle();
    final other = newViewModel();
    await other.loadRandomLevel('Medium', colorCount: 6, capacity: 4, seed: 7);
    expect(other.state.moveCount, 0);
    expect(other.state.level!.covers, isEmpty);
    other.resetLevel();
    await settle();
    expect(repo.getSavedLevelState()!['randomCover'], isTrue);
  });

  test('the options are part of a backup', () async {
    await repo.setRandomIceEnabled(true);
    await repo.setRandomCoverEnabled(true);
    final backup = await repo.exportBackup();
    await repo.setRandomIceEnabled(false);
    await repo.setRandomCoverEnabled(false);
    expect(await repo.importBackup(backup), isTrue);
    expect(repo.isRandomIceEnabled(), isTrue);
    expect(repo.isRandomCoverEnabled(), isTrue);
    expect(repo.isRandomHiddenWaterEnabled(), isFalse);
  });
}
