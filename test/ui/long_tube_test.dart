import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:watersort/data/repositories/progress_repository.dart';
import 'package:watersort/domain/models/game_level.dart';
import 'package:watersort/domain/models/long_tube.dart';
import 'package:watersort/domain/models/tube.dart';
import 'package:watersort/domain/use_cases/level_generator.dart';
import 'package:watersort/domain/use_cases/level_solver.dart';
import 'package:watersort/ui/features/game/view_models/game_view_model.dart';
import 'package:watersort/ui/features/game/views/game_view.dart';
import 'package:watersort/ui/providers.dart';

import '../helpers/app_harness.dart';
import '../helpers/fake_audio.dart';
import '../helpers/fixed_level_generator.dart';
import '../helpers/test_hive.dart';

const r = Color(0xFFE53935);
const g = Color(0xFF43A047);
const b = Color(0xFF1E88E5);

const emptyLong = Tube(colors: [], capacity: LongTube.capacity);

/// Tube 4 is the long one and takes red.
const level = GameLevel(
  levelNumber: 29,
  optimalMoves: 9,
  onlyColors: {4: r},
  tubes: [
    Tube(colors: [r, r, r, r]),
    Tube(colors: [b, r, r, r]),
    Tube(colors: [r, r, r, g]),
    Tube(colors: [g, r, r]),
    emptyLong,
  ],
);

Future<void> settle() => Future<void>.delayed(const Duration(milliseconds: 20));

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  late TestHive hive;
  late ProgressRepository repo;
  late GameViewModel vm;

  GameViewModel newViewModel([LevelGenerator? generator]) {
    final model = GameViewModel(
        progressRepository: repo, levelGenerator: generator ?? FixedLevelGenerator(level));
    addTearDown(model.dispose);
    return model;
  }

  setUp(() async {
    hive = await TestHive.open();
    repo = hive.repository();
    vm = newViewModel();
  });
  tearDown(() => hive.dispose());

  void pour(int from, int to) {
    vm.selectTube(from);
    vm.selectTube(to);
  }

  test('an ordinary tube full of its colour can still be poured into it', () async {
    await vm.loadLevel(29);
    pour(0, 4);
    expect(vm.state.lastBlockedTap, isNull);
    expect(vm.state.level!.tubes[4].colors, [r, r, r, r]);
    pour(1, 4);
    expect(vm.state.level!.tubes[4].colors, hasLength(7));
  });

  test('it is never picked up, and refuses other colours without dropping the held tube', () async {
    await vm.loadLevel(29);
    vm.selectTube(4);
    expect(vm.state.selectedTubeIndex, isNull);
    expect(vm.state.lastBlockedTap!.tubeIndex, 4);

    pour(0, 4);
    vm.selectTube(4);
    expect(vm.state.selectedTubeIndex, isNull);
    expect(vm.state.lastBlockedTap!.id, 2);
    expect(vm.isValidPour(4, 0), isFalse);

    pour(2, 4); // green
    expect(vm.state.selectedTubeIndex, 2);
    expect(vm.state.lastBlockedTap!.id, 3);
    expect(vm.state.moveCount, 1);
  });

  test('undo, restart and continuing keep it', () async {
    await vm.loadLevel(29);
    pour(0, 4);
    vm.undoMove();
    expect(vm.state.level!.tubes, level.tubes);
    expect(vm.state.level!.onlyColors, {4: r});
    pour(0, 4);
    await settle();

    final continued = newViewModel();
    await continued.loadLevel(29);
    expect(continued.state.moveCount, vm.state.moveCount);
    expect(continued.state.level!.tubes, vm.state.level!.tubes);
    expect(continued.state.level!.onlyColors, {4: r});
    expect(continued.state.level!.canPourFrom(4), isFalse);
    continued.undoMove();
    expect(continued.state.level!.tubes, level.tubes);

    vm.resetLevel();
    await settle();
    expect(vm.state.moveCount, 0);
    expect(vm.state.level!.tubes, level.tubes);
  });

  test('an added tube has 4 cells and takes any colour', () async {
    await vm.loadLevel(29);
    vm.addEmptyTube();
    expect(vm.state.level!.tubes[4], emptyLong);
    expect(vm.state.level!.tubes[5], const Tube(colors: []));
    expect(vm.state.level!.onlyColors, {4: r});
    pour(2, 5);
    expect(vm.state.level!.tubes[5].colors, [g]);
    await settle();
    final continued = newViewModel();
    await continued.loadLevel(29);
    expect(continued.state.extraTubesAdded, 1);
    expect(continued.state.level!.tubes, vm.state.level!.tubes);
  });

  test('a level 29 saved before #149 opens as it was, a restart brings the long tube', () async {
    const tube = {'colors': [0xFFE53935, 0xFF43A047, 0xFFE53935, 0xFF43A047], 'capacity': 4};
    const other = {'colors': [0xFF43A047, 0xFFE53935, 0xFF43A047, 0xFFE53935], 'capacity': 4};
    const empty = {'colors': <int>[], 'capacity': 4};
    await repo.saveActiveLevelState({
      'levelNumber': 29,
      'isRandomMode': false,
      'moveCount': 3,
      'optimalMoves': 58,
      'tubes': [tube, other, empty],
      'moveHistory': [
        {'moveCount': 2, 'tubes': [tube, other, empty]},
      ],
    });
    final old = newViewModel(LevelGenerator());
    await old.loadLevel(29);
    expect(old.state.error, isNull);
    expect(old.state.moveCount, 3);
    expect(old.state.level!.tubes, hasLength(3));
    expect(old.state.level!.onlyColors, isEmpty);
    old.resetLevel();
    await settle();
    expect(old.state.level!.tubes.last, emptyLong);
  });

  test('pour targets and hints follow the rule, up to the end of the level', () async {
    await repo.setHintHelperEnabled(true);
    await repo.setPourTargetHintEnabled(true);
    vm = newViewModel(LevelGenerator());
    await vm.loadLevel(29);
    final color = vm.state.level!.onlyColors[12]!;
    final from = vm.state.level!.tubes.indexWhere((t) => t.topColor == color);
    vm.selectTube(from);
    expect(vm.state.pourTargetIndices, {12});
    vm.selectTube(from);
    expect(await vm.showHint(), isTrue);
    expect(vm.state.selectedTubeIndex, isNot(12));
    vm.selectTube(12);
    expect(vm.state.moveCount, 1);
  });

  group('on the board', () {
    setUpAll(initAudioOutsideFakeAsync);
    setUp(installFakeAudio);

    Future<void> open(WidgetTester tester, LevelGenerator generator, Size size) async {
      tester.view.physicalSize = size * 2;
      tester.view.devicePixelRatio = 2.0;
      addTearDown(tester.view.reset);
      await tester.pumpWidget(buildTestApp(
        hive: hive.service,
        levelGenerator: generator,
        child: const GameView(levelNumber: 29),
      ));
      await waitForGame(tester);
    }

    for (final size in const [Size(411, 860), Size(360, 600)]) {
      testWidgets('stands left of 12 tubes in 3 rows on ${size.width}x${size.height}, an added tube '
          'moves nothing', (tester) async {
        // The countdown to the next charge takes a little of the board's height.
        final now = DateTime.now();
        await tester.runAsync(
            () async => repo.saveExtraTubeCharges(repo.getExtraTubeCharges(now).spend(now)!));
        await open(tester, LevelGenerator(), size);
        final game = gameOf(tester);
        List<Rect> rects() => [for (final t in game.tubes) t.toRect()];
        final before = rects();
        final long = before[12];
        for (int i = 0; i < 12; i++) {
          expect(before[i].left, greaterThan(long.right), reason: 'tube $i');
          expect(before[i].top, closeTo(before[i ~/ 4 * 4].top, 0.001), reason: 'tube $i');
        }
        expect(long.top, closeTo(before[0].top, 0.001));
        expect(long.bottom, closeTo(before[11].bottom, 0.001));
        expect(long.left, greaterThan(4));

        // Four cells to a shelf: the 4th and 8th end level with the tubes' feet.
        final tube = game.tubes[12];
        expect(long.top + tube.levelY(4), closeTo(before[4].bottom, 0.001));
        expect(long.top + tube.levelY(8), closeTo(before[0].bottom, 0.001));
        expect(tube.levelY(12), closeTo(12, 0.001));
        expect(tube.levelY(0), tube.size.y);
        // Other tubes as before: equal cells, 12 free above.
        final ordinary = game.tubes[0];
        expect(ordinary.levelY(1), closeTo(ordinary.size.y - (ordinary.size.y - 12) / 4, 0.001));

        ProviderScope.containerOf(tester.element(find.byType(GameView))).read(gameViewModelProvider.notifier).addEmptyTube();
        await tester.pump(const Duration(milliseconds: 50));
        final after = rects();
        expect(after, hasLength(14));
        expect(after.sublist(0, 13), before);
        expect(after[13].left, greaterThan(before[11].right));
        expect(after[13].top, before[11].top);
        expect(tester.takeException(), isNull);
      });
    }

    testWidgets('a tap beside its lower part goes to it, not to a nearer centre', (tester) async {
      await open(tester, LevelGenerator(), const Size(411, 860));
      final rect = gameOf(tester).tubes[12].toRect();
      final gesture = await tester
          .startGesture(tester.getTopLeft(gameWidgetFinder) + Offset(rect.right + 2, rect.bottom - 5));
      await tester.pump(const Duration(milliseconds: 150));
      await gesture.up();
      await tester.pump();
      expect(gameState(tester).lastBlockedTap!.tubeIndex, 12);
    });

    testWidgets('a whole level: fills up, and is capped only when all 12 cells are in', (tester) async {
      await open(tester, LevelGenerator(), const Size(411, 860));
      final start = gameState(tester).level!;
      final color = start.onlyColors[12]!;
      final moves = LevelSolver.solveSync(start.tubes, onlyColors: start.onlyColors)!;
      final tube = gameOf(tester).tubes[12];
      var filled = 0;
      for (final m in moves) {
        if (m.toIndex == 12) {
          await tapTube(tester, m.fromIndex);
          await tapTube(tester, m.toIndex);
          expect(gameOf(tester).hasActivePours, isTrue);
          for (var i = 0; i < 30; i++) {
            await tester.pump(const Duration(milliseconds: 30));
          }
          final cells = gameState(tester).level!.tubes[12].colors;
          expect(cells.length, greaterThan(filled));
          expect(cells.toSet(), {color});
          filled = cells.length;
          expect(tube.displayLevel, filled);
          expect(tube.isCompleted, filled == 12);
        } else {
          await tapTube(tester, m.fromIndex);
          await tapTube(tester, m.toIndex);
          await tester.pump(const Duration(milliseconds: 700));
        }
      }
      expect(filled, 12);
      expect(gameState(tester).isComplete, isTrue);
      expect(tester.takeException(), isNull);
      // The dialog of the finished level.
      await tester.pump(const Duration(seconds: 3));
    });
  });
}
