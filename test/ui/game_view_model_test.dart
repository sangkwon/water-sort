import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:watersort/data/repositories/progress_repository.dart';
import 'package:watersort/domain/models/extra_tube_charges.dart';
import 'package:watersort/domain/models/game_level.dart';
import 'package:watersort/domain/models/tube.dart';
import 'package:watersort/ui/features/game/view_models/game_view_model.dart';

import '../helpers/fixed_level_generator.dart';
import '../helpers/test_hive.dart';

const r = Color(0xFFFF0000);
const g = Color(0xFF00FF00);

/// 0: [r r g g]  1: [g g r r]  2: []   — solvable in 3 pours.
const easyLevel = GameLevel(
  levelNumber: 1,
  optimalMoves: 3,
  tubes: [
    Tube(colors: [r, r, g, g]),
    Tube(colors: [g, g, r, r]),
    Tube(colors: []),
  ],
);

const b = Color(0xFF0000FF);

/// Solvable, but pouring 3 -> 2 (blue into the empty tube) leaves no move.
/// One more empty tube makes it solvable again.
const almostStuckLevel = GameLevel(
  levelNumber: 1,
  optimalMoves: 3,
  tubes: [
    Tube(colors: [r, g], capacity: 2),
    Tube(colors: [b, g], capacity: 2),
    Tube(colors: [], capacity: 2),
    Tube(colors: [r, b], capacity: 2),
  ],
);

/// 0: [r r r r] (completed)  1: [g g b b]  2: [b b g g]  3: []
const solvedTubeLevel = GameLevel(
  levelNumber: 1,
  optimalMoves: 3,
  tubes: [
    Tube(colors: [r, r, r, r]),
    Tube(colors: [g, g, b, b]),
    Tube(colors: [b, b, g, g]),
    Tube(colors: []),
  ],
);

/// Lets fire-and-forget Hive writes from the view model land.
Future<void> settle() => Future<void>.delayed(const Duration(milliseconds: 20));

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  late TestHive hive;
  late ProgressRepository repo;
  late FixedLevelGenerator generator;
  late GameViewModel vm;

  setUp(() async {
    hive = await TestHive.open();
    repo = hive.repository();
    generator = FixedLevelGenerator(easyLevel);
    vm = GameViewModel(progressRepository: repo, levelGenerator: generator);
  });

  tearDown(() async {
    vm.dispose();
    await hive.dispose();
  });

  List<List<Color>> colors() => vm.state.level!.tubes.map((t) => t.colors).toList();

  void pour(int from, int to) {
    vm.selectTube(from);
    vm.selectTube(to);
  }

  test('loads the level with a fresh state', () async {
    await vm.loadLevel(1);
    expect(vm.state.level!.tubes, easyLevel.tubes);
    expect(vm.state.moveCount, 0);
    expect(vm.state.canUndo, isFalse);
    expect(vm.state.isStuck, isFalse);
    expect(vm.state.extraTubeCharges, ExtraTubeCharges.max);
    expect(vm.state.canAddTube, isTrue);
  });

  group('selection', () {
    setUp(() => vm.loadLevel(1));

    test('tapping an empty tube with nothing selected does nothing', () {
      vm.selectTube(2);
      expect(vm.state.selectedTubeIndex, isNull);
    });

    test('tapping the selected tube again deselects it', () {
      vm.selectTube(0);
      expect(vm.state.selectedTubeIndex, 0);
      vm.selectTube(0);
      expect(vm.state.selectedTubeIndex, isNull);
    });

    test('an invalid target selects that tube instead', () {
      vm.selectTube(0); // top g
      vm.selectTube(1); // full
      expect(vm.state.selectedTubeIndex, 1);
      expect(vm.state.moveCount, 0);
    });
  });

  group('completed tube', () {
    setUp(() {
      generator.level = solvedTubeLevel;
      return vm.loadLevel(1);
    });

    test('cannot be selected and reports a blocked tap', () {
      vm.selectTube(0);
      expect(vm.state.selectedTubeIndex, isNull);
      expect(vm.state.lastBlockedTap?.tubeIndex, 0);
    });

    test('tapping it keeps the current selection and pours nothing', () {
      vm.selectTube(1);
      vm.selectTube(0);
      expect(vm.state.selectedTubeIndex, 1);
      expect(vm.state.moveCount, 0);
      expect(colors()[0], [r, r, r, r]);
    });

    test('every refused tap is a new event', () {
      vm.selectTube(0);
      final first = vm.state.lastBlockedTap;
      vm.selectTube(0);
      expect(vm.state.lastBlockedTap, isNot(same(first)));
    });

    test('a tube completed by a pour becomes unselectable', () {
      pour(1, 3); // b b -> 3
      pour(2, 1); // g g -> 1 completes [g g g g]
      expect(vm.state.level!.tubes[1].isSolved, isTrue);
      final before = vm.state.lastBlockedTap;
      vm.selectTube(1);
      expect(vm.state.selectedTubeIndex, isNull);
      expect(vm.state.lastBlockedTap, isNot(same(before)));
    });

    test('other tubes still select normally', () {
      vm.selectTube(2);
      expect(vm.state.selectedTubeIndex, 2);
      expect(vm.state.lastBlockedTap, isNull);
    });
  });

  group('pour', () {
    setUp(() => vm.loadLevel(1));

    test('moves the whole top run and records history', () {
      pour(0, 2);
      expect(colors(), [
        [r, r],
        [g, g, r, r],
        [g, g],
      ]);
      expect(vm.state.moveCount, 1);
      expect(vm.state.selectedTubeIndex, isNull);
      expect(vm.state.moveHistory, hasLength(1));
      final p = vm.state.lastPour!;
      expect([p.fromIndex, p.toIndex, p.count, p.color], [0, 2, 2, g]);
    });

    test('pours only what fits', () {
      generator.level = const GameLevel(levelNumber: 1, optimalMoves: 1, tubes: [
        Tube(colors: [r, g, g, g]),
        Tube(colors: [r, r, g]),
      ]);
      return vm.loadLevel(1).then((_) {
        pour(0, 1);
        expect(colors(), [
          [r, g, g],
          [r, r, g, g],
        ]);
        expect(vm.state.lastPour!.count, 1);
      });
    });

    test('isValidPour rejects bad moves', () {
      expect(vm.isValidPour(0, 0), isFalse);
      expect(vm.isValidPour(2, 0), isFalse); // from empty
      expect(vm.isValidPour(0, 1), isFalse); // into full
      expect(vm.isValidPour(0, 9), isFalse); // out of range
      expect(vm.isValidPour(0, 2), isTrue);
    });

    test('completing the level saves progress', () async {
      pour(0, 2);
      pour(1, 0);
      pour(1, 2);
      expect(vm.state.isComplete, isTrue);
      expect(vm.state.canUndo, isFalse);
      expect(vm.state.moveCount, 3);
      await pumpEventQueue();
      expect((await repo.getProgress()).currentLevel, 2);
      expect(repo.getSavedLevelState(), isNull);
    });
  });

  group('undo', () {
    test('restores tubes and keeps the move count by default', () async {
      await vm.loadLevel(1);
      pour(0, 2);
      vm.undoMove();
      expect(vm.state.level!.tubes, easyLevel.tubes);
      expect(vm.state.moveCount, 1);
      expect(vm.state.canUndo, isFalse);
    });

    test('decrements moves when that setting is on', () async {
      await repo.setUndoDecrementsMovesEnabled(true);
      await vm.loadLevel(1);
      pour(0, 2);
      pour(1, 0);
      vm.undoMove();
      expect(vm.state.moveCount, 1);
      expect(colors()[2], [g, g]);
    });

    test('undo with no history does nothing', () async {
      await vm.loadLevel(1);
      vm.undoMove();
      expect(vm.state.level!.tubes, easyLevel.tubes);
    });
  });

  group('stuck detection', () {
    test('does not detect stuck when Hint Helper is off', () async {
      generator.level = almostStuckLevel;
      await vm.loadLevel(1);
      pour(3, 2);
      expect(vm.state.isStuck, isFalse);

      await settle();
      final vm2 = GameViewModel(progressRepository: repo, levelGenerator: generator);
      addTearDown(vm2.dispose);
      await vm2.loadLevel(1);
      expect(vm2.state.isStuck, isFalse);
    });

    test('does not detect stuck when Solvability Indicator is off', () async {
      await repo.setHintHelperEnabled(true);
      generator.level = almostStuckLevel;
      await vm.loadLevel(1);
      pour(3, 2);
      expect(vm.state.isStuck, isFalse);
    });

    group('when Hint Helper and Solvability Indicator are on', () {
      setUp(() async {
        await repo.setHintHelperEnabled(true);
        await repo.setSolvabilityIndicatorEnabled(true);
        generator.level = almostStuckLevel;
        await vm.loadLevel(1);
        expect(vm.state.isStuck, isFalse);
        pour(3, 2);
      });

      test('flags the board once no useful move is left', () {
        expect(vm.state.isStuck, isTrue);
        expect(vm.state.isComplete, isFalse);
      });

      test('undo clears it', () {
        vm.undoMove();
        expect(vm.state.isStuck, isFalse);
      });

      test('adding an empty tube clears it', () {
        expect(vm.addEmptyTube(), isTrue);
        expect(vm.state.isStuck, isFalse);
      });

      test('is restored as stuck when the level is reopened', () async {
        await settle();
        final vm2 = GameViewModel(progressRepository: repo, levelGenerator: generator);
        addTearDown(vm2.dispose);
        await vm2.loadLevel(1);
        expect(vm2.state.isStuck, isTrue);
      });
    });
  });

  group('add empty tube', () {
    test('adds a tube of the same capacity and spends a charge', () async {
      await vm.loadLevel(1);
      expect(vm.addEmptyTube(), isTrue);
      expect(vm.state.level!.tubes, hasLength(4));
      expect(vm.state.level!.tubes.last, const Tube(colors: [], capacity: 4));
      expect(vm.state.extraTubeCharges, ExtraTubeCharges.max - 1);
      expect(vm.state.nextExtraTubeIn, isNotNull);
      await settle();
      expect(repo.getExtraTubeCharges(DateTime.now()).charges, ExtraTubeCharges.max - 1);
      expect(vm.state.moveCount, 0, reason: 'adding a tube is not a move');
    });

    test('only once per level', () async {
      await vm.loadLevel(1);
      expect(vm.addEmptyTube(), isTrue);
      await settle();
      expect(vm.state.isExtraTubeLimitReached, isTrue);
      expect(vm.state.canAddTube, isFalse);
      expect(vm.addEmptyTube(), isFalse);
      expect(vm.state.level!.tubes, hasLength(4));
      expect(vm.state.extraTubeCharges, ExtraTubeCharges.max - 1);
    });

    test('fails with no charges left', () async {
      await repo.saveExtraTubeCharges(ExtraTubeCharges(charges: 0, anchor: DateTime.now()));
      await vm.loadLevel(1);
      expect(vm.state.extraTubeCharges, 0);
      expect(vm.addEmptyTube(), isFalse);
      expect(vm.state.level!.tubes, hasLength(3));
    });

    test('survives undo', () async {
      await vm.loadLevel(1);
      pour(0, 2);
      vm.addEmptyTube();
      vm.undoMove();
      expect(vm.state.level!.tubes, [...easyLevel.tubes, const Tube(colors: [])]);
    });
  });

  test('progress in a level is restored on reload', () async {
    await vm.loadLevel(1);
    pour(0, 2);
    vm.addEmptyTube();
    final saved = colors();
    await settle();

    final vm2 = GameViewModel(progressRepository: repo, levelGenerator: generator);
    addTearDown(vm2.dispose);
    await vm2.loadLevel(1);
    expect(vm2.state.level!.tubes.map((t) => t.colors).toList(), saved);
    expect(vm2.state.moveCount, 1);
    expect(vm2.state.canUndo, isTrue);
    expect(vm2.state.extraTubesAdded, 1);
  });

  group('opening another game keeps the saved one until the first move (#95)', () {
    /// Leaves a random game with one move in the Continue slot.
    Future<Map<dynamic, dynamic>> saveRandomGame() async {
      await vm.loadRandomLevel('Easy');
      // The seed is the clock, and some seeds start with a completed tube,
      // which can't be picked up.
      final from = vm.state.level!.tubes.indexWhere((t) => !t.isEmpty && !t.isSolved);
      final to = vm.state.level!.tubes.indexWhere((t) => t.isEmpty);
      pour(from, to);
      await settle();
      final saved = repo.getSavedLevelState()!;
      expect(saved['isRandomMode'], isTrue);
      expect(saved['moveCount'], 1);
      return saved;
    }

    test('a level', () async {
      final saved = await saveRandomGame();
      await vm.loadLevel(7);
      await settle();
      expect(vm.state.moveCount, 0);
      expect(repo.getSavedLevelState(), saved);

      // The kept game resumes where it was left.
      await vm.loadRandomLevel(
        'Easy',
        colorCount: saved['randomColorCount'] as int,
        capacity: saved['randomCapacity'] as int,
        seed: saved['randomSeed'] as int,
      );
      expect(vm.state.randomSeed, saved['randomSeed']);
      expect(vm.state.moveCount, 1);
    });

    test('a random game', () async {
      final saved = await saveRandomGame();
      await vm.loadRandomLevel('Medium');
      await settle();
      expect(vm.state.moveCount, 0);
      expect(repo.getSavedLevelState(), saved);
    });

    test('the daily puzzle', () async {
      final saved = await saveRandomGame();
      await vm.loadDailyPuzzle(20261220);
      await settle();
      expect(repo.getSavedLevelState(), saved);
    });

    test('the first move replaces it', () async {
      await saveRandomGame();
      await vm.loadLevel(7);
      pour(0, 2);
      await settle();
      expect(repo.getSavedLevelState()!['levelNumber'], 7);
      expect(repo.getSavedLevelState()!['isRandomMode'], isFalse);
    });

    test('restarting before the first move keeps it too', () async {
      final saved = await saveRandomGame();
      await vm.loadLevel(7);
      vm.resetLevel();
      await settle();
      expect(vm.state.level!.levelNumber, 7);
      expect(repo.getSavedLevelState(), saved);
    });

    test('it does not come back once the new game is finished', () async {
      await saveRandomGame();
      await vm.loadLevel(7);
      pour(0, 2);
      pour(1, 0);
      pour(1, 2);
      await settle();
      expect(vm.state.isComplete, isTrue);
      expect(repo.getSavedLevelState(), isNull);
    });

    test('restarting a game drops its own save, also after undoing every move', () async {
      await vm.loadLevel(7);
      pour(0, 2);
      vm.undoMove();
      await settle();
      expect(repo.getSavedLevelState(), isNotNull);
      vm.resetLevel();
      await settle();
      expect(vm.state.moveCount, 0);
      expect(vm.state.canUndo, isFalse);
      expect(repo.getSavedLevelState(), isNull);

      final saved = await saveRandomGame();
      vm.resetLevel();
      await settle();
      expect(vm.state.randomSeed, saved['randomSeed']);
      expect(vm.state.moveCount, 0);
      expect(repo.getSavedLevelState(), isNull);
    });
  });

  test('a save from before the timer was removed still continues (#39)', () async {
    await vm.loadLevel(5);
    pour(0, 2);
    await settle();
    final saved = Map<dynamic, dynamic>.from(repo.getSavedLevelState()!);
    expect(saved.containsKey('timeLeft'), isFalse);
    saved['timeLeft'] = 42;
    await repo.saveActiveLevelState(saved);

    final vm2 = GameViewModel(progressRepository: repo, levelGenerator: generator);
    addTearDown(vm2.dispose);
    await vm2.loadLevel(5);
    expect(vm2.state.error, isNull);
    expect(vm2.state.moveCount, 1);
    expect(vm2.state.canUndo, isTrue);
  });

  group('pour target hint (#78)', () {
    test('lists the tubes the picked-up tube can pour into when on', () async {
      await repo.setHintHelperEnabled(true);
      await repo.setPourTargetHintEnabled(true);
      generator.level = solvedTubeLevel;
      await vm.loadLevel(1);
      expect(vm.state.pourTargetIndices, isEmpty);
      vm.selectTube(1); // top b: only the empty tube 3 takes it (2's top is g).
      expect(vm.state.pourTargetIndices, {3});
      vm.selectTube(1);
      expect(vm.state.pourTargetIndices, isEmpty);
    });

    test('is empty when the option is off', () async {
      await repo.setHintHelperEnabled(true);
      generator.level = solvedTubeLevel;
      await vm.loadLevel(1);
      vm.selectTube(1);
      expect(vm.state.pourTargetIndices, isEmpty);
    });

    test('needs Hint Helper on', () async {
      await repo.setPourTargetHintEnabled(true);
      await vm.loadLevel(1);
      expect(vm.state.isPourTargetHintEnabled, isFalse);
    });
  });

  group('idle hint (#78)', () {
    late GameViewModel idleVm;

    Future<void> open({bool enabled = true}) async {
      await repo.setHintHelperEnabled(true);
      await repo.setIdleHintEnabled(enabled);
      idleVm = GameViewModel(
        progressRepository: repo,
        levelGenerator: generator,
        idleHintDelay: const Duration(milliseconds: 100),
      );
      addTearDown(idleVm.dispose);
      await idleVm.loadLevel(1);
    }

    Future<void> waitForPick() async {
      for (int i = 0; i < 100 && idleVm.state.selectedTubeIndex == null; i++) {
        await Future<void>.delayed(const Duration(milliseconds: 20));
      }
    }

    test('defaults to 20 seconds', () {
      expect(vm.idleHintDelay, const Duration(seconds: 20));
    });

    test('after a pause, picks up the tube to move without showing where to pour', () async {
      await open();
      expect(idleVm.state.selectedTubeIndex, isNull);
      await waitForPick();
      expect(idleVm.state.selectedTubeIndex, isNotNull);
    });

    test('the next tap on another tube pours into it', () async {
      await open();
      await waitForPick();
      final from = idleVm.state.selectedTubeIndex!;
      final to = [0, 1, 2].firstWhere((i) => i != from && idleVm.isValidPour(from, i));
      final before = idleVm.state.moveCount;
      idleVm.selectTube(to);
      expect(idleVm.state.moveCount, before + 1);
      expect(idleVm.state.lastPour?.fromIndex, from);
      expect(idleVm.state.lastPour?.toIndex, to);
    });

    test('does not pick while the player holds a tube', () async {
      await open();
      idleVm.selectTube(1);
      await Future<void>.delayed(const Duration(milliseconds: 400));
      expect(idleVm.state.selectedTubeIndex, 1);
    });

    test('putting it back down starts the countdown again', () async {
      await open();
      await waitForPick();
      final from = idleVm.state.selectedTubeIndex!;
      idleVm.selectTube(from);
      expect(idleVm.state.selectedTubeIndex, isNull);
      await Future<void>.delayed(const Duration(milliseconds: 50));
      expect(idleVm.state.selectedTubeIndex, isNull);
      await waitForPick();
      expect(idleVm.state.selectedTubeIndex, isNotNull);
    });

    test('stays off when the option is off', () async {
      await open(enabled: false);
      await Future<void>.delayed(const Duration(milliseconds: 400));
      expect(idleVm.state.selectedTubeIndex, isNull);
    });
  });

  group('hint button', () {
    setUp(() async {
      await repo.setHintHelperEnabled(true);
      await vm.loadLevel(1);
    });

    test('picks up the tube to move, like the idle hint', () async {
      expect(await vm.showHint(), isTrue);
      expect(vm.state.selectedTubeIndex, isNotNull);
      expect(vm.state.isSolving, isFalse);
    });

    test('the next tap on another tube pours into it', () async {
      await vm.showHint();
      final from = vm.state.selectedTubeIndex!;
      final to = [0, 1, 2].firstWhere((i) => i != from && vm.isValidPour(from, i));
      vm.selectTube(to);
      expect(vm.state.moveCount, 1);
      expect(vm.state.lastPour?.fromIndex, from);
      expect(vm.state.lastPour?.toIndex, to);
    });

    test('replaces a tube the player is already holding', () async {
      vm.selectTube(0);
      await vm.showHint();
      final from = vm.state.selectedTubeIndex!;
      final to = [0, 1, 2].firstWhere((i) => i != from && vm.isValidPour(from, i));
      vm.selectTube(to);
      expect(vm.state.lastPour?.fromIndex, from);
    });
  });

  group('hints lower the stars (#110)', () {
    setUp(() async {
      await repo.setHintHelperEnabled(true);
      await vm.loadLevel(1);
    });

    void pour(GameViewModel m, int from, int to) {
      m.selectTube(from);
      m.selectTube(to);
    }

    Future<void> solve(GameViewModel m) async {
      pour(m, 0, 2);
      pour(m, 1, 0);
      pour(m, 1, 2);
      await settle();
      expect(m.state.isComplete, isTrue);
    }

    Future<GameViewModel> openIdle() async {
      await repo.setIdleHintEnabled(true);
      final m = GameViewModel(
        progressRepository: repo,
        levelGenerator: generator,
        idleHintDelay: const Duration(milliseconds: 100),
      );
      addTearDown(m.dispose);
      await m.loadLevel(1);
      for (int i = 0; i < 100 && m.state.selectedTubeIndex == null; i++) {
        await Future<void>.delayed(const Duration(milliseconds: 20));
      }
      expect(m.state.selectedTubeIndex, isNotNull);
      return m;
    }

    test('no hint keeps 3 stars', () async {
      await solve(vm);
      expect(vm.state.earnedStars, 3);
      expect(repo.getAllLevelStars()[1], 3);
    });

    test('the button counts once shown, and the saved stars match', () async {
      await vm.showHint();
      expect(vm.state.hintsUsed, 1);
      vm.selectTube(vm.state.selectedTubeIndex!); // put it back: seen is seen
      await solve(vm);
      expect(vm.state.earnedStars, 2);
      expect(repo.getAllLevelStars()[1], 2);
    });

    test('asking again on the same board counts once, also after undo', () async {
      await vm.showHint();
      await vm.showHint();
      expect(vm.state.hintsUsed, 1);
      vm.selectTube(vm.state.selectedTubeIndex!);
      pour(vm, 0, 2);
      expect(vm.state.moveCount, 1);
      vm.undoMove();
      expect(vm.state.hintsUsed, 1);
      await vm.showHint();
      expect(vm.state.hintsUsed, 1);
    });

    test('a hint on each new board counts', () async {
      for (var i = 1; i <= 3; i++) {
        await vm.showHint();
        expect(vm.state.hintsUsed, i);
        final from = vm.state.selectedTubeIndex!;
        vm.selectTube([0, 1, 2].firstWhere((t) => t != from && vm.isValidPour(from, t)));
      }
      await settle();
      expect(vm.state.isComplete, isTrue);
      expect(vm.state.earnedStars, 1);
    });

    test('no solution, no hint counted', () async {
      generator.level = const GameLevel(levelNumber: 1, optimalMoves: 1, tubes: [
        Tube(colors: [r, g], capacity: 2),
        Tube(colors: [g, r], capacity: 2),
      ]);
      await vm.loadLevel(1);
      expect(await vm.showHint(), isFalse);
      expect(vm.state.hintsUsed, 0);
    });

    test('restart clears the count, and a hint counts again', () async {
      await vm.showHint();
      vm.resetLevel();
      await settle();
      expect(vm.state.hintsUsed, 0);
      await vm.showHint();
      expect(vm.state.hintsUsed, 1);
    });

    test('a hint survives leaving without a move', () async {
      await vm.showHint();
      await settle();
      final again = GameViewModel(progressRepository: repo, levelGenerator: generator);
      addTearDown(again.dispose);
      await again.loadLevel(1);
      expect(again.state.hintsUsed, 1);
    });

    test('a hint before the first move leaves another saved game alone (#95)', () async {
      await repo.saveActiveLevelState({'levelNumber': 7, 'isRandomMode': false, 'tubes': []});
      await vm.showHint();
      await settle();
      expect(repo.getSavedLevelState()!['levelNumber'], 7);
      vm.selectTube(vm.state.selectedTubeIndex!);
      pour(vm, 0, 2);
      await settle();
      expect(repo.getSavedLevelState()!['levelNumber'], 1);
      expect(repo.getSavedLevelState()!['hintsUsed'], 1);
    });

    test('a save from before #110 reads as no hints', () async {
      pour(vm, 0, 2);
      await settle();
      final saved = Map<String, dynamic>.from(repo.getSavedLevelState()!)..remove('hintsUsed');
      await repo.saveActiveLevelState(saved);
      final again = GameViewModel(progressRepository: repo, levelGenerator: generator);
      addTearDown(again.dispose);
      await again.loadLevel(1);
      expect(again.state.moveCount, 1);
      expect(again.state.hintsUsed, 0);
    });

    test('random games keep the count too', () async {
      await vm.loadRandomLevel('Easy', colorCount: 3, capacity: 4, seed: 5);
      await vm.showHint();
      await settle();
      final again = GameViewModel(progressRepository: repo, levelGenerator: generator);
      addTearDown(again.dispose);
      await again.loadRandomLevel('Easy', colorCount: 3, capacity: 4, seed: 5);
      expect(again.state.hintsUsed, 1);
    });

    test('the auto hint counts only when its tube is poured', () async {
      final m = await openIdle();
      expect(m.state.hintsUsed, 0);
      final from = m.state.selectedTubeIndex!;
      m.selectTube([0, 1, 2].firstWhere((t) => t != from && m.isValidPour(from, t)));
      expect(m.state.hintsUsed, 1);
    });

    test('putting the auto hint tube down does not count', () async {
      final m = await openIdle();
      m.selectTube(m.state.selectedTubeIndex!);
      pour(m, 0, 2);
      expect(m.state.moveCount, 1);
      expect(m.state.hintsUsed, 0);
    });

    test('button then pour of the auto hint tube is one hint', () async {
      final m = await openIdle();
      await m.showHint();
      final from = m.state.selectedTubeIndex!;
      m.selectTube([0, 1, 2].firstWhere((t) => t != from && m.isValidPour(from, t)));
      expect(m.state.hintsUsed, 1);
    });
  });

  group('an added empty tube leaves 1 star (#114)', () {
    void pour(GameViewModel m, int from, int to) {
      m.selectTube(from);
      m.selectTube(to);
    }

    Future<void> solve(GameViewModel m) async {
      pour(m, 0, 2);
      pour(m, 1, 0);
      pour(m, 1, 2);
      await settle();
      expect(m.state.isComplete, isTrue);
    }

    test('saves 1 star, also after undo', () async {
      await vm.loadLevel(1);
      pour(vm, 0, 2);
      expect(vm.addEmptyTube(), isTrue);
      vm.undoMove();
      expect(vm.state.moveCount, lessThanOrEqualTo(1));
      await solve(vm);
      expect(vm.state.earnedStars, 1);
      expect(repo.getAllLevelStars()[1], 1);
    });

    test('stays after leaving and continuing', () async {
      await vm.loadLevel(1);
      vm.addEmptyTube();
      await settle();
      final again = GameViewModel(progressRepository: repo, levelGenerator: generator);
      addTearDown(again.dispose);
      await again.loadLevel(1);
      expect(again.state.extraTubesAdded, 1);
      await solve(again);
      expect(repo.getAllLevelStars()[1], 1);
    });

    test('restart gives the stars back', () async {
      await vm.loadLevel(1);
      vm.addEmptyTube();
      await settle();
      vm.resetLevel();
      await settle();
      await solve(vm);
      expect(repo.getAllLevelStars()[1], 3);
    });

    test('a better earlier record stays (#84)', () async {
      await repo.saveLevelStars(1, 3);
      await vm.loadLevel(1);
      vm.addEmptyTube();
      await solve(vm);
      expect(vm.state.earnedStars, 1);
      expect(repo.getAllLevelStars()[1], 3);
    });
  });
}
